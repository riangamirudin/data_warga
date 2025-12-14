import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:image/image.dart' as img;

/// Service untuk menangani OCR (Optical Character Recognition) dan parsing data KTP
/// dengan object detection untuk crop area KTP terlebih dahulu
class OcrService {
  final TextRecognizer _textRecognizer = TextRecognizer();
  Interpreter? _interpreter;
  bool _isModelLoaded = false;

  /// Inisialisasi model TensorFlow Lite untuk object detection
  Future<void> initializeModel() async {
    if (_isModelLoaded) return;

    try {
      // Load model dari assets
      final ByteData data = await rootBundle.load('assets/object_labeler.tflite');
      final Uint8List bytes = data.buffer.asUint8List();
      
      // Buat interpreter
      _interpreter = Interpreter.fromBuffer(bytes);
      _isModelLoaded = true;
      
      debugPrint('✅ Object detection model loaded successfully');
    } catch (e) {
      debugPrint('❌ Error loading object detection model: $e');
      // Fallback: lanjut tanpa object detection
      _isModelLoaded = false;
    }
  }

  /// Deteksi area KTP menggunakan object detection
  /// Returns: Rect area KTP yang terdeteksi, atau null jika tidak terdeteksi
  Future<Rect?> _detectKtpArea(File imageFile) async {
    if (!_isModelLoaded || _interpreter == null) {
      debugPrint('⚠️ Object detection model not loaded, skipping detection');
      return null;
    }

    try {
      // Load dan preprocess image
      final imageBytes = await imageFile.readAsBytes();
      final image = img.decodeImage(imageBytes);
      if (image == null) return null;

      // Resize image untuk model (sesuaikan dengan input size model)
      // Biasanya model object detection menggunakan input 320x320 atau 640x640
      final inputSize = 320; // Sesuaikan dengan model Anda
      final resizedImage = img.copyResize(
        image,
        width: inputSize,
        height: inputSize,
      );

      // Convert ke format yang dibutuhkan model
      final input = _imageToByteListFloat32(resizedImage, inputSize);
      
      // Prepare output
      final output = List.generate(
        _interpreter!.getOutputTensor(0).shape[0],
        (index) => List.filled(_interpreter!.getOutputTensor(0).shape[1], 0.0),
      );

      // Run inference
      _interpreter!.run(input, output);

      // Parse hasil detection (sesuaikan dengan format output model)
      // Format umum: [x, y, width, height, confidence, class]
      final detections = output[0] as List;
      
      // Cari detection dengan confidence tertinggi
      double maxConfidence = 0.0;
      List<double>? bestDetection;
      
      for (var detection in detections) {
        if (detection is List && detection.length >= 5) {
          final confidence = detection[4] as double;
          if (confidence > maxConfidence && confidence > 0.5) {
            maxConfidence = confidence;
            bestDetection = detection.cast<double>();
          }
        }
      }

      if (bestDetection != null) {
        // Convert koordinat dari input size ke ukuran asli
        final scaleX = image.width / inputSize;
        final scaleY = image.height / inputSize;
        
        final x = (bestDetection[0] * scaleX).toInt();
        final y = (bestDetection[1] * scaleY).toInt();
        final width = (bestDetection[2] * scaleX).toInt();
        final height = (bestDetection[3] * scaleY).toInt();

        debugPrint('✅ KTP detected at: x=$x, y=$y, width=$width, height=$height, confidence=$maxConfidence');
        
        return Rect.fromLTWH(
          x.toDouble(),
          y.toDouble(),
          width.toDouble(),
          height.toDouble(),
        );
      }
    } catch (e) {
      debugPrint('❌ Error detecting KTP area: $e');
    }

    return null;
  }

  /// Convert image ke byte list untuk input model
  Uint8List _imageToByteListFloat32(img.Image image, int inputSize) {
    final convertedBytes = Float32List(1 * inputSize * inputSize * 3);
    final buffer = Float32List.view(convertedBytes.buffer);
    int pixelIndex = 0;
    
    for (int i = 0; i < inputSize; i++) {
      for (int j = 0; j < inputSize; j++) {
        final pixel = image.getPixel(j, i);
        final r = pixel.r;
        final g = pixel.g;
        final b = pixel.b;
        buffer[pixelIndex++] = r / 255.0;
        buffer[pixelIndex++] = g / 255.0;
        buffer[pixelIndex++] = b / 255.0;
      }
    }
    
    return convertedBytes.buffer.asUint8List();
  }

  /// Crop image berdasarkan Rect
  Future<File?> _cropImage(File imageFile, Rect cropRect) async {
    try {
      final imageBytes = await imageFile.readAsBytes();
      final image = img.decodeImage(imageBytes);
      if (image == null) return null;

      final croppedImage = img.copyCrop(
        image,
        x: cropRect.left.toInt(),
        y: cropRect.top.toInt(),
        width: cropRect.width.toInt(),
        height: cropRect.height.toInt(),
      );

      // Simpan ke temporary file
      final croppedBytes = img.encodeJpg(croppedImage, quality: 95);
      final tempFile = File('${imageFile.path}_cropped.jpg');
      await tempFile.writeAsBytes(croppedBytes);
      
      return tempFile;
    } catch (e) {
      debugPrint('❌ Error cropping image: $e');
      return null;
    }
  }

  /// Memproses gambar dan melakukan OCR dengan object detection
  /// 
  /// [imageFile]: File gambar yang akan diproses
  /// Returns: [RecognizedText] hasil OCR
  Future<RecognizedText> processImage(File imageFile) async {
    // Inisialisasi model jika belum
    if (!_isModelLoaded) {
      await initializeModel();
    }

    File? imageToProcess = imageFile;

    // Coba deteksi area KTP terlebih dahulu
    final ktpRect = await _detectKtpArea(imageFile);
    if (ktpRect != null) {
      debugPrint('📦 Cropping image based on detected KTP area...');
      final croppedFile = await _cropImage(imageFile, ktpRect);
      if (croppedFile != null) {
        imageToProcess = croppedFile;
        debugPrint('✅ Image cropped successfully');
      }
    } else {
      debugPrint('⚠️ KTP area not detected, using full image');
    }

    // Lakukan OCR pada gambar (cropped atau original)
    final inputImage = InputImage.fromFile(imageToProcess);
    final recognizedText = await _textRecognizer.processImage(inputImage);
    
    // Cleanup temporary file jika ada
    if (imageToProcess.path.contains('_cropped')) {
      try {
        await imageToProcess.delete();
      } catch (e) {
        debugPrint('Warning: Could not delete temp file: $e');
      }
    }
    
    return recognizedText;
  }

  /// Mengekstrak data KTP dari hasil OCR
  /// 
  /// [recognizedText]: Hasil OCR dari [processImage]
  /// Returns: Map berisi data KTP yang berhasil diekstrak
  Map<String, String> extractKtpData(RecognizedText recognizedText) {
    Map<String, String> data = {};
    
    debugPrint('========================================');
    debugPrint('========== PARSING KTP DATA ===========');
    debugPrint('Full OCR Text: ${recognizedText.text}');
    debugPrint('========================================');
    
    // Collect all lines first for better context
    List<String> allLines = [];
    for (final block in recognizedText.blocks) {
      for (final line in block.lines) {
        allLines.add(line.text);
      }
    }
    
    debugPrint('Total lines found: ${allLines.length}');
    for (int i = 0; i < allLines.length; i++) {
      debugPrint('Line $i: ${allLines[i]}');
    }
    
    // Iterate over text blocks and lines to extract information
    for (final block in recognizedText.blocks) {
      for (final line in block.lines) {
        final String text = line.text.trim();
        final String lowerText = text.toLowerCase().trim();
        
        if (text.isEmpty) continue;
        
        debugPrint('Processing line: "$text"');
        
        // Extract Province
        if (lowerText.startsWith('provinsi')) {
          String lineText = text.replaceAll(RegExp(r'provinsi', caseSensitive: false), '').trim();
          lineText = lineText.replaceAll(RegExp(r'[0-9]'), '').trim();
          data['provinsi'] = lineText;
          debugPrint('  -> Provinsi found: $lineText');
        }
        
        // Extract City
        if (lowerText.startsWith('kota') || 
            lowerText.startsWith('kabupaten') ||
            lowerText.startsWith('jakarta')) {
          String lineText = text.replaceAll(RegExp(r'[0-9]'), '').trim();
          data['kota'] = lineText;
          debugPrint('  -> Kota found: $lineText');
        }
        
        // Extract NIK (16 digit number) - more flexible matching
        if (data['nik'] == null) {
          // Check if line contains exactly 16 digits (may have spaces/dashes)
          final digitsOnly = text.replaceAll(RegExp(r'[^\d]'), '');
          if (digitsOnly.length == 16) {
            data['nik'] = digitsOnly;
            debugPrint('  -> NIK found (16 digits): $digitsOnly');
          }
          
          // Check if line contains "NIK" label
          if (lowerText.contains('nik')) {
            String? nikValue = _findAndClean(text, 'nik');
            if (nikValue != null) {
              final nikDigits = nikValue.replaceAll(RegExp(r'[^\d]'), '');
              if (nikDigits.length == 16) {
                data['nik'] = nikDigits;
                debugPrint('  -> NIK found (from label): $nikDigits');
              }
            }
          }
          
          // Check if line is just numbers and might be NIK (check context)
          if (digitsOnly.length >= 14 && digitsOnly.length <= 16) {
            // If previous or next line contains "NIK" or "REPUBLIK", likely NIK
            final lineIndex = allLines.indexOf(text);
            if (lineIndex > 0 && 
                (allLines[lineIndex - 1].toLowerCase().contains('nik') ||
                 allLines[lineIndex - 1].toLowerCase().contains('republik'))) {
              if (digitsOnly.length == 16) {
                data['nik'] = digitsOnly;
                debugPrint('  -> NIK found (context): $digitsOnly');
              }
            }
          }
        }
        
        // Extract Name - more flexible matching
        if (data['nama'] == null) {
          if (lowerText.startsWith('nama') || lowerText.contains('nama:')) {
            String? nameValue = _findAndClean(text, 'nama');
            if (nameValue != null) {
              // Remove numbers and special characters, keep letters and spaces
              nameValue = nameValue.replaceAll(RegExp(r'[0-9]'), '').trim();
              // Remove common OCR errors
              nameValue = nameValue.replaceAll(RegExp(r'[|\\/]'), ' ').trim();
              if (nameValue.length > 3) {
                data['nama'] = nameValue;
                debugPrint('  -> Nama found: $nameValue');
              }
            }
          }
          
          // If line after NIK and contains mostly letters, might be name
          if (data['nik'] != null && data['nama'] == null) {
            final lineIndex = allLines.indexOf(text);
            if (lineIndex > 0) {
              final prevLine = allLines[lineIndex - 1];
              final prevDigits = prevLine.replaceAll(RegExp(r'[^\d]'), '');
              if (prevDigits.length == 16) {
                // Previous line was NIK, this might be name
                final lettersOnly = text.replaceAll(RegExp(r'[^A-Za-z\s]'), '').trim();
                if (lettersOnly.length > 5 && lettersOnly.split(' ').length >= 2) {
                  data['nama'] = lettersOnly;
                  debugPrint('  -> Nama found (context after NIK): $lettersOnly');
                }
              }
            }
          }
        }
        
        // Extract Tempat/Tanggal Lahir - more flexible matching
        if (data['tempat_lahir'] == null || data['tanggal_lahir'] == null) {
          if (lowerText.contains('tempat') && lowerText.contains('lahir')) {
            String? ttlValue = _findAndClean(text, 'tempat/tgl lahir');
            ttlValue ??= _findAndClean(text, 'tempat');
            if (ttlValue == null && lowerText.contains('/')) {
              // Try to extract from format "Tempat/Tgl Lahir"
              final parts = text.split('/');
              if (parts.length >= 2) {
                ttlValue = parts.sublist(1).join('/');
              }
            }
            
            if (ttlValue != null) {
              ttlValue = ttlValue.replaceAll(RegExp(r'tempat', caseSensitive: false), '');
              ttlValue = ttlValue.replaceAll(RegExp(r'tgl lahir', caseSensitive: false), '');
              ttlValue = ttlValue.replaceAll(RegExp(r'tgl', caseSensitive: false), '');
              
              // Try splitting by comma first
              List<String> splitBirth = ttlValue.split(',');
              if (splitBirth.length < 2) {
                // Try splitting by space if comma doesn't work
                final dateMatch = RegExp(r'(\d{2}[-/]\d{2}[-/]\d{4})').firstMatch(ttlValue);
                if (dateMatch != null) {
                  final dateStr = dateMatch.group(1)!;
                  final dateIndex = ttlValue.indexOf(dateStr);
                  splitBirth = [
                    ttlValue.substring(0, dateIndex).trim(),
                    dateStr
                  ];
                }
              }
              
              if (splitBirth.isNotEmpty && data['tempat_lahir'] == null) {
                String placeBirth = splitBirth[0]
                    .replaceAll(RegExp(r'[0-9]'), '')
                    .replaceAll(RegExp(r'[|\\/]'), ' ')
                    .trim();
                if (placeBirth.length > 2) {
                  data['tempat_lahir'] = placeBirth;
                  debugPrint('  -> Tempat Lahir found: $placeBirth');
                }
              }
              
              if (splitBirth.length > 1 && data['tanggal_lahir'] == null) {
                String birthDay = splitBirth[1]
                    .replaceAll(RegExp(r'[^\d/]'), '')
                    .trim();
                // Try to find date pattern
                final dateMatch = RegExp(r'(\d{2}[-/]\d{2}[-/]\d{4})').firstMatch(birthDay);
                if (dateMatch != null) {
                  birthDay = dateMatch.group(1)!.replaceAll('-', '/');
                  data['tanggal_lahir'] = birthDay;
                  debugPrint('  -> Tanggal Lahir found: $birthDay');
                } else if (birthDay.length >= 8) {
                  // Format manually if pattern found
                  birthDay = birthDay.replaceAll('-', '/');
                  data['tanggal_lahir'] = birthDay;
                  debugPrint('  -> Tanggal Lahir found (manual): $birthDay');
                }
              }
            }
          }
        }
        
        // Extract Jenis Kelamin - more flexible matching
        if (data['jenis_kelamin'] == null) {
          if (lowerText.contains('jenis kelamin') || 
              lowerText.contains('jk') ||
              lowerText.startsWith('jenis')) {
            String? jkValue = _findAndClean(text, 'jenis kelamin');
            jkValue ??= _findAndClean(text, 'jk');
            if (jkValue == null && lowerText.startsWith('jenis')) {
              jkValue = _findAndClean(text, 'jenis');
            }
            
            if (jkValue != null) {
              jkValue = jkValue.replaceAll(RegExp(r'[0-9]'), '').trim().toUpperCase();
              if (jkValue.contains('LAKI') || 
                  jkValue == 'L' || 
                  jkValue.contains('LAKI-LAKI')) {
                data['jenis_kelamin'] = 'Laki-laki';
                debugPrint('  -> Jenis Kelamin found: Laki-laki');
              } else if (jkValue.contains('PEREMPUAN') || 
                         jkValue == 'P' ||
                         jkValue.contains('PEREMPUAN')) {
                data['jenis_kelamin'] = 'Perempuan';
                debugPrint('  -> Jenis Kelamin found: Perempuan');
              }
            }
          }
        }
        
        // Extract Alamat - can span multiple lines
        if (lowerText.startsWith('alamat') || lowerText.contains('alamat:')) {
          String? alamatValue = _findAndClean(text, 'alamat');
          if (alamatValue != null) {
            // Alamat might continue to next lines
            final lineIndex = allLines.indexOf(text);
            String fullAlamat = alamatValue.trim();
            
            // Check next few lines for continuation
            for (int i = lineIndex + 1; i < allLines.length && i < lineIndex + 3; i++) {
              final nextLine = allLines[i].trim();
              final nextLower = nextLine.toLowerCase();
              // Stop if we hit another field
              if (nextLower.startsWith('rt') || 
                  nextLower.startsWith('rw') ||
                  nextLower.startsWith('kel') ||
                  nextLower.startsWith('desa') ||
                  nextLower.startsWith('kecamatan')) {
                break;
              }
              if (nextLine.isNotEmpty && !nextLower.contains('provinsi') && !nextLower.contains('kota')) {
                fullAlamat += ' $nextLine';
              }
            }
            
            data['alamat'] = fullAlamat.trim();
            debugPrint('  -> Alamat found: ${fullAlamat.trim()}');
          }
        }
        
        // Extract RT/RW
        if (lowerText.contains(RegExp(r'rt')) && lowerText.contains(RegExp(r'rw'))) {
          String? rtrwValue = _findAndClean(text, 'rtrw');
          if (rtrwValue != null) {
            final rtMatch = RegExp(r'rt\s*(\d+)', caseSensitive: false).firstMatch(rtrwValue);
            final rwMatch = RegExp(r'rw\s*(\d+)', caseSensitive: false).firstMatch(rtrwValue);
            if (rtMatch != null) {
              data['rt'] = rtMatch.group(1)!;
              debugPrint('  -> RT found: ${rtMatch.group(1)}');
            }
            if (rwMatch != null) {
              data['rw'] = rwMatch.group(1)!;
              debugPrint('  -> RW found: ${rwMatch.group(1)}');
            }
          }
        }
        
        // Extract Kelurahan/Desa
        if (lowerText.startsWith('kel') || lowerText.startsWith('desa')) {
          String? kelValue = _findAndClean(text, 'kel');
          kelValue ??= _findAndClean(text, 'desa');
          if (kelValue != null) {
            kelValue = kelValue.replaceAll(RegExp(r'[0-9]'), '').trim();
            data['kelurahan'] = kelValue;
            debugPrint('  -> Kelurahan/Desa found: $kelValue');
          }
        }
        
        // Extract Kecamatan
        if (lowerText.startsWith('kecamatan')) {
          String? kecValue = _findAndClean(text, 'kecamatan');
          if (kecValue != null) {
            kecValue = kecValue.replaceAll(RegExp(r'[0-9]'), '').trim();
            data['kecamatan'] = kecValue;
            debugPrint('  -> Kecamatan found: $kecValue');
          }
        }
        
        // Extract Agama
        if (lowerText.startsWith('agama')) {
          String? agamaValue = _findAndClean(text, 'agama');
          if (agamaValue != null) {
            agamaValue = agamaValue.replaceAll(RegExp(r'[0-9]'), '').trim();
            data['agama'] = agamaValue;
            debugPrint('  -> Agama found: $agamaValue');
          }
        }
        
        // Extract Status Perkawinan
        if (lowerText.startsWith('status perkawinan') || lowerText.startsWith('status')) {
          String? statusValue = _findAndClean(text, 'status');
          if (statusValue != null) {
            statusValue = statusValue.replaceAll(RegExp(r'[0-9]'), '').trim();
            data['status_perkawinan'] = statusValue;
            debugPrint('  -> Status Perkawinan found: $statusValue');
          }
        }
        
        // Extract Pekerjaan
        if (lowerText.startsWith('pekerjaan')) {
          String? pekerjaanValue = _findAndClean(text, 'pekerjaan');
          if (pekerjaanValue != null) {
            pekerjaanValue = pekerjaanValue.replaceAll(RegExp(r'[0-9]'), '').trim();
            data['pekerjaan'] = pekerjaanValue;
            debugPrint('  -> Pekerjaan found: $pekerjaanValue');
          }
        }
        
        // Extract Kewarganegaraan
        if (lowerText.startsWith('kewarganegaraan')) {
          String? wargaValue = _findAndClean(text, 'kewarganegaraan');
          if (wargaValue != null) {
            wargaValue = wargaValue.replaceAll(RegExp(r'[0-9]'), '').trim();
            data['kewarganegaraan'] = wargaValue;
            debugPrint('  -> Kewarganegaraan found: $wargaValue');
          }
        }
      }
    }
    
    debugPrint('========================================');
    debugPrint('========== PARSING RESULT =============');
    debugPrint('NIK: ${data['nik'] ?? 'Not found'}');
    debugPrint('Nama: ${data['nama'] ?? 'Not found'}');
    debugPrint('Tempat Lahir: ${data['tempat_lahir'] ?? 'Not found'}');
    debugPrint('Tanggal Lahir: ${data['tanggal_lahir'] ?? 'Not found'}');
    debugPrint('Jenis Kelamin: ${data['jenis_kelamin'] ?? 'Not found'}');
    debugPrint('Alamat: ${data['alamat'] ?? 'Not found'}');
    debugPrint('RT: ${data['rt'] ?? 'Not found'}');
    debugPrint('RW: ${data['rw'] ?? 'Not found'}');
    debugPrint('Kelurahan: ${data['kelurahan'] ?? 'Not found'}');
    debugPrint('Kecamatan: ${data['kecamatan'] ?? 'Not found'}');
    debugPrint('Provinsi: ${data['provinsi'] ?? 'Not found'}');
    debugPrint('Kota: ${data['kota'] ?? 'Not found'}');
    debugPrint('Agama: ${data['agama'] ?? 'Not found'}');
    debugPrint('Status Perkawinan: ${data['status_perkawinan'] ?? 'Not found'}');
    debugPrint('Pekerjaan: ${data['pekerjaan'] ?? 'Not found'}');
    debugPrint('Kewarganegaraan: ${data['kewarganegaraan'] ?? 'Not found'}');
    debugPrint('========================================');
    debugPrint('========== END PARSING RESULT =========');
    debugPrint('========================================');
    
    return data;
  }

  /// Helper method untuk mencari dan membersihkan text setelah label
  String? _findAndClean(String text, String label) {
    final lowerText = text.toLowerCase();
    final lowerLabel = label.toLowerCase();
    
    if (!lowerText.contains(lowerLabel)) {
      return null;
    }
    
    int labelIndex = lowerText.indexOf(lowerLabel);
    String cleaned = text.substring(labelIndex + label.length).trim();
    
    // Remove common separators
    cleaned = cleaned.replaceAll(RegExp(r'^[:;|/\\-]+'), '');
    cleaned = cleaned.trim();
    
    return cleaned.isEmpty ? null : cleaned;
  }

  /// Menutup text recognizer dan interpreter (harus dipanggil saat dispose)
  void dispose() {
    try {
      _textRecognizer.close();
    } catch (e) {
      debugPrint('Error closing text recognizer: $e');
    }
    
    try {
      _interpreter?.close();
    } catch (e) {
      debugPrint('Error closing interpreter: $e');
    }
    
    _isModelLoaded = false;
    _interpreter = null;
  }
}

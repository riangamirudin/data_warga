import 'dart:io';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:ktp_extractor/ktp_extractor.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_borders.dart';
import '../../core/services/ktp_extractor_service.dart';
import '../widgets/app_button.dart';

class ScanOcrPage extends StatefulWidget {
  final Function(KtpModel)? onScanResult;

  const ScanOcrPage({
    super.key,
    this.onScanResult,
  });

  @override
  State<ScanOcrPage> createState() => _ScanOcrPageState();
}

class _ScanOcrPageState extends State<ScanOcrPage> {
  final ImagePicker _imagePicker = ImagePicker();
  final KtpExtractorService _ktpExtractorService = KtpExtractorService();
  
  CameraController? _cameraController;
  List<CameraDescription>? _cameras;
  bool _isCameraInitialized = false;
  bool _isProcessing = false;
  KtpModel? _parsedData;
  XFile? _capturedImage;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    try {
      _cameras = await availableCameras();
      if (_cameras != null && _cameras!.isNotEmpty) {
        _cameraController = CameraController(
          _cameras![0],
          ResolutionPreset.high,
          enableAudio: false,
        );

        await _cameraController!.initialize();
        if (mounted) {
          setState(() {
            _isCameraInitialized = true;
          });
        }
      } else {
        // Fallback: gunakan image_picker jika camera tidak tersedia
        if (mounted) {
          _showCameraFallback();
        }
      }
    } catch (e) {
      debugPrint('Error initializing camera: $e');
      // Fallback: gunakan image_picker jika camera gagal
      if (mounted) {
        _showCameraFallback();
      }
    }
  }

  void _showCameraFallback() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Kamera tidak tersedia. Gunakan tombol galeri untuk memilih gambar.'),
        backgroundColor: AppColors.warning,
        duration: const Duration(seconds: 3),
        action: SnackBarAction(
          label: 'Pilih Gambar',
          textColor: Colors.white,
          onPressed: _pickImageFromGallery,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  Future<void> _captureImage() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return;
    }

    try {
      setState(() {
        _isProcessing = true;
      });

      final XFile image = await _cameraController!.takePicture();
      setState(() {
        _capturedImage = image;
      });

      await _processImage(File(image.path));
    } catch (e) {
      debugPrint('Error capturing image: $e');
      setState(() {
        _isProcessing = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error mengambil foto: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _pickImageFromGallery() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (image != null) {
        setState(() {
          _capturedImage = image;
          _parsedData = null;
          _isProcessing = true;
        });
        await _processImage(File(image.path));
      }
    } catch (e) {
      debugPrint('Error mengambil gambar dari galeri: $e');
      setState(() {
        _isProcessing = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error mengambil gambar: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  /// Memproses gambar KTP menggunakan KtpExtractorService
  /// Service ini menggunakan object detection dan OCR yang sudah dioptimasi untuk KTP Indonesia
  Future<void> _processImage(File imageFile) async {
    try {
      debugPrint('========================================');
      debugPrint('========== KTP EXTRACTOR PROCESS ======');
      debugPrint('Processing image: ${imageFile.path}');
      debugPrint('========================================');

      // Extract KTP data menggunakan ktp_extractor package
      // Package ini sudah memiliki object detection dan parsing yang dioptimasi
      KtpModel? parsedData = await _ktpExtractorService.extractKtpData(imageFile);


      setState(() {
        _parsedData = parsedData;
        _isProcessing = false;
      });

      // Jika data berhasil diekstrak, kembalikan ke halaman sebelumnya
      if (_parsedData != null) {
        if (mounted) {
          Navigator.of(context).pop(_parsedData);
        }
      } else {
        // Jika tidak ada data yang diekstrak, tampilkan pesan warning
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Tidak dapat mengekstrak data dari gambar. Pastikan KTP terlihat jelas dan tidak buram.'),
              backgroundColor: AppColors.warning,
              duration: Duration(seconds: 4),
            ),
          );
        }
      }
    } catch (e, stackTrace) {
      setState(() {
        _isProcessing = false;
      });
      debugPrint('❌ Error memproses gambar: $e');
      debugPrint('Stack trace: $stackTrace');
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error memproses gambar: ${e.toString()}'),
            backgroundColor: AppColors.error,
            duration: const Duration(seconds: 4),
            action: SnackBarAction(
              label: 'Coba Lagi',
              textColor: Colors.white,
              onPressed: () {
                if (_capturedImage != null) {
                  _processImage(File(_capturedImage!.path));
                }
              },
            ),
          ),
        );
      }
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text('Scan Data Diri'),
        actions: [
          // Tombol Galeri Kecil
          IconButton(
            icon: const Icon(FontAwesomeIcons.images),
            onPressed: _isProcessing ? null : _pickImageFromGallery,
            tooltip: 'Pilih dari Galeri',
          ),
        ],
      ),
      body: _isProcessing && _capturedImage != null
          ? _buildProcessingView()
          : _isCameraInitialized && _cameraController != null && _cameraController!.value.isInitialized
              ? _buildCameraView()
              : _buildFallbackView(),
    );
  }

  Widget _buildFallbackView() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Instructions
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppBorders.medium),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.3),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: AppColors.primary,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Cara Scan',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  '1. Klik tombol di bawah untuk mengambil foto KTP\n'
                  '2. Atau gunakan tombol galeri di kanan atas\n'
                  '3. Pastikan KTP terlihat jelas dan tidak buram\n'
                  '4. Tunggu proses OCR selesai\n'
                  '5. Data akan otomatis terisi di form',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Camera Button (using image_picker)
          AppButton(
            label: 'Ambil Foto KTP',
            icon: Icons.camera_alt,
            type: AppButtonType.filled,
            onPressed: _isProcessing ? null : () => _pickImageFromCamera(),
            size: AppButtonSize.large,
          ),
        ],
      ),
    );
  }

  Future<void> _pickImageFromCamera() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
      );

      if (image != null) {
        setState(() {
          _capturedImage = image;
          _parsedData = null;
          _isProcessing = true;
        });
        await _processImage(File(image.path));
      }
    } catch (e) {
      debugPrint('Error mengambil gambar dari kamera: $e');
      setState(() {
        _isProcessing = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error mengambil foto: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Widget _buildCameraView() {
    final size = MediaQuery.of(context).size;
    final camera = _cameraController!;
    
    // Calculate KTP frame dimensions (KTP ratio is approximately 85.6mm x 53.98mm = 1.586:1)
    final frameWidth = size.width * 0.85;
    final frameHeight = frameWidth / 1.586;
    final frameTop = (size.height - frameHeight) / 2 - 50;

    return Stack(
      children: [
        // Camera Preview
        Positioned.fill(
          child: CameraPreview(camera),
        ),
        
        // Overlay dengan frame KTP
        Positioned.fill(
          child: Container(
            color: Colors.black.withValues(alpha: 0.5),
            child: Column(
              children: [
                // Top spacer
                SizedBox(height: frameTop),
                
                // KTP Frame
                Center(
                  child: Container(
                    width: frameWidth,
                    height: frameHeight,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: AppColors.primary,
                        width: 3,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Stack(
                      children: [
                        // Corner indicators
                        Positioned(
                          top: 0,
                          left: 0,
                          child: Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              border: Border(
                                left: BorderSide(color: AppColors.primary, width: 3),
                                top: BorderSide(color: AppColors.primary, width: 3),
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          top: 0,
                          right: 0,
                          child: Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              border: Border(
                                right: BorderSide(color: AppColors.primary, width: 3),
                                top: BorderSide(color: AppColors.primary, width: 3),
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 0,
                          left: 0,
                          child: Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              border: Border(
                                left: BorderSide(color: AppColors.primary, width: 3),
                                bottom: BorderSide(color: AppColors.primary, width: 3),
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              border: Border(
                                right: BorderSide(color: AppColors.primary, width: 3),
                                bottom: BorderSide(color: AppColors.primary, width: 3),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                
                // Bottom spacer
                Expanded(child: Container()),
                
                // Instructions
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  child: Text(
                    'Posisikan KTP dalam frame dan pastikan teks terlihat jelas',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                
                // Capture Button
                Padding(
                  padding: const EdgeInsets.only(bottom: 40),
                  child: GestureDetector(
                    onTap: _isProcessing ? null : _captureImage,
                    child: Container(
                      width: 70,
                      height: 70,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _isProcessing 
                            ? AppColors.textSecondary 
                            : Colors.white,
                        border: Border.all(
                          color: AppColors.primary,
                          width: 4,
                        ),
                      ),
                      child: _isProcessing
                          ? const Padding(
                              padding: EdgeInsets.all(20),
                              child: CircularProgressIndicator(
                                strokeWidth: 3,
                                valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                              ),
                            )
                          : const Icon(
                              Icons.camera_alt,
                              color: AppColors.primary,
                              size: 32,
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProcessingView() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Captured Image Preview
          if (_capturedImage != null) ...[
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppBorders.medium),
                border: Border.all(color: AppColors.border),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppBorders.medium),
                child: Image.file(
                  File(_capturedImage!.path),
                  height: 300,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
          
          // Processing Indicator
          const Center(
            child: CircularProgressIndicator(),
          ),
          const SizedBox(height: 16),
          Text(
            'Memproses gambar...',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Parsed Data
          if (_parsedData != null) ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppBorders.medium),
                border: Border.all(
                  color: AppColors.success.withValues(alpha: 0.3),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.check_circle,
                        color: AppColors.success,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Data Berhasil Diekstrak:',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.success,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
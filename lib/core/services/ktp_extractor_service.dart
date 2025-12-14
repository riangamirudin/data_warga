import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:ktp_extractor/ktp_extractor.dart';

/// Service untuk mengekstrak data KTP menggunakan package ktp_extractor
/// Service ini menggunakan object detection dan OCR yang sudah dioptimasi untuk KTP Indonesia
class KtpExtractorService {
  /// Mengekstrak data KTP dari file gambar
  /// 
  /// [imageFile]: File gambar KTP yang akan diproses
  /// Returns: Map berisi data KTP yang berhasil diekstrak
  /// 
  /// Format return:
  /// - nik: Nomor Induk Kependudukan
  /// - nama: Nama lengkap
  /// - tempat_lahir: Tempat lahir
  /// - tanggal_lahir: Tanggal lahir (format: DD/MM/YYYY)
  /// - jenis_kelamin: Jenis kelamin (Laki-laki/Perempuan)
  /// - alamat: Alamat lengkap
  /// - rt: RT
  /// - rw: RW
  /// - kelurahan: Kelurahan/Desa
  /// - kecamatan: Kecamatan
  /// - provinsi: Provinsi
  /// - kota: Kota/Kabupaten
  /// - agama: Agama
  /// - status_perkawinan: Status perkawinan
  /// - pekerjaan: Pekerjaan
  /// - kewarganegaraan: Kewarganegaraan
  /// - berlaku_hingga: Berlaku hingga (jika ada)
  Future<KtpModel?> extractKtpData(File imageFile) async {
    try {
      debugPrint('========================================');
      debugPrint('========== KTP EXTRACTOR SERVICE =====');
      debugPrint('Processing image: ${imageFile.path}');
      debugPrint('========================================');

      // Gunakan KtpExtractor untuk mengekstrak data
      // Method extractKtp menerima File
      final ktpData = await KtpExtractor.extractKtp(imageFile);

      debugPrint('✅ KTP data extracted successfully');
      debugPrint('KTP Data object: $ktpData');
      debugPrint('========================================');

      // Convert KtpModel ke Map<String, String>
      return ktpData;
    } catch (e, stackTrace) {
      debugPrint('❌ Error extracting KTP data: $e');
      debugPrint('Stack trace: $stackTrace');
      return null;
    }
  }

  /// Mengekstrak data KTP dari path file gambar
  /// 
  /// [imagePath]: Path file gambar KTP
  /// Returns: Map berisi data KTP yang berhasil diekstrak
  Future<KtpModel?> extractKtpDataFromPath(String imagePath) async {
    final imageFile = File(imagePath);
    return await extractKtpData(imageFile);
  }
}

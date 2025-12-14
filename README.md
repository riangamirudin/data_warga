# DataWarga

Aplikasi Manajemen Data Warga dengan Flutter menggunakan Clean Architecture, Dio, dan Bloc.

## Deskripsi

DataWarga adalah aplikasi mobile untuk manajemen data warga yang dibangun dengan:
- **Clean Architecture** - Pemisahan layer yang jelas (Domain, Data, Presentation)
- **Dio** - HTTP client untuk komunikasi dengan API
- **Bloc** - State management untuk mengelola state aplikasi
- **Get It** - Dependency injection

## Platform

Aplikasi ini mendukung:
- 📱 Android
- 🍎 iOS
- 💻 Web
- 🪟 Windows
- 🖥️ macOS
- 🐧 Linux

## Getting Started

### Prerequisites

- Flutter SDK (3.9.2 atau lebih tinggi)
- Dart SDK
- Android Studio / Xcode (untuk mobile development)

### Installation

1. Clone repository ini
2. Install dependencies:
   ```bash
   flutter pub get
   ```

3. Generate code (jika diperlukan):
   ```bash
   flutter pub run build_runner build --delete-conflicting-outputs
   ```

4. Update API base URL di `lib/core/constants/api_constants.dart`

5. Run aplikasi:
   ```bash
   flutter run
   ```

## Struktur Proyek

Lihat dokumentasi lengkap di [README_SETUP.md](README_SETUP.md) untuk informasi tentang struktur Clean Architecture dan cara membuat feature baru.

## License

Copyright © 2025 DataWarga. All rights reserved.

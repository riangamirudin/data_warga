import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_borders.dart';
import 'tambah_data_page.dart';
import 'detail_warga_page.dart';

class DataPage extends StatefulWidget {
  const DataPage({super.key});

  @override
  State<DataPage> createState() => _DataPageState();
}

class _DataPageState extends State<DataPage> {
  final _searchController = TextEditingController();
  String _selectedFilter = 'Semua';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Data Warga',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const TambahDataPage(),
                        ),
                      );
                    },
                    color: AppColors.primary,
                    style: OutlinedButton.styleFrom(
                      backgroundColor: AppColors.primary.withValues(alpha: 0.1)
                    ),
                    icon: Icon(Icons.add)
                  )
                ],
              ),
            ),

            // Search and Filter Section
            Column(
              children: [
                // Search Bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Cari nama, NIK, atau alamat...',
                      hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary.withValues(alpha: 0.6),
                      ),
                      prefixIcon: Icon(
                        Icons.search,
                        color: AppColors.textSecondary,
                      ),
                      suffixIcon: GestureDetector(
                        onTap: () {
                          debugPrint('Tapped');
                        },
                        child: Container(
                          margin: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.primaryLight.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            Icons.tune,
                            color: AppColors.primaryLight,
                            size: 20,
                          ),
                        ),
                      ),
                      filled: true,
                      fillColor: AppColors.backgroundLight,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppBorders.medium),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
            
                Divider(
                  height: 24,
                  color: AppColors.border,
                ),
            
                // Filter Buttons
                SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildFilterButton('Semua'),
                      const SizedBox(width: 8),
                      _buildFilterButton('Warga Tetap'),
                      const SizedBox(width: 8),
                      _buildFilterButton('Warga Sementara'),
                      const SizedBox(width: 8),
                      _buildFilterButton('Lansia'),
                      const SizedBox(width: 8),
                      IconButton(
                        onPressed: () {}, 
                        style: OutlinedButton.styleFrom(
                          backgroundColor: AppColors.white,
                        ),
                        icon: Icon(Icons.add, color: AppColors.primary,)
                      )
                    ],
                  ),
                ),
            
                const SizedBox(height: 12),
            
                // Sync Status Banner
                Container(
                  margin: EdgeInsets.symmetric(horizontal: 16),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.success.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppBorders.small),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.max,
                    children: [
                      Icon(
                        Icons.sync,
                        size: 16,
                        color: AppColors.success,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Terakhir sinkronisasi: Baru saja',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.success,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // List Penduduk
            Expanded(
              child: ListView(
                physics: BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  _buildResidentItem(
                    name: 'Ahmad Supriyadi',
                    detail: 'Kepala Keluarga • RT 01 / RW 03',
                    statusTag: 'KK',
                    statusColor: AppColors.primary,
                    avatar: _buildAvatarWithInitials('AS', AppColors.primary),
                    hasOnlineStatus: true,
                    data: {
                      'nik': '3201234567890001',
                      'jenisKelamin': 'Laki-laki',
                      'tempatLahir': 'Jakarta',
                      'tanggalLahir': '12-05-1980',
                      'agama': 'Islam',
                      'statusPerkawinan': 'Menikah',
                      'alamat': 'Jl. Merpati Indah No. 45, RT 004/RW 012, Kelurahan Kebon Jeruk, Kecamatan Kebon Jeruk, Jakarta Barat',
                      'telepon': '081234567890',
                      'whatsapp': '081234567890',
                      'kategori': ['Warga Tetap', 'Kepala Keluarga'],
                      'lastUpdate': 'Hari ini, 09:41',
                    },
                  ),
                  _buildResidentItem(
                    name: 'Siti Aminah',
                    detail: 'Warga Sementara • RT 02 / RW 03',
                    statusTag: 'SMTR',
                    statusColor: AppColors.warning,
                    avatar: _buildAvatarWithInitials('SA', AppColors.accent),
                    data: {
                      'nik': '3201234567890002',
                      'jenisKelamin': 'Perempuan',
                      'tempatLahir': 'Bandung',
                      'tanggalLahir': '15-08-1990',
                      'agama': 'Islam',
                      'statusPerkawinan': 'Belum Menikah',
                      'alamat': 'Jl. Cendana No. 12, RT 002/RW 003',
                      'telepon': '081234567891',
                      'whatsapp': '081234567891',
                      'kategori': ['Warga Sementara'],
                      'lastUpdate': 'Kemarin, 14:30',
                    },
                  ),
                  _buildResidentItem(
                    name: 'Budi Jatmiko',
                    detail: 'Pemuda / Karang Taruna',
                    avatar: _buildAvatarWithInitials('BJ', AppColors.info),
                    data: {
                      'nik': '3201234567890003',
                      'jenisKelamin': 'Laki-laki',
                      'tempatLahir': 'Surabaya',
                      'tanggalLahir': '20-03-1995',
                      'agama': 'Islam',
                      'statusPerkawinan': 'Belum Menikah',
                      'alamat': 'Jl. Pemuda No. 8, RT 001/RW 001',
                      'telepon': '081234567892',
                      'whatsapp': '081234567892',
                      'kategori': ['Pemuda'],
                      'lastUpdate': 'Hari ini, 08:15',
                    },
                  ),
                  _buildResidentItem(
                    name: 'Dedi Kurniawan',
                    detail: 'Warga Tetap • RT 01 / RW 03',
                    statusTag: 'KK',
                    statusColor: AppColors.primary,
                    avatar: _buildAvatarWithInitials('DK', AppColors.secondary),
                    data: {
                      'nik': '3201234567890004',
                      'jenisKelamin': 'Laki-laki',
                      'tempatLahir': 'Jakarta',
                      'tanggalLahir': '10-11-1975',
                      'agama': 'Islam',
                      'statusPerkawinan': 'Menikah',
                      'alamat': 'Jl. Raya No. 25, RT 001/RW 003',
                      'telepon': '081234567893',
                      'whatsapp': '081234567893',
                      'kategori': ['Warga Tetap', 'Kepala Keluarga'],
                      'lastUpdate': 'Hari ini, 10:20',
                    },
                  ),
                  _buildResidentItem(
                    name: 'Rina Wati',
                    detail: 'Ibu Rumah Tangga',
                    avatar: _buildAvatarWithInitials('RW', AppColors.accentDark),
                    data: {
                      'nik': '3201234567890005',
                      'jenisKelamin': 'Perempuan',
                      'tempatLahir': 'Jakarta',
                      'tanggalLahir': '05-07-1985',
                      'agama': 'Islam',
                      'statusPerkawinan': 'Menikah',
                      'alamat': 'Jl. Melati No. 30, RT 003/RW 002',
                      'telepon': '081234567894',
                      'whatsapp': '081234567894',
                      'kategori': ['Warga Tetap'],
                      'lastUpdate': 'Kemarin, 16:45',
                    },
                  ),
                  _buildResidentItem(
                    name: 'Nurul Hidayah',
                    detail: 'Mahasiswa • Kost Melati',
                    avatar: _buildAvatarWithInitials('NH', AppColors.infoLight),
                    data: {
                      'nik': '3201234567890006',
                      'jenisKelamin': 'Perempuan',
                      'tempatLahir': 'Yogyakarta',
                      'tanggalLahir': '25-12-2000',
                      'agama': 'Islam',
                      'statusPerkawinan': 'Belum Menikah',
                      'alamat': 'Kost Melati, Jl. Kampus No. 5',
                      'telepon': '081234567895',
                      'whatsapp': '081234567895',
                      'kategori': ['Mahasiswa'],
                      'lastUpdate': 'Hari ini, 07:30',
                    },
                  ),
                  _buildResidentItem(
                    name: 'Budi Jatmiko',
                    detail: 'Pemuda / Karang Taruna',
                    avatar: _buildAvatarWithInitials('BJ', AppColors.info),
                    data: {
                      'nik': '3201234567890003',
                      'jenisKelamin': 'Laki-laki',
                      'tempatLahir': 'Surabaya',
                      'tanggalLahir': '20-03-1995',
                      'agama': 'Islam',
                      'statusPerkawinan': 'Belum Menikah',
                      'alamat': 'Jl. Pemuda No. 8, RT 001/RW 001',
                      'telepon': '081234567892',
                      'whatsapp': '081234567892',
                      'kategori': ['Pemuda'],
                      'lastUpdate': 'Hari ini, 08:15',
                    },
                  ),
                  _buildResidentItem(
                    name: 'Dedi Kurniawan',
                    detail: 'Warga Tetap • RT 01 / RW 03',
                    statusTag: 'KK',
                    statusColor: AppColors.primary,
                    avatar: _buildAvatarWithInitials('DK', AppColors.secondary),
                    data: {
                      'nik': '3201234567890004',
                      'jenisKelamin': 'Laki-laki',
                      'tempatLahir': 'Jakarta',
                      'tanggalLahir': '10-11-1975',
                      'agama': 'Islam',
                      'statusPerkawinan': 'Menikah',
                      'alamat': 'Jl. Raya No. 25, RT 001/RW 003',
                      'telepon': '081234567893',
                      'whatsapp': '081234567893',
                      'kategori': ['Warga Tetap', 'Kepala Keluarga'],
                      'lastUpdate': 'Hari ini, 10:20',
                    },
                  ),
                  _buildResidentItem(
                    name: 'Rina Wati',
                    detail: 'Ibu Rumah Tangga',
                    avatar: _buildAvatarWithInitials('RW', AppColors.accentDark),
                    data: {
                      'nik': '3201234567890005',
                      'jenisKelamin': 'Perempuan',
                      'tempatLahir': 'Jakarta',
                      'tanggalLahir': '05-07-1985',
                      'agama': 'Islam',
                      'statusPerkawinan': 'Menikah',
                      'alamat': 'Jl. Melati No. 30, RT 003/RW 002',
                      'telepon': '081234567894',
                      'whatsapp': '081234567894',
                      'kategori': ['Warga Tetap'],
                      'lastUpdate': 'Kemarin, 16:45',
                    },
                  ),
                  _buildResidentItem(
                    name: 'Nurul Hidayah',
                    detail: 'Mahasiswa • Kost Melati',
                    avatar: _buildAvatarWithInitials('NH', AppColors.infoLight),
                    data: {
                      'nik': '3201234567890006',
                      'jenisKelamin': 'Perempuan',
                      'tempatLahir': 'Yogyakarta',
                      'tanggalLahir': '25-12-2000',
                      'agama': 'Islam',
                      'statusPerkawinan': 'Belum Menikah',
                      'alamat': 'Kost Melati, Jl. Kampus No. 5',
                      'telepon': '081234567895',
                      'whatsapp': '081234567895',
                      'kategori': ['Mahasiswa'],
                      'lastUpdate': 'Hari ini, 07:30',
                    },
                  ),
                  _buildResidentItem(
                    name: 'Budi Jatmiko',
                    detail: 'Pemuda / Karang Taruna',
                    avatar: _buildAvatarWithInitials('BJ', AppColors.info),
                    data: {
                      'nik': '3201234567890003',
                      'jenisKelamin': 'Laki-laki',
                      'tempatLahir': 'Surabaya',
                      'tanggalLahir': '20-03-1995',
                      'agama': 'Islam',
                      'statusPerkawinan': 'Belum Menikah',
                      'alamat': 'Jl. Pemuda No. 8, RT 001/RW 001',
                      'telepon': '081234567892',
                      'whatsapp': '081234567892',
                      'kategori': ['Pemuda'],
                      'lastUpdate': 'Hari ini, 08:15',
                    },
                  ),
                  _buildResidentItem(
                    name: 'Dedi Kurniawan',
                    detail: 'Warga Tetap • RT 01 / RW 03',
                    statusTag: 'KK',
                    statusColor: AppColors.primary,
                    avatar: _buildAvatarWithInitials('DK', AppColors.secondary),
                    data: {
                      'nik': '3201234567890004',
                      'jenisKelamin': 'Laki-laki',
                      'tempatLahir': 'Jakarta',
                      'tanggalLahir': '10-11-1975',
                      'agama': 'Islam',
                      'statusPerkawinan': 'Menikah',
                      'alamat': 'Jl. Raya No. 25, RT 001/RW 003',
                      'telepon': '081234567893',
                      'whatsapp': '081234567893',
                      'kategori': ['Warga Tetap', 'Kepala Keluarga'],
                      'lastUpdate': 'Hari ini, 10:20',
                    },
                  ),
                  _buildResidentItem(
                    name: 'Rina Wati',
                    detail: 'Ibu Rumah Tangga',
                    avatar: _buildAvatarWithInitials('RW', AppColors.accentDark),
                    data: {
                      'nik': '3201234567890005',
                      'jenisKelamin': 'Perempuan',
                      'tempatLahir': 'Jakarta',
                      'tanggalLahir': '05-07-1985',
                      'agama': 'Islam',
                      'statusPerkawinan': 'Menikah',
                      'alamat': 'Jl. Melati No. 30, RT 003/RW 002',
                      'telepon': '081234567894',
                      'whatsapp': '081234567894',
                      'kategori': ['Warga Tetap'],
                      'lastUpdate': 'Kemarin, 16:45',
                    },
                  ),
                  _buildResidentItem(
                    name: 'Nurul Hidayah',
                    detail: 'Mahasiswa • Kost Melati',
                    avatar: _buildAvatarWithInitials('NH', AppColors.infoLight),
                    data: {
                      'nik': '3201234567890006',
                      'jenisKelamin': 'Perempuan',
                      'tempatLahir': 'Yogyakarta',
                      'tanggalLahir': '25-12-2000',
                      'agama': 'Islam',
                      'statusPerkawinan': 'Belum Menikah',
                      'alamat': 'Kost Melati, Jl. Kampus No. 5',
                      'telepon': '081234567895',
                      'whatsapp': '081234567895',
                      'kategori': ['Mahasiswa'],
                      'lastUpdate': 'Hari ini, 07:30',
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterButton(String label) {
    final isSelected = _selectedFilter == label;
    return InkWell(
      onTap: () {
        setState(() {
          _selectedFilter = label;
        });
      },
      borderRadius: BorderRadius.circular(AppBorders.large),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(AppBorders.large),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: isSelected ? Colors.white : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildResidentItem({
    required String name,
    required String detail,
    String? statusTag,
    Color? statusColor,
    required Widget avatar,
    bool hasOnlineStatus = false,
    Map<String, dynamic>? data,
  }) {
    return InkWell(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => DetailWargaPage(
              nama: name,
              nik: data?['nik'] ?? '3201234567890001',
              jenisKelamin: data?['jenisKelamin'] ?? 'Laki-laki',
              tempatLahir: data?['tempatLahir'] ?? 'Jakarta',
              tanggalLahir: data?['tanggalLahir'] ?? '12-05-1980',
              agama: data?['agama'] ?? 'Islam',
              statusPerkawinan: data?['statusPerkawinan'] ?? 'Menikah',
              alamat: data?['alamat'] ?? 'Jl. Merpati Indah No. 45, RT 004/RW 012, Kelurahan Kebon Jeruk, Kecamatan Kebon Jeruk, Jakarta Barat',
              telepon: data?['telepon'] ?? '081234567890',
              whatsapp: data?['whatsapp'] ?? '081234567890',
              kategori: data?['kategori'] != null 
                  ? List<String>.from(data!['kategori'])
                  : ['Warga Tetap', 'Kepala Keluarga'],
              lastUpdate: data?['lastUpdate'] ?? 'Hari ini, 09:41',
            ),
          ),
        );
      },
      borderRadius: BorderRadius.circular(AppBorders.medium),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppBorders.medium),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Avatar
            Stack(
              children: [
                avatar,
                if (hasOnlineStatus)
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: AppColors.success,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white,
                          width: 2,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 12),
            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        detail,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      if (statusTag != null) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: statusColor ?? AppColors.primary,
                            borderRadius: BorderRadius.circular(AppBorders.small),
                          ),
                          child: Text(
                            statusTag,
                            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            // Arrow Icon
            Icon(
              Icons.chevron_right,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatarWithInitials(String initials, Color backgroundColor) {
    return CircleAvatar(
      radius: 24,
      backgroundColor: backgroundColor,
      child: Text(
        initials,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

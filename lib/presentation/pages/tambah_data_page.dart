import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';
import 'package:ktp_extractor/ktp_extractor.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_borders.dart';
import '../../core/formatters/date_input_formatter.dart';
import '../widgets/app_button.dart';
import 'scan_ocr_page.dart';

class TambahDataPage extends StatefulWidget {
  const TambahDataPage({super.key});

  @override
  State<TambahDataPage> createState() => _TambahDataPageState();
}

class _TambahDataPageState extends State<TambahDataPage> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _nikController = TextEditingController();
  final _tanggalLahirController = TextEditingController();
  final _blokRumahController = TextEditingController();
  final _teleponController = TextEditingController();
  
  String _jenisKelamin = 'Laki-laki';
  String? _selectedKategori;

  @override
  void dispose() {
    _namaController.dispose();
    _nikController.dispose();
    _tanggalLahirController.dispose();
    _blokRumahController.dispose();
    _teleponController.dispose();
    super.dispose();
  }

  Future<void> _selectDate([DateTime? initialDate]) async {
    // Parse tanggal dari controller jika ada, atau gunakan initialDate yang diberikan
    DateTime? parsedDate;
    
    if (initialDate != null) {
      parsedDate = initialDate;
    } else if (_tanggalLahirController.text.isNotEmpty) {
      // Coba parse dari format dd/MM/yyyy atau dd-MM-yyyy
      try {
        final dateStr = _tanggalLahirController.text.replaceAll('/', '-');
        final parts = dateStr.split('-');
        if (parts.length == 3) {
          final day = int.parse(parts[0]);
          final month = int.parse(parts[1]);
          final year = int.parse(parts[2]);
          parsedDate = DateTime(year, month, day);
        }
      } catch (e) {
        debugPrint('Error parsing date from controller: $e');
      }
    }
    
    // Gunakan parsedDate jika berhasil, atau DateTime.now() sebagai fallback
    final DateTime initialDateToUse = parsedDate ?? DateTime.now();
    
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDateToUse,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      locale: const Locale('id', 'ID'),
      builder: (context, child) {
        return Theme(
          data: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: AppColors.textPrimary,
              secondary: AppColors.primary,
              onSecondary: Colors.white,
            ),
            dialogTheme: DialogThemeData(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppBorders.medium),
              ),
              backgroundColor: Colors.white,
            ),
            datePickerTheme: DatePickerThemeData(
              backgroundColor: Colors.white,
              headerBackgroundColor: AppColors.primary,
              headerForegroundColor: Colors.white,
              dayStyle: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 14,
              ),
              weekdayStyle: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
              yearStyle: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 14,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppBorders.medium),
              ),
              rangeSelectionBackgroundColor: AppColors.primary.withValues(alpha: 0.1),
              rangeSelectionOverlayColor: WidgetStateColor.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return AppColors.primary;
                }
                return AppColors.primary.withValues(alpha: 0.1);
              }),
              todayForegroundColor: WidgetStateProperty.all(AppColors.white),
              todayBackgroundColor: WidgetStateProperty.all(AppColors.primaryLight),
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: AppColors.primary,
                textStyle: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _tanggalLahirController.text = DateFormat('dd/MM/yyyy').format(picked);
      });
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
        title: const Text('Tambah Data Penduduk'),
        actions: [
          TextButton(
            onPressed: () {
              if (_formKey.currentState!.validate()) {
                // TODO: Implement save
                Navigator.of(context).pop();
              }
            },
            child: Text(
              'Simpan',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // DATA DIRI Section
              _buildSectionCard(
                title: 'DATA DIRI',
                trailing: AppButton(
                  onPressed: () async {
                    final result = await Navigator.push<KtpModel?>(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ScanOcrPage(),
                      ),
                    );

                    debugPrint(result.toString());
                    
                    if (result != null) {
                      _fillFormFromOcr(result);
                    }
                  }, 
                  size: AppButtonSize.xsmall,
                  icon: FontAwesomeIcons.idCard,
                  label: "Scan data diri",
                ),
                children: [
                  _buildTextField(
                    controller: _namaController,
                    label: 'Nama Lengkap',
                    hint: 'Masukkan nama lengkap',
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Nama lengkap tidak boleh kosong';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: _nikController,
                    label: 'NIK',
                    hint: 'Nomor Induk Kependudukan',
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'NIK tidak boleh kosong';
                      }
                      if (value.length != 16) {
                        return 'NIK harus 16 digit';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: _tanggalLahirController,
                    label: 'Tanggal Lahir',
                    hint: 'dd/mm/yyyy',
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      DateInputFormatter(),
                    ],
                    suffixIcon: IconButton(
                      onPressed: _selectDate,
                      icon: const Icon(FontAwesomeIcons.calendarDays, size: 20, color: AppColors.textSecondary,),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Tanggal lahir tidak boleh kosong';
                      }
                      if (!_isValidDate(value)) {
                        return 'Format tanggal tidak valid (dd/mm/yyyy)';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  _buildGenderSelector(),
                ],
              ),
              
              const SizedBox(height: 16),
              
              // ALAMAT & KONTAK Section
              _buildSectionCard(
                title: 'ALAMAT & KONTAK',
                children: [
                  _buildAddressCard(),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: _blokRumahController,
                    label: 'Pilih Blok / Nomor Rumah',
                    hint: 'Ketik Blok/Nomor Rumah',
                    suffixIcon: GestureDetector(
                      onTap: () {
                        debugPrint('on denah');
                      },
                      child: Image.asset("assets/images/img_denah.png", width: 16, height: 16,)
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: _teleponController,
                    label: 'Nomor Telepon / WhatsApp',
                    hint: '0812xxxx',
                    keyboardType: TextInputType.phone,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Nomor telepon tidak boleh kosong';
                      }
                      return null;
                    },
                  ),
                ],
              ),
              
              const SizedBox(height: 16),
              
              // KLASIFIKASI PENDUDUK Section
              _buildSectionCard(
                title: 'KLASIFIKASI PENDUDUK',
                children: [
                  _buildCategorySelector(),
                  const SizedBox(height: 12),
                  
                ],
              ),
              
              Container(
                margin: EdgeInsets.only(top: 10),
                padding: EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: AppColors.infoLight.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppBorders.small),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Kategori tidak tersedia?',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () {
                        // TODO: Navigate to add category
                      },
                      icon: Icon(
                        FontAwesomeIcons.circlePlus,
                        color: AppColors.primary,
                        size: 18,
                      ),
                      label: Text(
                        'Tambah Baru',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 100), // Space for bottom button
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(
            top: BorderSide(
              color: AppColors.border,
              width: 1,
            ),
          ),
        ),
        child: AppButton(
          label: 'Simpan Data',
          icon: Icons.save,
          type: AppButtonType.filled,
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              // TODO: Implement save data
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Data berhasil disimpan'),
                  backgroundColor: AppColors.success,
                ),
              );
              Navigator.of(context).pop();
            }
          },
        ),
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    Widget? trailing,
    required List<Widget> children,
  }) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            trailing ?? SizedBox.shrink(),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ...children,
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    TextInputType? keyboardType,
    bool readOnly = false,
    VoidCallback? onTap,
    Widget? suffixIcon,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      readOnly: readOnly,
      onTap: onTap,
      inputFormatters: inputFormatters,
      validator: validator,
      decoration: InputDecoration(
        hintText: hint,
        labelText: label,
        labelStyle: Theme.of(context).textTheme.titleMedium,
        floatingLabelBehavior: FloatingLabelBehavior.always,
        hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: AppColors.textSecondary.withValues(alpha: 0.6),
        ),
        suffixIcon: suffixIcon,
        border: UnderlineInputBorder(
          borderSide: BorderSide(
            color: AppColors.border,
            width: 0.5,
          ),
        ),
        enabledBorder: UnderlineInputBorder(
          borderSide: BorderSide(
            color: AppColors.border,
            width: 0.5,
          ),
        ),
        focusedBorder: UnderlineInputBorder(
          borderSide: BorderSide(
            color: AppColors.primary,
            width: 2,
          ),
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          vertical: 12,
        ),
      ),
    );
  }

  Widget _buildGenderSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Jenis Kelamin',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimary),
        ),
        const SizedBox(height: 8),
        _buildGenderToggle(),
      ],
    );
  }

  Widget _buildGenderToggle() {
    final isLakiLaki = _jenisKelamin == 'Laki-laki';
    
    return LayoutBuilder(
      builder: (context, constraints) {
        final itemWidth = (constraints.maxWidth - 8) / 2; // Minus padding
        
        return Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: AppColors.backgroundDark,
            borderRadius: BorderRadius.circular(AppBorders.small),
          ),
          child: Stack(
            children: [
              // Animated sliding indicator
              AnimatedPositioned(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                left: isLakiLaki ? 2 : itemWidth - 2,
                top: 2,
                bottom: 2,
                width: itemWidth,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(AppBorders.small),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                ),
              ),
              // Options
              Row(
                children: [
                  Expanded(
                    child: _buildToggleOption(
                      label: 'Laki-laki',
                      isSelected: isLakiLaki,
                      onTap: () {
                        setState(() {
                          _jenisKelamin = 'Laki-laki';
                        });
                      },
                    ),
                  ),
                  Expanded(
                    child: _buildToggleOption(
                      label: 'Perempuan',
                      isSelected: !isLakiLaki,
                      onTap: () {
                        setState(() {
                          _jenisKelamin = 'Perempuan';
                        });
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildToggleOption({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppBorders.small),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Center(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: isSelected
                  ? AppColors.primary
                  : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAddressCard() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.backgroundLight,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Icon(
            Icons.location_on,
            color: AppColors.textSecondary,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Alamat Lingkungan',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Perumahan Griya Indah, RT 005 / RW 002',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategorySelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Kategori',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimary),

        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: () {
            // TODO: Show category dropdown
            showModalBottomSheet(
              context: context,
              builder: (context) => Container(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      height: 8,
                      width: 40,
                      decoration: BoxDecoration(
                        color: AppColors.border,
                        borderRadius: BorderRadius.circular(AppBorders.small),
                      ),
                    ),
                    ListTile(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.all(Radius.circular(AppBorders.small))
                      ),
                      title: const Text('Keluarga'),
                      onTap: () {
                        setState(() {
                          _selectedKategori = 'Keluarga';
                        });
                        Navigator.pop(context);
                      },
                    ),
                    ListTile(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.all(Radius.circular(AppBorders.small))
                      ),
                      title: const Text('Lansia'),
                      onTap: () {
                        setState(() {
                          _selectedKategori = 'Lansia';
                        });
                        Navigator.pop(context);
                      },
                    ),
                    ListTile(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.all(Radius.circular(AppBorders.small))
                      ),
                      title: const Text('Balita'),
                      onTap: () {
                        setState(() {
                          _selectedKategori = 'Balita';
                        });
                        Navigator.pop(context);
                      },
                    ),
                  ],
                ),
              ),
            );
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _selectedKategori ?? 'Pilih Kategori',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: _selectedKategori != null
                        ? AppColors.textPrimary
                        : AppColors.textSecondary.withValues(alpha: 0.6),
                  ),
                ),
                Icon(
                  Icons.unfold_more,
                  color: AppColors.textSecondary,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  bool _isValidDate(String dateString) {
    try {
      final parts = dateString.split('/');
      if (parts.length != 3) return false;
      
      final day = int.parse(parts[0]);
      final month = int.parse(parts[1]);
      final year = int.parse(parts[2]);
      
      if (day < 1 || day > 31) return false;
      if (month < 1 || month > 12) return false;
      if (year < 1900 || year > DateTime.now().year) return false;
      
      final date = DateTime(year, month, day);
      if (date.year != year || date.month != month || date.day != day) {
        return false;
      }
      
      if (date.isAfter(DateTime.now())) return false;
      
      return true;
    } catch (e) {
      return false;
    }
  }

  void _fillFormFromOcr(KtpModel? ocrData) {
    setState(() {
      _namaController.text = ocrData?.name ?? '';
      _nikController.text = ocrData?.nik ?? '';
      
      String extractedBirthDay = ocrData?.birthDay ?? '';
      if (extractedBirthDay.isNotEmpty) {
        // Format tanggal dari OCR (biasanya dd-MM-yyyy) ke dd/MM/yyyy
        _tanggalLahirController.text = extractedBirthDay.replaceAll('-', '/');
      }
      _jenisKelamin = ocrData?.gender ?? '';
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Data berhasil diisi. Silakan lengkapi data lainnya.'),
        backgroundColor: AppColors.success,
        duration: const Duration(seconds: 2),
      ),
    );
  }
}


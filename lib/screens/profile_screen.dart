import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/user_settings.dart';
import '../theme/theme_controller.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final DatabaseHelper _database = DatabaseHelper.instance;

  UserSettings? _settings;
  bool _isLoading = true;
  bool _isSaving = false;

  static const Color primaryColor = Color(0xFF7357E8);
  static const Color secondaryColor = Color(0xFF9B7AF5);

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    try {
      final settings = await _database.getUserSettings();

      if (!mounted) return;

      setState(() {
        _settings = settings;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => _isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memuat profil: $e')),
      );
    }
  }

  String _formatCurrency(int amount) {
    final formatted = amount.toString().replaceAllMapped(
          RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
          (match) => '${match[1]}.',
        );

    return 'Rp $formatted';
  }

  String _formatDate(String? date) {
    if (date == null || date.isEmpty) return 'Belum diatur';

    try {
      final parsed = DateTime.parse(date);
      return '${parsed.day.toString().padLeft(2, '0')}/'
          '${parsed.month.toString().padLeft(2, '0')}/'
          '${parsed.year}';
    } catch (_) {
      return date;
    }
  }

  String get _initial {
    final name = _settings?.userName.trim() ?? '';
    return name.isEmpty ? 'S' : name[0].toUpperCase();
  }

  Future<void> _saveSettings(UserSettings updated) async {
    setState(() => _isSaving = true);

    try {
      await _database.saveUserSettings(updated);
      appThemeMode.value =
          updated.themeMode == 'dark' ? ThemeMode.dark : ThemeMode.light;

      if (!mounted) return;

      setState(() {
        _settings = updated;
        _isSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pengaturan berhasil disimpan'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() => _isSaving = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan: $e')),
      );
    }
  }

  Future<void> _editName() async {
    final controller = TextEditingController(
      text: _settings!.userName,
    );

    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ubah Nama Pengguna'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Nama pengguna',
            hintText: 'Masukkan nama kamu',
            prefixIcon: Icon(Icons.person_outline),
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              final name = controller.text.trim();
              if (name.isNotEmpty) {
                Navigator.pop(context, name);
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    controller.dispose();

    if (result != null && mounted) {
      await _saveSettings(
        UserSettings(
          id: _settings!.id,
          userName: result,
          monthlyBudget: _settings!.monthlyBudget,
          nextAllowanceDate: _settings!.nextAllowanceDate,
          themeMode: _settings!.themeMode,
        ),
      );
    }
  }

  Future<void> _editBudget() async {
    final controller = TextEditingController(
      text: _settings!.monthlyBudget.toString(),
    );

    final result = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Anggaran Bulanan'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Anggaran (Rp)',
            hintText: 'Contoh: 2000000',
            prefixIcon: Icon(Icons.account_balance_wallet_outlined),
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              final amount = int.tryParse(
                controller.text.replaceAll('.', '').trim(),
              );

              if (amount != null && amount >= 0) {
                Navigator.pop(context, amount);
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    controller.dispose();

    if (result != null && mounted) {
      await _saveSettings(
        UserSettings(
          id: _settings!.id,
          userName: _settings!.userName,
          monthlyBudget: result,
          nextAllowanceDate: _settings!.nextAllowanceDate,
          themeMode: _settings!.themeMode,
        ),
      );
    }
  }

  Future<void> _editAllowanceDate() async {
    DateTime initialDate = DateTime.now();

    final currentDate = _settings!.nextAllowanceDate;

    if (currentDate != null && currentDate.isNotEmpty) {
      try {
        initialDate = DateTime.parse(currentDate);
      } catch (_) {}
    }

    final today = DateTime.now();
    final todayOnly = DateTime(today.year, today.month, today.day);

    if (initialDate.isBefore(todayOnly)) {
      initialDate = todayOnly;
    }

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: todayOnly,
      lastDate: DateTime(2100),
      helpText: 'Pilih tanggal uang saku',
    );

    if (picked != null && mounted) {
      final date = '${picked.year.toString().padLeft(4, '0')}-'
          '${picked.month.toString().padLeft(2, '0')}-'
          '${picked.day.toString().padLeft(2, '0')}';

      await _saveSettings(
        UserSettings(
          id: _settings!.id,
          userName: _settings!.userName,
          monthlyBudget: _settings!.monthlyBudget,
          nextAllowanceDate: date,
          themeMode: _settings!.themeMode,
        ),
      );
    }
  }

  Future<void> _toggleTheme(bool isDark) async {
    await _saveSettings(
      UserSettings(
        id: _settings!.id,
        userName: _settings!.userName,
        monthlyBudget: _settings!.monthlyBudget,
        nextAllowanceDate: _settings!.nextAllowanceDate,
        themeMode: isDark ? 'dark' : 'light',
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 30),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFF6545E8),
            Color(0xFF9275F5),
            Color(0xFFB49BFF),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -30,
            top: -35,
            child: _decorationCircle(140),
          ),
          Positioned(
            left: -45,
            bottom: -50,
            child: _decorationCircle(110),
          ),
          Column(
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Profil Saya',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.settings_rounded,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white,
                    width: 2.5,
                  ),
                ),
                child: CircleAvatar(
                  radius: 43,
                  backgroundColor: Colors.white,
                  child: Text(
                    _initial,
                    style: const TextStyle(
                      fontSize: 38,
                      fontWeight: FontWeight.bold,
                      color: primaryColor,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                _settings!.userName.isEmpty
                    ? 'Pengguna SAKUKU'
                    : _settings!.userName,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 7),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.20),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.verified_rounded,
                      size: 15,
                      color: Colors.white,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'Pengguna SAKUKU',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              OutlinedButton.icon(
                onPressed: _isSaving ? null : _editName,
                icon: const Icon(Icons.edit_rounded, size: 17),
                label: const Text('Edit Profil'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.white70),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _decorationCircle(double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        shape: BoxShape.circle,
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(
        top: 25,
        bottom: 13,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: primaryColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(
              icon,
              size: 19,
              color: primaryColor,
            ),
          ),
          const SizedBox(width: 10),
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBudgetCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF7357E8),
            Color(0xFF9679F5),
          ],
        ),
        borderRadius: BorderRadius.circular(23),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withValues(alpha: 0.20),
            blurRadius: 16,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.account_balance_wallet_rounded,
                color: Colors.white,
              ),
              SizedBox(width: 9),
              Text(
                'Anggaran Uang Saku Bulanan',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Text(
            _formatCurrency(_settings!.monthlyBudget),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 27,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 17),
          Divider(
            color: Colors.white.withValues(alpha: 0.3),
          ),
          Row(
            children: [
              const Icon(
                Icons.calendar_month_rounded,
                color: Colors.white70,
                size: 18,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Uang saku berikutnya: ${_formatDate(_settings!.nextAllowanceDate)}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                  ),
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                color: Colors.white,
                size: 15,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      color: Theme.of(context).cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(19),
        side: BorderSide(
          color: Theme.of(context).dividerColor.withValues(alpha: 0.12),
        ),
      ),
      child: ListTile(
        onTap: _isSaving ? null : onTap,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 7,
        ),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Icon(
            icon,
            color: color,
            size: 25,
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Text(
            subtitle,
            style: const TextStyle(fontSize: 12),
          ),
        ),
        trailing: Icon(
          Icons.arrow_forward_ios_rounded,
          size: 15,
          color: Colors.grey.shade400,
        ),
      ),
    );
  }

  Widget _buildThemeSetting(bool isDark) {
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(19),
        side: BorderSide(
          color: Theme.of(context).dividerColor.withValues(alpha: 0.12),
        ),
      ),
      child: SwitchListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 7,
        ),
        secondary: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: Colors.orange.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Icon(
            isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
            color: Colors.orange,
            size: 25,
          ),
        ),
        title: const Text(
          'Mode Gelap',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        subtitle: Text(
          isDark ? 'Tema gelap dipilih' : 'Tema terang dipilih',
          style: const TextStyle(fontSize: 12),
        ),
        value: isDark,
        onChanged: _isSaving ? null : _toggleTheme,
        activeThumbColor: primaryColor,
      ),
    );
  }

  Widget _buildAboutCard() {
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(19),
        side: BorderSide(
          color: Theme.of(context).dividerColor.withValues(alpha: 0.12),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(17),
        child: Row(
          children: [
            Container(
              width: 55,
              height: 55,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [primaryColor, secondaryColor],
                ),
                borderRadius: BorderRadius.circular(17),
              ),
              child: const Icon(
                Icons.account_balance_wallet_rounded,
                color: Colors.white,
                size: 29,
              ),
            ),
            const SizedBox(width: 14),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'SAKUKU',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  SizedBox(height: 5),
                  Text(
                    'Pengelola Uang Saku Mahasiswa',
                    style: TextStyle(fontSize: 12),
                  ),
                  SizedBox(height: 5),
                  Text(
                    'Versi 1.0.0',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.verified_rounded,
              color: Colors.green,
              size: 25,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_settings == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Profil')),
        body: Center(
          child: ElevatedButton(
            onPressed: () {
              setState(() => _isLoading = true);
              _loadSettings();
            },
            child: const Text('Muat Ulang'),
          ),
        ),
      );
    }

    final isDark = _settings!.themeMode == 'dark';

    return Scaffold(
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.only(bottom: 35),
            children: [
              _buildHeader(),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionTitle(
                      'Ringkasan Keuangan',
                      Icons.wallet_rounded,
                    ),
                    _buildBudgetCard(),
                    _buildSectionTitle(
                      'Informasi Keuangan',
                      Icons.payments_rounded,
                    ),
                    _buildMenuItem(
                      icon: Icons.account_balance_wallet_rounded,
                      title: 'Anggaran Bulanan',
                      subtitle: _formatCurrency(
                        _settings!.monthlyBudget,
                      ),
                      color: Colors.green,
                      onTap: _editBudget,
                    ),
                    _buildMenuItem(
                      icon: Icons.calendar_month_rounded,
                      title: 'Tanggal Uang Saku',
                      subtitle: _formatDate(
                        _settings!.nextAllowanceDate,
                      ),
                      color: Colors.orange,
                      onTap: _editAllowanceDate,
                    ),
                    _buildSectionTitle(
                      'Pengaturan Aplikasi',
                      Icons.tune_rounded,
                    ),
                    _buildThemeSetting(isDark),
                    _buildSectionTitle(
                      'Tentang Aplikasi',
                      Icons.info_outline_rounded,
                    ),
                    _buildAboutCard(),
                    const SizedBox(height: 30),
                    Center(
                      child: Column(
                        children: [
                          const Icon(
                            Icons.favorite_rounded,
                            color: primaryColor,
                            size: 25,
                          ),
                          const SizedBox(height: 9),
                          const Text(
                            'SAKUKU',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: primaryColor,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            'Kelola Keuangan, Raih Masa Depan',
                            style: TextStyle(
                              color: Colors.grey.shade500,
                              fontSize: 11,
                            ),
                          ),
                          const SizedBox(height: 7),
                          Text(
                            'Made with love',
                            style: TextStyle(
                              color: Colors.grey.shade400,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (_isSaving)
            const Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: LinearProgressIndicator(
                color: primaryColor,
                minHeight: 3,
              ),
            ),
        ],
      ),
    );
  }
}

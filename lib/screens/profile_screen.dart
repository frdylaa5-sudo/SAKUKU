import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/user_settings.dart';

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

      setState(() {
        _isLoading = false;
      });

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
    if (date == null || date.isEmpty) {
      return 'Belum diatur';
    }

    try {
      final parsed = DateTime.parse(date);
      return '${parsed.day.toString().padLeft(2, '0')}/'
          '${parsed.month.toString().padLeft(2, '0')}/'
          '${parsed.year}';
    } catch (_) {
      return date;
    }
  }

  Future<void> _saveSettings(UserSettings updated) async {
    setState(() {
      _isSaving = true;
    });

    try {
      await _database.saveUserSettings(updated);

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

      setState(() {
        _isSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan pengaturan: $e')),
      );
    }
  }

  Future<void> _editName() async {
    final controller = TextEditingController(
      text: _settings!.userName,
    );

    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Ubah Nama Pengguna'),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'Nama pengguna',
              hintText: 'Masukkan nama kamu',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                final name = controller.text.trim();

                if (name.isNotEmpty) {
                  Navigator.pop(dialogContext, name);
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );

    controller.dispose();

    if (result != null && result.isNotEmpty && mounted) {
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
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Anggaran Bulanan'),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Anggaran (Rp)',
              hintText: 'Contoh: 2000000',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                final amount = int.tryParse(
                  controller.text.replaceAll('.', '').trim(),
                );

                if (amount != null && amount >= 0) {
                  Navigator.pop(dialogContext, amount);
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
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
    final currentDate = _settings!.nextAllowanceDate;

    DateTime initialDate = DateTime.now();

    if (currentDate != null && currentDate.isNotEmpty) {
      try {
        initialDate = DateTime.parse(currentDate);
      } catch (_) {}
    }

    final today = DateTime.now();

    if (initialDate.isBefore(
      DateTime(today.year, today.month, today.day),
    )) {
      initialDate = DateTime(today.year, today.month, today.day);
    }

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(today.year, today.month, today.day),
      lastDate: DateTime(2100),
      helpText: 'Pilih tanggal uang saku',
    );

    if (picked != null && mounted) {
      final formattedDate = '${picked.year.toString().padLeft(4, '0')}-'
          '${picked.month.toString().padLeft(2, '0')}-'
          '${picked.day.toString().padLeft(2, '0')}';

      await _saveSettings(
        UserSettings(
          id: _settings!.id,
          userName: _settings!.userName,
          monthlyBudget: _settings!.monthlyBudget,
          nextAllowanceDate: formattedDate,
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

  // HEADER PROFIL

  Widget _buildProfileHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF6545E8),
            Color(0xFF9275F5),
            Color(0xFFB49BFF),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withAlpha(45),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -25,
            top: -35,
            child: Container(
              width: 130,
              height: 130,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withAlpha(20),
              ),
            ),
          ),
          Positioned(
            left: -35,
            bottom: -50,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withAlpha(15),
              ),
            ),
          ),
          Column(
            children: [
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white,
                    width: 2,
                  ),
                ),
                child: const CircleAvatar(
                  radius: 43,
                  backgroundColor: Colors.white,
                  child: Icon(
                    Icons.person_rounded,
                    size: 48,
                    color: primaryColor,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                _settings!.userName,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(35),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Pengguna AturUang',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              OutlinedButton.icon(
                onPressed: _isSaving ? null : _editName,
                icon: const Icon(Icons.edit_rounded, size: 16),
                label: const Text('Ubah Profil'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.white70),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 12,
                  ),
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

  // JUDUL BAGIAN

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(
        top: 26,
        bottom: 12,
      ),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 20,
            decoration: BoxDecoration(
              color: primaryColor,
              borderRadius: BorderRadius.circular(5),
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

  // MENU PENGATURAN

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color iconColor = primaryColor,
  }) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: Theme.of(context).dividerColor.withAlpha(35),
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 8,
        ),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: iconColor.withAlpha(22),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Icon(
            icon,
            color: iconColor,
            size: 24,
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Text(
            subtitle,
            style: TextStyle(
              color: Theme.of(context).textTheme.bodySmall?.color,
              fontSize: 12,
            ),
          ),
        ),
        trailing: Icon(
          Icons.arrow_forward_ios_rounded,
          size: 16,
          color: Colors.grey.shade400,
        ),
        onTap: _isSaving ? null : onTap,
      ),
    );
  }

  // PENGATURAN MODE GELAP

  Widget _buildThemeSetting(bool isDark) {
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: Theme.of(context).dividerColor.withAlpha(35),
        ),
      ),
      child: SwitchListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 8,
        ),
        secondary: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: Colors.amber.withAlpha(25),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Icon(
            isDark ? Icons.dark_mode : Icons.light_mode,
            color: Colors.amber,
          ),
        ),
        title: const Text(
          'Mode Gelap',
          style: TextStyle(
            fontWeight: FontWeight.w600,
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

  // TENTANG APLIKASI

  Widget _buildAboutCard() {
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: Theme.of(context).dividerColor.withAlpha(35),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    primaryColor,
                    secondaryColor,
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(
                Icons.account_balance_wallet_rounded,
                color: Colors.white,
                size: 28,
              ),
            ),
            const SizedBox(width: 14),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'AturUang',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  SizedBox(height: 5),
                  Text(
                    'Aplikasi pengelola keuangan pribadi',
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
            ),
          ],
        ),
      ),
    );
  }

  // TAMPILAN UTAMA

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
              setState(() {
                _isLoading = true;
              });
              _loadSettings();
            },
            child: const Text('Muat Ulang'),
          ),
        ),
      );
    }

    final isDark = _settings!.themeMode == 'dark';

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Profil Saya',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        actions: [
          if (_isSaving)
            const Padding(
              padding: EdgeInsets.all(16),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                ),
              ),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
        children: [
          _buildProfileHeader(),
          _buildSectionTitle('Informasi Keuangan'),
          _buildMenuItem(
            icon: Icons.account_balance_wallet_rounded,
            title: 'Anggaran Bulanan',
            subtitle: _formatCurrency(_settings!.monthlyBudget),
            onTap: _editBudget,
            iconColor: Colors.green,
          ),
          _buildMenuItem(
            icon: Icons.calendar_month_rounded,
            title: 'Tanggal Uang Saku',
            subtitle: _formatDate(_settings!.nextAllowanceDate),
            onTap: _editAllowanceDate,
            iconColor: Colors.orange,
          ),
          _buildSectionTitle('Pengaturan Aplikasi'),
          _buildThemeSetting(isDark),
          _buildSectionTitle('Tentang Aplikasi'),
          _buildAboutCard(),
          const SizedBox(height: 28),
          Center(
            child: Column(
              children: [
                Icon(
                  Icons.favorite_rounded,
                  color: primaryColor.withAlpha(160),
                  size: 22,
                ),
                const SizedBox(height: 8),
                const Text(
                  'AturUang',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Kelola Keuangan, Raih Masa Depan',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Versi 1.0.0',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

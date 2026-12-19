import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'savings_screen.dart';
import '../database/database_helper.dart';
import '../models/transaction_model.dart';
import '../models/user_settings.dart';
import '../utils/currency_formatter.dart';
import 'transaction_screen.dart';
import 'statistics_screen.dart';
import 'profile_screen.dart';

const Color primaryPurple = Color(0xFF7257E8);
const Color lightPurple = Color(0xFFF1EDFF);
const Color backgroundColor = Color(0xFFF8F8FC);
const Color darkText = Color(0xFF25243A);

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      _DashboardPage(
        onAddTransaction: () => _onItemTapped(1),
        onOpenStatistics: () => _onItemTapped(2),
      ),
      const TransactionScreen(),
      const StatisticsScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: pages[_selectedIndex],
      ),
      bottomNavigationBar: NavigationBar(
        height: 72,
        selectedIndex: _selectedIndex,
        onDestinationSelected: _onItemTapped,
        backgroundColor: Colors.white,
        indicatorColor: lightPurple,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long_rounded),
            label: 'Transaksi',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart_rounded),
            label: 'Statistik',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}

// ======================================================
// DASHBOARD
// ======================================================

class _DashboardPage extends StatefulWidget {
  final VoidCallback onAddTransaction;
  final VoidCallback onOpenStatistics;

  const _DashboardPage({
    required this.onAddTransaction,
    required this.onOpenStatistics,
  });

  @override
  State<_DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<_DashboardPage> {
  late Future<_DashboardData> _dashboardFuture;

  @override
  void initState() {
    super.initState();
    _refreshDashboard();
  }

  void _refreshDashboard() {
    _dashboardFuture = _loadDashboard();
  }

  Future<void> _reload() async {
    setState(_refreshDashboard);
    await _dashboardFuture;
  }

  Future<_DashboardData> _loadDashboard() async {
    final db = DatabaseHelper.instance;

    final balance = await db.getBalance();
    final income = await db.getTotalIncome();
    final expense = await db.getTotalExpense();
    final settings = await db.getUserSettings();

    final recent = await db.getTransactionsByDateRange(
      '2000-01-01',
      DateFormat('yyyy-MM-dd').format(DateTime.now()),
    );

    return _DashboardData(
      balance: balance,
      income: income,
      expense: expense,
      settings: settings,
      recentTransactions: recent.take(5).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_DashboardData>(
      future: _dashboardFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(
              color: primaryPurple,
            ),
          );
        }

        if (snapshot.hasError) {
          return _ErrorView(
            message: snapshot.error.toString(),
            onRetry: _reload,
          );
        }

        if (!snapshot.hasData) {
          return const Center(
            child: Text('Data belum tersedia'),
          );
        }

        final data = snapshot.data!;

        final budget = data.settings.monthlyBudget;
        final budgetUsed = data.expense;

        final progress =
            budget <= 0 ? 0.0 : (budgetUsed / budget).clamp(0.0, 1.0);

        final remaining = budget - budgetUsed;

        final today = DateFormat(
          'EEEE, d MMMM yyyy',
          'id',
        ).format(DateTime.now());

        return RefreshIndicator(
          color: primaryPurple,
          onRefresh: _reload,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // HEADER
                _buildHeader(data.settings, today),

                const SizedBox(height: 26),

                // SALDO
                _buildBalanceCard(data),

                const SizedBox(height: 24),

                // QUICK SUMMARY
                const Text(
                  'Ringkasan Keuangan',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: darkText,
                  ),
                ),

                const SizedBox(height: 14),

                Row(
                  children: [
                    Expanded(
                      child: _SummaryCard(
                        title: 'Pemasukan',
                        amount: data.income,
                        icon: Icons.arrow_downward_rounded,
                        color: const Color(0xFF19A974),
                        background: const Color(0xFFE8F8F0),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _SummaryCard(
                        title: 'Pengeluaran',
                        amount: data.expense,
                        icon: Icons.arrow_upward_rounded,
                        color: const Color(0xFFEF6262),
                        background: const Color(0xFFFFEEEE),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Menu Pintasan',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: darkText,
                    ),
                  ),
                ),

                const SizedBox(height: 14),

                GridView.count(
                  crossAxisCount: 3,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio:
                      MediaQuery.of(context).size.width > 900 ? 3.0 : 0.95,
                  children: [
                    _shortcutItem(
                      Icons.account_balance_wallet_rounded,
                      'Kelola Saldo',
                      const Color(0xFFEDE6FF),
                      primaryPurple,
                      () => showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Kelola Saldo'),
                          content: const Text(
                            'Pantau saldo dan kondisi keuanganmu melalui Beranda SAKUKU.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Tutup'),
                            ),
                          ],
                        ),
                      ),
                    ),
                    _shortcutItem(
                      Icons.add_circle_rounded,
                      'Pemasukan',
                      const Color(0xFFE5F8EF),
                      const Color(0xFF159B65),
                      widget.onAddTransaction,
                    ),
                    _shortcutItem(
                      Icons.receipt_long_rounded,
                      'Pengeluaran',
                      const Color(0xFFFFEEEE),
                      const Color(0xFFE65B57),
                      widget.onAddTransaction,
                    ),
                    _shortcutItem(
                      Icons.bar_chart_rounded,
                      'Laporan',
                      const Color(0xFFEAF2FF),
                      const Color(0xFF3976D5),
                      widget.onOpenStatistics,
                    ),
                    _shortcutItem(
                      Icons.lightbulb_rounded,
                      'Tips Hemat',
                      const Color(0xFFFFF5DF),
                      const Color(0xFFD69A20),
                      () => showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Tips Hemat'),
                          content: const Text(
                            'Buat anggaran harian, catat setiap pengeluaran, '
                            'dan sisihkan uang untuk tabungan.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Mengerti'),
                            ),
                          ],
                        ),
                      ),
                    ),
                    _shortcutItem(
                      Icons.savings_rounded,
                      'Target Tabungan',
                      const Color(0xFFFCEAF4),
                      const Color(0xFFCE4F91),
                      () => showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Target Tabungan'),
                          content: const Text(
                            'Tentukan tujuan menabung dan sisihkan uang secara rutin.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Mengerti'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 26),

                const SizedBox(height: 26),

                // BUDGET
                _buildBudgetCard(
                  budget: budget,
                  used: budgetUsed,
                  remaining: remaining,
                  progress: progress,
                ),
                const SizedBox(height: 16),

// REKOMENDASI UANG HARIAN
                _buildDailyRecommendation(
                  remainingBudget: remaining,
                  monthlyBudget: budget,
                ),

                const SizedBox(height: 26),
                const SizedBox(height: 26),

                // TRANSACTION HEADER
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Transaksi Terbaru',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: darkText,
                      ),
                    ),
                    TextButton(
                      onPressed: widget.onAddTransaction,
                      child: const Text(
                        'Lihat transaksi',
                        style: TextStyle(
                          color: primaryPurple,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                // TRANSACTION LIST
                if (data.recentTransactions.isEmpty)
                  _buildEmptyTransactions()
                else
                  ...data.recentTransactions.map(
                    (tx) => _TransactionTile(transaction: tx),
                  ),

                const SizedBox(height: 20),

                // ADD TRANSACTION BUTTON
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton.icon(
                    onPressed: widget.onAddTransaction,
                    icon: const Icon(Icons.add_rounded),
                    label: const Text(
                      'Tambah Transaksi',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryPurple,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // HEADER
  Widget _buildHeader(UserSettings settings, String today) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Halo, Selamat Datang 👋',
                style: TextStyle(
                  color: Color(0xFF85859A),
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                settings.userName,
                style: const TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  color: darkText,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                today,
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF85859A),
                ),
              ),
            ],
          ),
        ),
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: lightPurple,
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Icon(
            Icons.account_balance_wallet_rounded,
            color: primaryPurple,
            size: 25,
          ),
        ),
      ],
    );
  }

  // BALANCE CARD
  Widget _buildBalanceCard(_DashboardData data) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF7257E8),
            Color(0xFF9678F5),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: primaryPurple.withValues(alpha: 0.25),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total Saldo Kamu',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 15,
                ),
              ),
              const Icon(
                Icons.account_balance_wallet_outlined,
                color: Colors.white70,
              ),
            ],
          ),
          const SizedBox(height: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              'Rp ${CurrencyFormatter.format(data.balance)}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 30,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 26),
          Container(
            height: 1,
            color: Colors.white24,
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _BalanceInfo(
                  title: 'Pemasukan',
                  amount: data.income,
                  icon: Icons.south_west_rounded,
                ),
              ),
              Expanded(
                child: _BalanceInfo(
                  title: 'Pengeluaran',
                  amount: data.expense,
                  icon: Icons.north_east_rounded,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // BUDGET CARD
  Widget _buildBudgetCard({
    required int budget,
    required int used,
    required int remaining,
    required double progress,
  }) {
    final isOverBudget = remaining < 0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: const Color(0xFFECEBF3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: lightPurple,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.pie_chart_outline_rounded,
                  color: primaryPurple,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Anggaran Bulanan',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: darkText,
                  ),
                ),
              ),
              Text(
                '${(progress * 100).toStringAsFixed(0)}%',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isOverBudget ? Colors.red : primaryPurple,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            'Rp ${CurrencyFormatter.format(used)}',
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: darkText,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            'dari Rp ${CurrencyFormatter.format(budget)}',
            style: const TextStyle(
              color: Color(0xFF85859A),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor: const Color(0xFFEDEAF8),
              color: isOverBudget ? Colors.red : primaryPurple,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Icon(
                isOverBudget
                    ? Icons.warning_amber_rounded
                    : Icons.check_circle_outline_rounded,
                color: isOverBudget ? Colors.red : const Color(0xFF19A974),
                size: 18,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  budget <= 0
                      ? 'Atur anggaran bulanan di halaman Profil.'
                      : isOverBudget
                          ? 'Pengeluaran melebihi anggaran!'
                          : 'Sisa anggaran Rp ${CurrencyFormatter.format(remaining)}',
                  style: TextStyle(
                    fontSize: 12,
                    color: isOverBudget ? Colors.red : const Color(0xFF77778A),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

// REKOMENDASI UANG HARIAN
  Widget _buildDailyRecommendation({
    required int remainingBudget,
    required int monthlyBudget,
  }) {
    final now = DateTime.now();
    final nextMonth = DateTime(now.year, now.month + 1, 1);
    final today = DateTime(now.year, now.month, now.day);
    final daysRemaining = nextMonth.difference(today).inDays;

    final dailyLimit = monthlyBudget <= 0 || remainingBudget <= 0
        ? 0
        : (remainingBudget / daysRemaining).floor();

    final isOverBudget = remainingBudget < 0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF29234F),
            Color(0xFF7257E8),
          ],
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: primaryPurple.withValues(alpha: 0.20),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.auto_awesome_rounded,
                color: Color(0xFFFFD66B),
                size: 28,
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Rekomendasi SAKUKU',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Text(
            monthlyBudget <= 0
                ? 'Atur anggaran bulanan melalui Profil.'
                : isOverBudget
                    ? 'Pengeluaranmu sudah melewati anggaran!'
                    : 'Batas pengeluaran yang disarankan:',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 8),
          if (monthlyBudget > 0 && !isOverBudget)
            Text(
              'Rp ${CurrencyFormatter.format(dailyLimit)} / hari',
              style: const TextStyle(
                color: Color(0xFFFFD66B),
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          const SizedBox(height: 8),
          Text(
            monthlyBudget <= 0
                ? 'Mulai atur keuanganmu agar SAKUKU bisa memberikan rekomendasi.'
                : isOverBudget
                    ? 'Kurangi pengeluaran yang tidak penting.'
                    : 'Sisa anggaran dibagi untuk $daysRemaining hari sampai akhir bulan.',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  // EMPTY TRANSACTIONS
  Widget _buildEmptyTransactions() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        vertical: 30,
        horizontal: 20,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.receipt_long_outlined,
            size: 45,
            color: Color(0xFFB5A8F5),
          ),
          SizedBox(height: 12),
          Text(
            'Belum ada transaksi',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: darkText,
            ),
          ),
          SizedBox(height: 5),
          Text(
            'Yuk, catat keuangan pertamamu!',
            style: TextStyle(
              fontSize: 12,
              color: Color(0xFF85859A),
            ),
          ),
        ],
      ),
    );
  }
}

// ======================================================
// BALANCE INFORMATION
// ======================================================

class _BalanceInfo extends StatelessWidget {
  final String title;
  final int amount;
  final IconData icon;

  const _BalanceInfo({
    required this.title,
    required this.amount,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: Colors.white70, size: 16),
            const SizedBox(width: 6),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 12,
              ),
            ),
          ],
        ),
        const SizedBox(height: 7),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            'Rp ${CurrencyFormatter.format(amount)}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}

// MENU PINTASAN
Widget _shortcutItem(
  IconData icon,
  String title,
  Color background,
  Color iconColor,
  VoidCallback onTap,
) {
  return Material(
    color: Colors.transparent,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: 16,
          horizontal: 8,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: const Color(0xFFEAE8F2),
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: background,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: iconColor,
                size: 25,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: darkText,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

// ======================================================
// SUMMARY CARD
// ======================================================

class _SummaryCard extends StatelessWidget {
  final String title;
  final int amount;
  final IconData icon;
  final Color color;
  final Color background;

  const _SummaryCard({
    required this.title,
    required this.amount,
    required this.icon,
    required this.color,
    required this.background,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFECEBF3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: color,
              size: 21,
            ),
          ),
          const SizedBox(height: 13),
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFF85859A),
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              'Rp ${CurrencyFormatter.format(amount)}',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ======================================================
// TRANSACTION TILE
// ======================================================

class _TransactionTile extends StatelessWidget {
  final TransactionModel transaction;

  const _TransactionTile({
    required this.transaction,
  });

  @override
  Widget build(BuildContext context) {
    final isIncome = transaction.type == 'income';

    final color = isIncome ? const Color(0xFF19A974) : const Color(0xFFEF6262);

    final date = DateTime.tryParse(
      transaction.transactionDate,
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: const Color(0xFFECEBF3),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 45,
            height: 45,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              isIncome ? Icons.south_west_rounded : Icons.north_east_rounded,
              color: color,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction.category,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: darkText,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  date == null
                      ? transaction.transactionDate
                      : DateFormat('d MMM yyyy').format(date),
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF85859A),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              '${isIncome ? '+' : '-'}Rp ${CurrencyFormatter.format(transaction.amount)}',
              textAlign: TextAlign.end,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 12,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ======================================================
// ERROR VIEW
// ======================================================

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(25),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 75,
                height: 75,
                decoration: const BoxDecoration(
                  color: Color(0xFFFFEEEE),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.warning_amber_rounded,
                  size: 38,
                  color: Colors.redAccent,
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Oops! Terjadi Kesalahan',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: darkText,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Dashboard belum dapat mengambil data database.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFF85859A),
                ),
              ),
              const SizedBox(height: 15),
              SelectableText(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 11,
                  color: Colors.redAccent,
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Coba Lagi'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryPurple,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      vertical: 14,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ======================================================
// DASHBOARD DATA
// ======================================================

class _DashboardData {
  final int balance;
  final int income;
  final int expense;
  final UserSettings settings;
  final List<TransactionModel> recentTransactions;

  const _DashboardData({
    required this.balance,
    required this.income,
    required this.expense,
    required this.settings,
    required this.recentTransactions,
  });
}

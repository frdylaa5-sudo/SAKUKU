import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/transaction_model.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  final DatabaseHelper _database = DatabaseHelper.instance;

  static const Color purple = Color(0xFF7257E8);
  static const Color lightPurple = Color(0xFFF1EDFF);
  static const Color green = Color(0xFF19A974);
  static const Color red = Color(0xFFEF6262);
  static const Color background = Color(0xFFF8F8FC);
  static const Color darkText = Color(0xFF25243A);

  String _period = 'month';

  late Future<List<TransactionModel>> _future;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    _future = _database.getAllTransactions();
  }

  Future<void> _refresh() async {
    setState(_loadData);
    await _future;
  }

  String _currency(int amount) {
    final formatted = amount.toString().replaceAllMapped(
          RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
          (match) => '${match[1]}.',
        );
    return 'Rp $formatted';
  }

  DateTime? _parseDate(String value) {
    try {
      return DateTime.parse(value);
    } catch (_) {
      return null;
    }
  }

  List<TransactionModel> _filter(
    List<TransactionModel> transactions,
  ) {
    final now = DateTime.now();

    return transactions.where((transaction) {
      final date = _parseDate(transaction.transactionDate);
      if (date == null) return false;

      if (_period == 'week') {
        final today = DateTime(now.year, now.month, now.day);
        final start = today.subtract(const Duration(days: 6));
        return !date.isBefore(start) &&
            date.isBefore(today.add(const Duration(days: 1)));
      }

      if (_period == 'month') {
        return date.year == now.year && date.month == now.month;
      }

      return true;
    }).toList();
  }

  int _total(List<TransactionModel> data, String type) {
    return data
        .where((t) => t.type == type)
        .fold<int>(0, (sum, t) => sum + t.amount);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        elevation: 0,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Statistik',
              style: TextStyle(
                color: darkText,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'Pantau kondisi keuanganmu',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 11,
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
      body: FutureBuilder<List<TransactionModel>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: purple),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.error_outline,
                    color: red,
                    size: 45,
                  ),
                  const SizedBox(height: 12),
                  const Text('Gagal memuat statistik'),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () => setState(_loadData),
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            );
          }

          final allData = snapshot.data ?? [];
          final data = _filter(allData);

          final income = _total(data, 'income');
          final expense = _total(data, 'expense');

          return RefreshIndicator(
            color: purple,
            onRefresh: _refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
              children: [
                _buildPeriodFilter(),
                const SizedBox(height: 20),
                _buildBalance(income - expense),
                const SizedBox(height: 16),
                _buildSummary(income, expense),
                const SizedBox(height: 26),
                _buildChart(data),
                const SizedBox(height: 26),
                _buildCategories(data),
                const SizedBox(height: 20),
                _buildInsight(income, expense),
              ],
            ),
          );
        },
      ),
    );
  }

  // FILTER PERIODE

  Widget _buildPeriodFilter() {
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          _periodButton('7 Hari', 'week'),
          _periodButton('Bulan Ini', 'month'),
          _periodButton('Semua', 'all'),
        ],
      ),
    );
  }

  Widget _periodButton(String label, String value) {
    final selected = _period == value;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() => _period = value);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 11),
          decoration: BoxDecoration(
            color: selected ? purple : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: selected ? Colors.white : Colors.grey.shade600,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  // SALDO BERSIH

  Widget _buildBalance(int balance) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [purple, Color(0xFF987DF5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(21),
        boxShadow: [
          BoxShadow(
            color: purple.withOpacity(0.18),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.account_balance_wallet_outlined,
                color: Colors.white70,
                size: 20,
              ),
              SizedBox(width: 8),
              Text(
                'Saldo Bersih',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            _currency(balance),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _period == 'week'
                ? 'Ringkasan 7 hari terakhir'
                : _period == 'month'
                    ? 'Ringkasan bulan ini'
                    : 'Seluruh transaksi',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  // RINGKASAN

  Widget _buildSummary(int income, int expense) {
    return Row(
      children: [
        Expanded(
          child: _summaryCard(
            'Pemasukan',
            income,
            green,
            Icons.trending_up,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _summaryCard(
            'Pengeluaran',
            expense,
            red,
            Icons.trending_down,
          ),
        ),
      ],
    );
  }

  Widget _summaryCard(
    String title,
    int amount,
    Color color,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 19),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 5),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              _currency(amount),
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // GRAFIK

  Widget _buildChart(List<TransactionModel> data) {
    final points = _createChartPoints(data);

    int maxValue = 0;

    for (final point in points) {
      if (point.income > maxValue) maxValue = point.income;
      if (point.expense > maxValue) maxValue = point.expense;
    }

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Perbandingan Keuangan',
            style: TextStyle(
              color: darkText,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Pemasukan dibandingkan pengeluaran',
            style: TextStyle(
              color: Colors.grey,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              _legend('Pemasukan', green),
              const SizedBox(width: 18),
              _legend('Pengeluaran', red),
            ],
          ),
          const SizedBox(height: 22),
          if (maxValue == 0)
            const SizedBox(
              height: 150,
              child: Center(
                child: Text(
                  'Belum ada data untuk ditampilkan',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            )
          else
            SizedBox(
              height: 190,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: points.map((point) {
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Expanded(
                                  child: _bar(
                                    point.income,
                                    maxValue,
                                    green,
                                  ),
                                ),
                                const SizedBox(width: 3),
                                Expanded(
                                  child: _bar(
                                    point.expense,
                                    maxValue,
                                    red,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            point.label,
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 9,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }

  Widget _bar(int value, int maxValue, Color color) {
    final double height = maxValue == 0
        ? 0
        : (value / maxValue * 125).clamp(0.0, 125.0).toDouble();

    return Align(
      alignment: Alignment.bottomCenter,
      child: Container(
        height: height,
        width: double.infinity,
        decoration: BoxDecoration(
          color: color,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(5),
          ),
        ),
      ),
    );
  }

  Widget _legend(String label, Color color) {
    return Row(
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  List<_ChartPoint> _createChartPoints(
    List<TransactionModel> data,
  ) {
    final now = DateTime.now();
    final points = <_ChartPoint>[];

    if (_period == 'week') {
      for (int i = 6; i >= 0; i--) {
        final date = DateTime(
          now.year,
          now.month,
          now.day,
        ).subtract(Duration(days: i));

        const labels = [
          'Min',
          'Sen',
          'Sel',
          'Rab',
          'Kam',
          'Jum',
          'Sab',
        ];

        points.add(
          _makePoint(
            data,
            date,
            date.add(const Duration(days: 1)),
            labels[date.weekday % 7],
          ),
        );
      }
    } else if (_period == 'month') {
      final days = DateTime(now.year, now.month + 1, 0).day;

      for (int i = 0; i < 5; i++) {
        final startDay = i * 7 + 1;

        if (startDay > days) break;

        final endDay = (startDay + 7).clamp(1, days + 1);

        final start = DateTime(now.year, now.month, startDay);
        final end = DateTime(now.year, now.month, endDay);

        points.add(
          _makePoint(data, start, end, 'M${i + 1}'),
        );
      }
    } else {
      for (int i = 5; i >= 0; i--) {
        final start = DateTime(now.year, now.month - i, 1);
        final end = DateTime(start.year, start.month + 1, 1);

        points.add(
          _makePoint(
            data,
            start,
            end,
            _monthLabel(start.month),
          ),
        );
      }
    }

    return points;
  }

  _ChartPoint _makePoint(
    List<TransactionModel> data,
    DateTime start,
    DateTime end,
    String label,
  ) {
    int income = 0;
    int expense = 0;

    for (final transaction in data) {
      final date = _parseDate(transaction.transactionDate);

      if (date == null) continue;

      if (!date.isBefore(start) && date.isBefore(end)) {
        if (transaction.type == 'income') {
          income += transaction.amount;
        } else if (transaction.type == 'expense') {
          expense += transaction.amount;
        }
      }
    }

    return _ChartPoint(
      label: label,
      income: income,
      expense: expense,
    );
  }

  String _monthLabel(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];

    return months[month - 1];
  }

  // KATEGORI PENGELUARAN

  Widget _buildCategories(List<TransactionModel> data) {
    final categories = <String, int>{};

    for (final transaction in data) {
      if (transaction.type == 'expense') {
        categories[transaction.category] =
            (categories[transaction.category] ?? 0) + transaction.amount;
      }
    }

    final sorted = categories.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final totalExpense = _total(data, 'expense');

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Pengeluaran per Kategori',
            style: TextStyle(
              color: darkText,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Kategori dengan pengeluaran terbesar',
            style: TextStyle(
              color: Colors.grey,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 20),
          if (sorted.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  'Belum ada data pengeluaran',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            )
          else
            ...sorted.map((entry) {
              final percentage =
                  totalExpense == 0 ? 0.0 : entry.value / totalExpense;

              return Padding(
                padding: const EdgeInsets.only(bottom: 17),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            entry.key,
                            style: const TextStyle(
                              color: darkText,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Text(
                          _currency(entry.value),
                          style: const TextStyle(
                            color: darkText,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 9),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: percentage,
                        minHeight: 8,
                        backgroundColor: lightPurple,
                        color: purple,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        '${(percentage * 100).toStringAsFixed(1)}%',
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  // ANALISIS KEUANGAN

  Widget _buildInsight(int income, int expense) {
    final difference = income - expense;

    final isPositive = difference >= 0;

    final message = income == 0 && expense == 0
        ? 'Belum ada transaksi pada periode ini. Mulai catat keuanganmu untuk melihat analisis.'
        : isPositive
            ? 'Bagus! Pemasukanmu lebih besar atau sama dengan pengeluaran. Pertahankan pengelolaan keuanganmu.'
            : 'Perhatian! Pengeluaranmu lebih besar daripada pemasukan. Coba evaluasi pengeluaranmu.';

    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: isPositive ? const Color(0xFFE9F8F1) : const Color(0xFFFFEEEE),
        borderRadius: BorderRadius.circular(17),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isPositive ? Icons.lightbulb_outline : Icons.warning_amber_rounded,
            color: isPositive ? green : red,
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Analisis Keuangan',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: isPositive ? green : red,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  message,
                  style: const TextStyle(
                    color: darkText,
                    fontSize: 11,
                    height: 1.5,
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

class _ChartPoint {
  final String label;
  final int income;
  final int expense;

  const _ChartPoint({
    required this.label,
    required this.income,
    required this.expense,
  });
}

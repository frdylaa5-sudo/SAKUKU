import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../utils/currency_formatter.dart';

const Color savingsPurple = Color(0xFF7257E8);

class SavingsScreen extends StatefulWidget {
  const SavingsScreen({super.key});

  @override
  State<SavingsScreen> createState() => _SavingsScreenState();
}

class _SavingsScreenState extends State<SavingsScreen> {
  late Future<List<SavingsGoal>> _goalsFuture;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  void _refresh() {
    _goalsFuture = DatabaseHelper.instance.getAllSavingsGoals();
  }

  Future<void> _reload() async {
    setState(_refresh);
    await _goalsFuture;
  }

  void _message(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // TAMBAH TARGET
  Future<void> _addGoal() async {
    final titleController = TextEditingController();
    final amountController = TextEditingController();

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: const Text('Buat Target Tabungan'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: InputDecoration(
                  labelText: 'Nama target',
                  hintText: 'Contoh: Beli Laptop',
                  prefixIcon: const Icon(Icons.flag_rounded),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: amountController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Nominal target',
                  hintText: 'Contoh: 5000000',
                  prefixIcon: const Icon(Icons.payments_rounded),
                  prefixText: 'Rp ',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: savingsPurple,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                final title = titleController.text.trim();
                final amount = int.tryParse(amountController.text.trim());

                if (title.isEmpty || amount == null || amount <= 0) {
                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    const SnackBar(
                      content: Text('Isi nama dan nominal dengan benar.'),
                    ),
                  );
                  return;
                }

                Navigator.pop(dialogContext, true);
              },
              child: const Text('Simpan Target'),
            ),
          ],
        );
      },
    );

    if (result == true) {
      try {
        await DatabaseHelper.instance.insertSavingsGoal(
          title: titleController.text.trim(),
          targetAmount: int.parse(amountController.text.trim()),
        );

        if (mounted) {
          await _reload();
          _message('Target tabungan berhasil dibuat!');
        }
      } catch (e) {
        if (mounted) _message('Gagal menyimpan target: $e');
      }
    }

    titleController.dispose();
    amountController.dispose();
  }

  // TAMBAH UANG TABUNGAN
  Future<void> _addMoney(SavingsGoal goal) async {
    final controller = TextEditingController();

    final amount = await showDialog<int>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: const Text('Tambah Tabungan'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Target: ${goal.title}'),
              const SizedBox(height: 12),
              Text(
                'Sisa target: Rp ${CurrencyFormatter.format(goal.targetAmount - goal.savedAmount)}',
                style: const TextStyle(
                  color: savingsPurple,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Nominal tabungan',
                  prefixText: 'Rp ',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                final value = int.tryParse(controller.text.trim());

                if (value == null || value <= 0) {
                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    const SnackBar(
                      content: Text('Masukkan nominal yang valid.'),
                    ),
                  );
                  return;
                }

                Navigator.pop(dialogContext, value);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: savingsPurple,
                foregroundColor: Colors.white,
              ),
              child: const Text('Tambahkan'),
            ),
          ],
        );
      },
    );

    controller.dispose();

    if (amount == null) return;

    try {
      await DatabaseHelper.instance.addSavingsAmount(
        id: goal.id,
        amount: amount,
      );

      if (mounted) {
        await _reload();
        _message('Tabungan berhasil ditambahkan!');
      }
    } catch (e) {
      if (mounted)
        _message(e.toString().replaceFirst('Invalid argument(s): ', ''));
    }
  }

  // HAPUS TARGET
  Future<void> _deleteGoal(SavingsGoal goal) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Target?'),
        content: Text('Target "${goal.title}" akan dihapus.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(
              'Hapus',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await DatabaseHelper.instance.deleteSavingsGoal(goal.id);

      if (mounted) {
        await _reload();
        _message('Target berhasil dihapus.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8FC),
      appBar: AppBar(
        title: const Text(
          'Target Tabungan',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF25243A),
          ),
        ),
        backgroundColor: const Color(0xFFF8F8FC),
        elevation: 0,
        iconTheme: const IconThemeData(color: savingsPurple),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addGoal,
        backgroundColor: savingsPurple,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Buat Target'),
      ),
      body: FutureBuilder<List<SavingsGoal>>(
        future: _goalsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: savingsPurple),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text('Gagal memuat target: ${snapshot.error}'),
            );
          }

          final goals = snapshot.data ?? [];

          if (goals.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 115,
                      height: 115,
                      decoration: const BoxDecoration(
                        color: Color(0xFFEDE6FF),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.savings_rounded,
                        size: 65,
                        color: savingsPurple,
                      ),
                    ),
                    const SizedBox(height: 22),
                    const Text(
                      'Belum Ada Target Tabungan',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 9),
                    const Text(
                      'Mulai buat target tabungan pertamamu dan wujudkan impianmu!',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),
            );
          }

          final totalTarget = goals.fold<int>(
            0,
            (sum, goal) => sum + goal.targetAmount,
          );

          final totalSaved = goals.fold<int>(
            0,
            (sum, goal) => sum + goal.savedAmount,
          );

          return RefreshIndicator(
            onRefresh: _reload,
            color: savingsPurple,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 100),
              children: [
                // RINGKASAN TABUNGAN
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF7257E8),
                        Color(0xFF9B80F5),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.account_balance_wallet_rounded,
                        color: Colors.white,
                        size: 32,
                      ),
                      const SizedBox(height: 15),
                      const Text(
                        'Total Tabungan Terkumpul',
                        style: TextStyle(color: Colors.white70),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        'Rp ${CurrencyFormatter.format(totalSaved)}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 25,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 18),
                      const Divider(color: Colors.white30),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total Target',
                            style: TextStyle(color: Colors.white70),
                          ),
                          Text(
                            'Rp ${CurrencyFormatter.format(totalTarget)}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 25),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Target Saya',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${goals.length} Target',
                      style: const TextStyle(
                        color: savingsPurple,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 15),

                ...goals.map((goal) => _goalCard(goal)),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _goalCard(SavingsGoal goal) {
    final progress = (goal.savedAmount / goal.targetAmount).clamp(0.0, 1.0);

    final completed = goal.savedAmount >= goal.targetAmount;

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFECEBF3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFFEDE6FF),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(
                  Icons.savings_rounded,
                  color: savingsPurple,
                  size: 26,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  goal.title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'delete') _deleteGoal(goal);
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(
                    value: 'delete',
                    child: Text('Hapus Target'),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Progres Tabungan',
                style: TextStyle(color: Colors.grey, fontSize: 12),
              ),
              Text(
                '${(progress * 100).toStringAsFixed(0)}%',
                style: const TextStyle(
                  color: savingsPurple,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 11,
              backgroundColor: const Color(0xFFEDEAF8),
              color: completed ? Colors.green : savingsPurple,
            ),
          ),
          const SizedBox(height: 13),
          Text(
            'Rp ${CurrencyFormatter.format(goal.savedAmount)}',
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            'dari Rp ${CurrencyFormatter.format(goal.targetAmount)}',
            style: const TextStyle(
              fontSize: 12,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 15),
          if (completed)
            const Row(
              children: [
                Icon(Icons.emoji_events_rounded, color: Colors.orange),
                SizedBox(width: 7),
                Text(
                  'Selamat! Target tercapai!',
                  style: TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            )
          else
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _addMoney(goal),
                icon: const Icon(Icons.add_circle_outline),
                label: const Text('Tambah Tabungan'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: savingsPurple,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

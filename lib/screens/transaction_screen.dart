import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/transaction_model.dart';

class TransactionScreen extends StatefulWidget {
  const TransactionScreen({super.key});

  @override
  State<TransactionScreen> createState() => _TransactionScreenState();
}

class _TransactionScreenState extends State<TransactionScreen> {
  final DatabaseHelper _database = DatabaseHelper.instance;
  final TextEditingController _searchController = TextEditingController();

  static const Color primaryPurple = Color(0xFF7257E8);
  static const Color lightPurple = Color(0xFFF1EDFF);
  static const Color backgroundColor = Color(0xFFF8F8FC);
  static const Color darkText = Color(0xFF25243A);
  static const Color incomeColor = Color(0xFF19A974);
  static const Color expenseColor = Color(0xFFEF6262);

  String _selectedFilter = 'all';
  String _searchQuery = '';

  late Future<List<TransactionModel>> _transactionsFuture;

  @override
  void initState() {
    super.initState();
    _loadTransactions();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _loadTransactions() {
    _transactionsFuture = _database.getAllTransactions();
  }

  String _formatCurrency(int amount) {
    final formatted = amount.toString().replaceAllMapped(
          RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
          (match) => '${match[1]}.',
        );
    return 'Rp $formatted';
  }

  String _formatDate(String date) {
    try {
      final parsed = DateTime.parse(date);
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
        'Des'
      ];

      return '${parsed.day} ${months[parsed.month - 1]} ${parsed.year}';
    } catch (_) {
      return date;
    }
  }

  Future<void> _refreshTransactions() async {
    setState(_loadTransactions);
    await _transactionsFuture;
  }

  List<TransactionModel> _filterTransactions(
    List<TransactionModel> transactions,
  ) {
    return transactions.where((transaction) {
      final matchesType =
          _selectedFilter == 'all' || transaction.type == _selectedFilter;

      final query = _searchQuery.toLowerCase();

      final matchesSearch =
          transaction.category.toLowerCase().contains(query) ||
              transaction.description.toLowerCase().contains(query) ||
              transaction.amount.toString().contains(query);

      return matchesType && matchesSearch;
    }).toList();
  }

  IconData _categoryIcon(String category) {
    final value = category.toLowerCase();

    if (value.contains('makan') || value.contains('food')) {
      return Icons.restaurant;
    }
    if (value.contains('transport') || value.contains('bensin')) {
      return Icons.directions_car;
    }
    if (value.contains('belanja')) {
      return Icons.shopping_bag;
    }
    if (value.contains('pendidikan') || value.contains('kuliah')) {
      return Icons.school;
    }
    if (value.contains('kesehatan') || value.contains('obat')) {
      return Icons.medical_services;
    }
    if (value.contains('hiburan')) {
      return Icons.movie;
    }
    if (value.contains('gaji') || value.contains('beasiswa')) {
      return Icons.account_balance_wallet;
    }

    return Icons.receipt_long;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,
        centerTitle: false,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Transaksi',
              style: TextStyle(
                color: darkText,
                fontWeight: FontWeight.bold,
                fontSize: 22,
              ),
            ),
            Text(
              'Kelola pemasukan dan pengeluaranmu',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 11,
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showTransactionForm(),
        backgroundColor: primaryPurple,
        foregroundColor: Colors.white,
        elevation: 4,
        icon: const Icon(Icons.add),
        label: const Text(
          'Tambah Transaksi',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: FutureBuilder<List<TransactionModel>>(
        future: _transactionsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: primaryPurple,
              ),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    color: expenseColor,
                    size: 45,
                  ),
                  const SizedBox(height: 12),
                  const Text('Gagal memuat transaksi'),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () {
                      setState(_loadTransactions);
                    },
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            );
          }

          final transactions = snapshot.data ?? [];

          final income = transactions
              .where((t) => t.type == 'income')
              .fold<int>(0, (sum, t) => sum + t.amount);

          final expense = transactions
              .where((t) => t.type == 'expense')
              .fold<int>(0, (sum, t) => sum + t.amount);

          final filtered = _filterTransactions(transactions);

          return RefreshIndicator(
            color: primaryPurple,
            onRefresh: _refreshTransactions,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
              children: [
                _buildBalanceCard(income, expense),
                const SizedBox(height: 16),
                _buildIncomeExpenseCards(income, expense),
                const SizedBox(height: 28),
                _buildSectionHeader(),
                const SizedBox(height: 14),
                _buildSearchField(),
                const SizedBox(height: 14),
                _buildFilter(),
                const SizedBox(height: 18),
                if (filtered.isEmpty)
                  _buildEmptyState()
                else
                  ...filtered.map(_buildTransactionItem),
              ],
            ),
          );
        },
      ),
    );
  }

  // SALDO BERSIH

  Widget _buildBalanceCard(int income, int expense) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            primaryPurple,
            Color(0xFF9678F5),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: primaryPurple.withOpacity(0.20),
            blurRadius: 16,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.account_balance_wallet_outlined,
                color: Colors.white70,
                size: 20,
              ),
              const SizedBox(width: 8),
              const Text(
                'Saldo Bersih',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            _formatCurrency(income - expense),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 27,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 18),
          Container(
            height: 1,
            color: Colors.white24,
          ),
          const SizedBox(height: 16),
          const Row(
            children: [
              Icon(
                Icons.trending_up,
                color: Colors.greenAccent,
                size: 18,
              ),
              SizedBox(width: 7),
              Text(
                'Ringkasan seluruh transaksi',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // KARTU PEMASUKAN DAN PENGELUARAN

  Widget _buildIncomeExpenseCards(int income, int expense) {
    return Row(
      children: [
        Expanded(
          child: _buildSmallSummary(
            title: 'Pemasukan',
            amount: income,
            icon: Icons.arrow_downward,
            color: incomeColor,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildSmallSummary(
            title: 'Pengeluaran',
            amount: expense,
            icon: Icons.arrow_upward,
            color: expenseColor,
          ),
        ),
      ],
    );
  }

  Widget _buildSmallSummary({
    required String title,
    required int amount,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 17,
                ),
              ),
              const SizedBox(width: 7),
              Flexible(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              _formatCurrency(amount),
              style: TextStyle(
                color: color,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // HEADER RIWAYAT

  Widget _buildSectionHeader() {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Riwayat Transaksi',
          style: TextStyle(
            color: darkText,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        Icon(
          Icons.history,
          color: primaryPurple,
        ),
      ],
    );
  }

  // PENCARIAN

  Widget _buildSearchField() {
    return TextField(
      controller: _searchController,
      onChanged: (value) {
        setState(() {
          _searchQuery = value;
        });
      },
      decoration: InputDecoration(
        hintText: 'Cari transaksi atau kategori...',
        hintStyle: const TextStyle(
          color: Colors.grey,
          fontSize: 13,
        ),
        prefixIcon: const Icon(
          Icons.search,
          color: primaryPurple,
        ),
        suffixIcon: _searchQuery.isNotEmpty
            ? IconButton(
                onPressed: () {
                  _searchController.clear();
                  setState(() {
                    _searchQuery = '';
                  });
                },
                icon: const Icon(Icons.close),
              )
            : null,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 15),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(
            color: Colors.grey.shade200,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(
            color: primaryPurple,
          ),
        ),
      ),
    );
  }

  // FILTER

  Widget _buildFilter() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _filterChip('Semua', 'all'),
          const SizedBox(width: 8),
          _filterChip('Pemasukan', 'income'),
          const SizedBox(width: 8),
          _filterChip('Pengeluaran', 'expense'),
        ],
      ),
    );
  }

  Widget _filterChip(String label, String value) {
    final selected = _selectedFilter == value;

    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      selectedColor: primaryPurple,
      backgroundColor: Colors.white,
      labelStyle: TextStyle(
        color: selected ? Colors.white : darkText,
        fontWeight: FontWeight.w600,
        fontSize: 12,
      ),
      side: BorderSide(
        color: selected ? primaryPurple : Colors.grey.shade200,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      onSelected: (_) {
        setState(() {
          _selectedFilter = value;
        });
      },
    );
  }

  // TRANSAKSI KOSONG

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 45,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: lightPurple,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.receipt_long,
              color: primaryPurple,
              size: 42,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            _searchQuery.isNotEmpty
                ? 'Transaksi tidak ditemukan'
                : 'Belum ada transaksi',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: darkText,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            _searchQuery.isNotEmpty
                ? 'Coba gunakan kata kunci lainnya.'
                : 'Tambahkan transaksi pertamamu sekarang.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  // ITEM TRANSAKSI

  Widget _buildTransactionItem(TransactionModel transaction) {
    final isIncome = transaction.type == 'income';
    final color = isIncome ? incomeColor : expenseColor;

    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: color.withOpacity(0.11),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              _categoryIcon(transaction.category),
              color: color,
              size: 22,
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
                    color: darkText,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  transaction.description.isEmpty
                      ? 'Tanpa deskripsi'
                      : transaction.description,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _formatDate(transaction.transactionDate),
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 5),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${isIncome ? '+' : '-'}${_formatCurrency(transaction.amount)}',
                style: TextStyle(
                  color: color,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              PopupMenuButton<String>(
                padding: EdgeInsets.zero,
                iconSize: 19,
                onSelected: (value) async {
                  if (value == 'edit') {
                    await _showTransactionForm(
                      transaction: transaction,
                    );
                  } else if (value == 'delete') {
                    await _deleteTransaction(transaction);
                  }
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit_outlined, size: 18),
                        SizedBox(width: 9),
                        Text('Edit'),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(
                          Icons.delete_outline,
                          color: expenseColor,
                          size: 18,
                        ),
                        SizedBox(width: 9),
                        Text('Hapus'),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  // FORM TAMBAH DAN EDIT

  Future<void> _showTransactionForm({
    TransactionModel? transaction,
  }) async {
    final amountController = TextEditingController(
      text: transaction?.amount.toString() ?? '',
    );

    final categoryController = TextEditingController(
      text: transaction?.category ?? '',
    );

    final descriptionController = TextEditingController(
      text: transaction?.description ?? '',
    );

    String type = transaction?.type ?? 'expense';

    DateTime date = transaction != null
        ? DateTime.parse(transaction.transactionDate)
        : DateTime.now();

    final formKey = GlobalKey<FormState>();

    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Container(
              padding: EdgeInsets.only(
                left: 22,
                right: 22,
                top: 24,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              decoration: const BoxDecoration(
                color: backgroundColor,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(26),
                ),
              ),
              child: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade300,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                      const SizedBox(height: 22),
                      Text(
                        transaction == null
                            ? 'Tambah Transaksi'
                            : 'Edit Transaksi',
                        style: const TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                          color: darkText,
                        ),
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        'Lengkapi informasi transaksi kamu.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 22),
                      const Text(
                        'Jenis Transaksi',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 9),
                      Row(
                        children: [
                          Expanded(
                            child: _typeButton(
                              label: 'Pemasukan',
                              value: 'income',
                              icon: Icons.arrow_downward,
                              color: incomeColor,
                              selected: type == 'income',
                              onTap: () {
                                setSheetState(() {
                                  type = 'income';
                                });
                              },
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _typeButton(
                              label: 'Pengeluaran',
                              value: 'expense',
                              icon: Icons.arrow_upward,
                              color: expenseColor,
                              selected: type == 'expense',
                              onTap: () {
                                setSheetState(() {
                                  type = 'expense';
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      _formLabel('Nominal (Rp)'),
                      TextFormField(
                        controller: amountController,
                        keyboardType: TextInputType.number,
                        decoration: _inputDecoration(
                          'Contoh: 50000',
                          Icons.payments_outlined,
                        ),
                        validator: (value) {
                          final amount = int.tryParse(
                            (value ?? '').trim(),
                          );

                          if (amount == null || amount <= 0) {
                            return 'Masukkan nominal yang valid';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 15),
                      _formLabel('Kategori'),
                      TextFormField(
                        controller: categoryController,
                        decoration: _inputDecoration(
                          'Contoh: Makanan',
                          Icons.category_outlined,
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Kategori wajib diisi';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 15),
                      _formLabel('Deskripsi'),
                      TextFormField(
                        controller: descriptionController,
                        maxLines: 2,
                        decoration: _inputDecoration(
                          'Tambahkan keterangan...',
                          Icons.notes,
                        ),
                      ),
                      const SizedBox(height: 15),
                      _formLabel('Tanggal Transaksi'),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: primaryPurple,
                          minimumSize: const Size(
                            double.infinity,
                            48,
                          ),
                          side: BorderSide(
                            color: Colors.grey.shade300,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(13),
                          ),
                        ),
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: date,
                            firstDate: DateTime(2000),
                            lastDate: DateTime(2100),
                          );

                          if (picked != null) {
                            setSheetState(() {
                              date = picked;
                            });
                          }
                        },
                        icon: const Icon(Icons.calendar_month),
                        label: Text(
                          _formatDate(
                            '${date.year}-'
                            '${date.month.toString().padLeft(2, '0')}-'
                            '${date.day.toString().padLeft(2, '0')}',
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: primaryPurple,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: () async {
                            if (!formKey.currentState!.validate()) {
                              return;
                            }

                            final model = TransactionModel(
                              id: transaction?.id,
                              type: type,
                              amount: int.parse(
                                amountController.text.trim(),
                              ),
                              category: categoryController.text.trim(),
                              description: descriptionController.text.trim(),
                              transactionDate:
                                  '${date.year.toString().padLeft(4, '0')}-'
                                  '${date.month.toString().padLeft(2, '0')}-'
                                  '${date.day.toString().padLeft(2, '0')}',
                              createdAt: transaction?.createdAt ??
                                  DateTime.now().toIso8601String(),
                            );

                            try {
                              if (transaction == null) {
                                await _database.insertTransaction(model);
                              } else {
                                await _database.updateTransaction(model);
                              }

                              if (!sheetContext.mounted) return;

                              Navigator.pop(sheetContext, true);
                            } catch (e) {
                              if (!sheetContext.mounted) return;

                              ScaffoldMessenger.of(sheetContext).showSnackBar(
                                SnackBar(
                                  content: Text('Gagal menyimpan: $e'),
                                ),
                              );
                            }
                          },
                          child: Text(
                            transaction == null
                                ? 'Simpan Transaksi'
                                : 'Simpan Perubahan',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    amountController.dispose();
    categoryController.dispose();
    descriptionController.dispose();

    if (result == true && mounted) {
      setState(_loadTransactions);
    }
  }

  Widget _typeButton({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(13),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 13),
        decoration: BoxDecoration(
          color: selected ? color.withOpacity(0.10) : Colors.white,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(
            color: selected ? color : Colors.grey.shade200,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 17),
            const SizedBox(width: 7),
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _formLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 13,
          color: darkText,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(
    String hint,
    IconData icon,
  ) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        color: Colors.grey,
        fontSize: 12,
      ),
      prefixIcon: Icon(
        icon,
        color: primaryPurple,
        size: 20,
      ),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 14,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: BorderSide(
          color: Colors.grey.shade200,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(
          color: primaryPurple,
        ),
      ),
    );
  }

  // HAPUS TRANSAKSI

  Future<void> _deleteTransaction(
    TransactionModel transaction,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text(
          'Hapus Transaksi?',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'Apakah kamu yakin ingin menghapus transaksi ini?',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, false);
            },
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: expenseColor,
            ),
            onPressed: () {
              Navigator.pop(dialogContext, true);
            },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed == true && transaction.id != null) {
      try {
        await _database.deleteTransaction(transaction.id!);

        if (!mounted) return;

        setState(_loadTransactions);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Transaksi berhasil dihapus'),
          ),
        );
      } catch (e) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menghapus transaksi: $e'),
          ),
        );
      }
    }
  }
}

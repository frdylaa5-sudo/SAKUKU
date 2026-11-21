class TransactionModel {
  final int? id;
  final String type; // "income" or "expense"
  final int amount; // in Rupiah
  final String category;
  final String description;
  final String transactionDate; // YYYY-MM-DD
  final String? createdAt; // ISO 8601

  TransactionModel({
    this.id,
    required this.type,
    required this.amount,
    required this.category,
    required this.description,
    required this.transactionDate,
    this.createdAt,
  });

  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    return TransactionModel(
      id: map['id'] as int?,
      type: map['type'] as String,
      amount: map['amount'] as int,
      category: map['category'] as String,
      description: map['description'] as String? ?? '',
      transactionDate: map['transaction_date'] as String,
      createdAt: map['created_at'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'type': type,
      'amount': amount,
      'category': category,
      'description': description,
      'transaction_date': transactionDate,
      'created_at': createdAt ?? DateTime.now().toIso8601String(),
    };
    if (id != null) {
      map['id'] = id;
    }
    return map;
  }
}

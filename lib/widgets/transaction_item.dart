import 'package:flutter/material.dart';

class TransactionItem extends StatelessWidget {
  final String type;
  final int amount;
  final String category;
  final String date;

  const TransactionItem({
    super.key,
    required this.type,
    required this.amount,
    required this.category,
    required this.date,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(
        type == 'income' ? Icons.arrow_upward : Icons.arrow_downward,
        color: type == 'income' ? Colors.green : Colors.red,
      ),
      title: Text(category),
      subtitle: Text(date),
      trailing: Text('\$amount'),
    );
  }
}

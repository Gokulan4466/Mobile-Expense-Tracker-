import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/expense.dart';

class ExpenseTile extends StatelessWidget {
  const ExpenseTile({super.key, required this.expense, required this.onDelete});
  final Expense expense;
  final VoidCallback onDelete;

  IconData _icon(String c) {
    switch (c) {
      case 'Food': return Icons.restaurant;
      case 'Travel': return Icons.directions_bus;
      case 'Shopping': return Icons.shopping_bag;
      case 'Bills': return Icons.receipt;
      case 'Study': return Icons.school;
      default: return Icons.category;
    }
  }

  @override
  Widget build(BuildContext context) => Card(margin: const EdgeInsets.only(bottom: 10),
    child: ListTile(
      leading: CircleAvatar(backgroundColor: const Color(0xFFFCE8EC),
        foregroundColor: const Color(0xFFB33C53), child: Icon(_icon(expense.category))),
      title: Text(expense.title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text('${expense.category} • ${DateFormat('dd MMM yyyy').format(expense.date)}'
        '${expense.notes.isEmpty ? '' : '\n${expense.notes}'}'),
      isThreeLine: expense.notes.isNotEmpty,
      trailing: SizedBox(width: 100, child: Column(mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(NumberFormat.currency(locale: 'en_IN', symbol: '₹').format(expense.amount),
            style: const TextStyle(fontWeight: FontWeight.bold)),
          IconButton(visualDensity: VisualDensity.compact, tooltip: 'Delete',
            icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20), onPressed: onDelete),
        ])),
    ));
}

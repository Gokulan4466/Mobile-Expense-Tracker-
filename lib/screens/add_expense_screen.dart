import 'package:flutter/material.dart';
import '../database/expense_database.dart';
import '../models/expense.dart';

class AddExpenseScreen extends StatefulWidget {
  const AddExpenseScreen({super.key});
  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _amount = TextEditingController();
  final _notes = TextEditingController();
  String _category = 'Food';
  DateTime _date = DateTime.now();
  final _categories = const ['Food','Travel','Shopping','Bills','Study','Other'];

  @override
  void dispose() { _title.dispose(); _amount.dispose(); _notes.dispose(); super.dispose(); }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(context: context, initialDate: _date,
      firstDate: DateTime(2020), lastDate: DateTime(2100));
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    await ExpenseDatabase.instance.insertExpense(Expense(
      title: _title.text.trim(), amount: double.parse(_amount.text.trim()),
      category: _category, date: _date, notes: _notes.text.trim()));
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Add expense')),
    body: Form(key: _form, child: ListView(padding: const EdgeInsets.all(20), children: [
      const Text('Record a new expense', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      const Text('Your expense is saved locally on this device.', style: TextStyle(color: Colors.grey)),
      const SizedBox(height: 24),
      TextFormField(controller: _title, textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(labelText: 'Expense name *', hintText: 'e.g. Lunch',
          border: OutlineInputBorder(), prefixIcon: Icon(Icons.receipt_long)),
        validator: (v) => v == null || v.trim().isEmpty ? 'Please enter an expense name' : null),
      const SizedBox(height: 16),
      TextFormField(controller: _amount, keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: const InputDecoration(labelText: 'Amount (₹) *', hintText: 'e.g. 250.50',
          border: OutlineInputBorder(), prefixIcon: Icon(Icons.currency_rupee)),
        validator: (v) { final n = double.tryParse(v?.trim() ?? '');
          return n == null || n <= 0 ? 'Enter a valid amount greater than zero' : null; }),
      const SizedBox(height: 16),
      DropdownButtonFormField<String>(value: _category,
        decoration: const InputDecoration(labelText: 'Category', border: OutlineInputBorder()),
        items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
        onChanged: (v) => setState(() => _category = v ?? 'Food')),
      const SizedBox(height: 16),
      OutlinedButton.icon(onPressed: _pickDate, icon: const Icon(Icons.calendar_today),
        label: Text('Date: ${_date.day}/${_date.month}/${_date.year}')),
      const SizedBox(height: 16),
      TextFormField(controller: _notes, maxLines: 3,
        decoration: const InputDecoration(labelText: 'Notes (optional)', border: OutlineInputBorder())),
      const SizedBox(height: 24),
      FilledButton.icon(onPressed: _save, icon: const Icon(Icons.save), label: const Text('Save expense')),
      OutlinedButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
    ])),
  );
}

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/expense_database.dart';
import '../models/expense.dart';
import 'add_expense_screen.dart';
import '../widgets/expense_tile.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Expense> _expenses = [];
  String _category = 'All';
  DateTime? _month;
  bool _loading = true;
  final _categories = const ['All','Food','Travel','Shopping','Bills','Study','Other'];

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final data = await ExpenseDatabase.instance.getExpenses();
    if (!mounted) return;
    setState(() { _expenses = data; _loading = false; });
  }

  List<Expense> get _shown => _expenses.where((e) {
    final categoryOk = _category == 'All' || e.category == _category;
    final monthOk = _month == null || (e.date.year == _month!.year && e.date.month == _month!.month);
    return categoryOk && monthOk;
  }).toList();

  double get _total => _shown.fold(0.0, (sum, e) => sum + e.amount);

  Future<void> _add() async {
    final result = await Navigator.push<bool>(context,
      MaterialPageRoute(builder: (_) => const AddExpenseScreen()));
    if (result == true) _load();
  }

  Future<void> _delete(Expense e) async {
    if (e.id != null) { await ExpenseDatabase.instance.deleteExpense(e.id!); _load(); }
  }

  Future<void> _pickMonth() async {
    final date = await showDatePicker(context: context, initialDate: _month ?? DateTime.now(),
      firstDate: DateTime(2020), lastDate: DateTime(2100));
    if (date != null) setState(() => _month = DateTime(date.year, date.month));
  }

  @override
  Widget build(BuildContext context) {
    final money = NumberFormat.currency(locale: 'en_IN', symbol: '₹');
    return Scaffold(
      appBar: AppBar(title: const Text('Expense Tracker', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(onPressed: _pickMonth, icon: const Icon(Icons.calendar_month), tooltip: 'Filter month'),
          if (_month != null) IconButton(onPressed: () => setState(() => _month = null),
            icon: const Icon(Icons.filter_alt_off), tooltip: 'Clear month'),
        ]),
      floatingActionButton: FloatingActionButton.extended(onPressed: _add,
        icon: const Icon(Icons.add), label: const Text('Add expense')),
      body: _loading ? const Center(child: CircularProgressIndicator()) :
        RefreshIndicator(onRefresh: _load, child: ListView(padding: const EdgeInsets.all(18), children: [
          Container(padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(gradient: const LinearGradient(
              colors: [Color(0xFFB33C53), Color(0xFFE66B49)]), borderRadius: BorderRadius.circular(22)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Total expenses', style: TextStyle(color: Colors.white70)),
              const SizedBox(height: 8),
              Text(money.format(_total), style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.bold)),
              Text('${_shown.length} expense(s) shown', style: const TextStyle(color: Colors.white70)),
              if (_month != null) Text(DateFormat('MMMM yyyy').format(_month!), style: const TextStyle(color: Colors.white)),
            ])),
          const SizedBox(height: 20),
          const Text('Filter by category', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: _categories.map((c) =>
            Padding(padding: const EdgeInsets.only(right: 8), child: ChoiceChip(label: Text(c),
              selected: _category == c, onSelected: (_) => setState(() => _category = c)))).toList())),
          const SizedBox(height: 20),
          Row(children: [const Expanded(child: Text('Recent expenses', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
            Text('${_shown.length} items', style: const TextStyle(color: Colors.grey))]),
          const SizedBox(height: 10),
          if (_shown.isEmpty) const Card(child: Padding(padding: EdgeInsets.all(24),
            child: Center(child: Text('No expenses found. Tap Add expense to begin.'))))
          else ..._shown.map((e) => ExpenseTile(expense: e, onDelete: () => _delete(e))),
          const SizedBox(height: 90),
        ])),
    );
  }
}

import 'package:flutter_test/flutter_test.dart';
import 'package:module03_expense_tracker/main.dart';

void main() {
  testWidgets('Expense Tracker app starts', (tester) async {
    await tester.pumpWidget(const ExpenseTrackerApp());
    expect(find.text('Expense Tracker'), findsOneWidget);
    expect(find.text('Total expenses'), findsOneWidget);
    expect(find.text('Add expense'), findsOneWidget);
  });
}

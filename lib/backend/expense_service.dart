import 'package:hive/hive.dart';
import 'models/expense_model.dart';

class ExpenseService {
  final Box<ExpenseModel> _box = Hive.box<ExpenseModel>('expenses');

  void addExpense(ExpenseModel expense) {
    _box.add(expense);
  }

  void deleteExpense(ExpenseModel expense) {
    expense.delete(); // ✅ This is how you delete a Hive object from the box
  }

  void updateExpense(ExpenseModel oldExpense, ExpenseModel newExpense) {
    _box.put(oldExpense.key, newExpense);
  }

  double getTotalMonthlyExpense([DateTime? month]) {
    final targetMonth = month ?? DateTime.now();
    return _box.values
        .where((e) => e.date.month == targetMonth.month && e.date.year == targetMonth.year)
        .fold(0.0, (sum, e) => sum + e.amount);
  }

  Map<String, double> getCategoryTotals([DateTime? month]) {
    final targetMonth = month ?? DateTime.now();
    final filtered = _box.values.where(
      (e) => e.date.month == targetMonth.month && e.date.year == targetMonth.year,
    );

    final Map<String, double> totals = {};
    for (var e in filtered) {
      totals[e.category] = (totals[e.category] ?? 0.0) + e.amount;
    }
    return totals;
  }

  List<ExpenseModel> getAllExpenses() {
    final expenses = _box.values.toList();
    expenses.sort((a, b) => b.date.compareTo(a.date));
    return expenses;
  }

  List<ExpenseModel> getExpensesForMonth(DateTime month) {
    final expenses = _box.values.where(
      (e) => e.date.month == month.month && e.date.year == month.year,
    ).toList();
    expenses.sort((a, b) => b.date.compareTo(a.date));
    return expenses;
  }
}

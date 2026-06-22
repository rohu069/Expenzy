import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:lottie/lottie.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../backend/expense_service.dart';
import '../../backend/models/expense_model.dart';
import '../widgets/neo_card.dart';
import 'package:intl/intl.dart';

class ExpensesScreen extends StatefulWidget {
  const ExpensesScreen({super.key});

  @override
  State<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends State<ExpensesScreen> with TickerProviderStateMixin {
  final ExpenseService _service = ExpenseService();
  late AnimationController _animationController;
  late Animation<double> _fade1, _fade2, _fade3;
  late Animation<double> _scale1, _scale2, _scale3;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    _fade1 = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _animationController, curve: const Interval(0.0, 0.6, curve: Curves.easeOut)));
    _scale1 = Tween<double>(begin: 0.8, end: 1.0).animate(CurvedAnimation(parent: _animationController, curve: const Interval(0.0, 0.6, curve: Curves.easeOutBack)));
    _fade2 = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _animationController, curve: const Interval(0.2, 0.8, curve: Curves.easeOut)));
    _scale2 = Tween<double>(begin: 0.8, end: 1.0).animate(CurvedAnimation(parent: _animationController, curve: const Interval(0.2, 0.8, curve: Curves.easeOutBack)));
    _fade3 = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _animationController, curve: const Interval(0.4, 1.0, curve: Curves.easeOut)));
    _scale3 = Tween<double>(begin: 0.8, end: 1.0).animate(CurvedAnimation(parent: _animationController, curve: const Interval(0.4, 1.0, curve: Curves.easeOutBack)));
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  DateTime _selectedMonth = DateTime.now();

  void _changeMonth(int offset) {
    setState(() {
      _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month + offset, 1);
    });
  }


  final Map<String, String> _categoryAnimations = {
    'Grocery': 'assets/json/shopping.json',
    'Bills': 'assets/json/bill.json',
    'Loan': 'assets/json/bank1.json',
  };

  final Map<String, Color> _categoryColors = {
    'Grocery': Colors.black,
    'Bills': Colors.black,
    'Loan': Colors.black,
  };

  void _addExpense(String category) async {
    final amountController = TextEditingController();
    final descriptionController = TextEditingController();

    DateTime selectedDate = DateTime.now();

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (ctx) => StatefulBuilder(
            builder: (BuildContext context, StateSetter setModalState) {
              return SingleChildScrollView(
                child: Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
            ),
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom,
              left: 24,
              right: 24,
              top: 24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Handle bar
                Center(
                  child: Container(
                    width: 50,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: _categoryColors[category]?.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Lottie.asset(
                              _categoryAnimations[category] ?? 'assets/json/shopping.json',
                              width: 40,
                              height: 40,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Add $category Expense',
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  'Track your spending',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Row(
                      children: [
                        Text(
                          DateFormat('dd MMM').format(selectedDate),
                          style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                        ),
                        const SizedBox(width: 12),
                        GestureDetector(
                          onTap: () {
                            showCupertinoModalPopup(
                              context: context,
                              builder: (BuildContext builder) {
                                return Container(
                                  height: 216,
                                  padding: const EdgeInsets.only(top: 6.0),
                                  color: Colors.white,
                                  child: SafeArea(
                                    top: false,
                                    child: CupertinoDatePicker(
                                      initialDateTime: selectedDate,
                                      mode: CupertinoDatePickerMode.date,
                                      maximumDate: DateTime.now(),
                                      onDateTimeChanged: (DateTime newDate) {
                                        setModalState(() {
                                          selectedDate = newDate;
                                        });
                                      },
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                          child: NeoCard(
                            borderRadius: 8,
                            borderWidth: 2,
                            padding: const EdgeInsets.all(8),
                            backgroundColor: Colors.white,
                            child: Icon(Icons.calendar_today_outlined, color: Colors.grey[700], size: 20),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 32),

                // Amount Field
                NeoCard(
                  borderRadius: 8,
                  borderWidth: 2,
                  padding: EdgeInsets.zero,
                  child: TextField(
                    controller: amountController,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(fontSize: 16),
                    decoration: InputDecoration(
                      labelText: 'Amount (₹)',
                      prefixIcon: Icon(
                        Icons.currency_rupee,
                        color: _categoryColors[category] ?? Colors.black,
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Description Field
                NeoCard(
                  borderRadius: 8,
                  borderWidth: 2,
                  padding: EdgeInsets.zero,
                  child: TextField(
                    controller: descriptionController,
                    style: const TextStyle(fontSize: 16),
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'What did you spend on?',
                      prefixIcon: Icon(Icons.description_outlined),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 32),

                // Action Buttons
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Cancel',
                          style: TextStyle(fontSize: 16),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        onPressed: () {
                          final amount = double.tryParse(amountController.text);
                          final description = descriptionController.text.trim();

                          if (amount != null && description.isNotEmpty) {
                            _service.addExpense(
                              ExpenseModel(
                                category: category,
                                amount: amount,
                                description: description,
                                date: selectedDate,
                              ),
                            );
                            setState(() {});
                            HapticFeedback.lightImpact();
                          }
                          Navigator.pop(ctx);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _categoryColors[category] ?? Colors.black,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                        ),
                        child: const Text(
                          'Add Expense',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const SizedBox(height: 24),
              ],
            ),
          ));
        },
      ),
    );
  }
  void _editExpense(ExpenseModel expense) async {
    final amountController = TextEditingController(text: expense.amount.toString());
    final descriptionController = TextEditingController(text: expense.description);
    DateTime selectedDate = expense.date;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (BuildContext context, StateSetter setModalState) {
          return SingleChildScrollView(
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
              ),
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(ctx).viewInsets.bottom,
                left: 24,
                right: 24,
                top: 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 50,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Edit Expense',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Row(
                        children: [
                          Text(
                            DateFormat('dd MMM').format(selectedDate),
                            style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                          ),
                          const SizedBox(width: 12),
                          GestureDetector(
                            onTap: () {
                              showCupertinoModalPopup(
                                context: context,
                                builder: (BuildContext builder) {
                                  return Container(
                                    height: 216,
                                    padding: const EdgeInsets.only(top: 6.0),
                                    color: Colors.white,
                                    child: SafeArea(
                                      top: false,
                                      child: CupertinoDatePicker(
                                        initialDateTime: selectedDate,
                                        mode: CupertinoDatePickerMode.date,
                                        maximumDate: DateTime.now(),
                                        onDateTimeChanged: (DateTime newDate) {
                                          setModalState(() {
                                            selectedDate = newDate;
                                          });
                                        },
                                      ),
                                    ),
                                  );
                                },
                              );
                            },
                            child: NeoCard(
                              borderRadius: 8,
                              borderWidth: 2,
                              padding: const EdgeInsets.all(8),
                              backgroundColor: Colors.white,
                              child: Icon(Icons.calendar_today_outlined, color: Colors.grey[700], size: 20),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  NeoCard(
                    borderRadius: 8,
                    borderWidth: 2,
                    padding: EdgeInsets.zero,
                    child: TextField(
                      controller: amountController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Amount (₹)',
                        prefixIcon: Icon(Icons.currency_rupee),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  NeoCard(
                    borderRadius: 8,
                    borderWidth: 2,
                    padding: EdgeInsets.zero,
                    child: TextField(
                      controller: descriptionController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                        prefixIcon: Icon(Icons.description_outlined),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: () {
                        if (amountController.text.isNotEmpty) {
                          final amount = double.tryParse(amountController.text) ?? 0.0;
                          final description = descriptionController.text.isNotEmpty
                              ? descriptionController.text
                              : expense.category;

                          final newExpense = ExpenseModel(
                            category: expense.category,
                            amount: amount,
                            description: description,
                            date: selectedDate,
                          );

                          _service.updateExpense(expense, newExpense);
                          setState(() {});
                          Navigator.pop(context);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Save Changes',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _deleteExpense(ExpenseModel expense) {
    showDialog(
      context: context,
      builder:
          (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: const Text('Delete Expense'),
            content: Text(
              'Are you sure you want to delete "${expense.description}"?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  _service.deleteExpense(expense);
                  setState(() {});
                  Navigator.pop(ctx);
                  HapticFeedback.lightImpact();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Delete'),
              ),
            ],
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        top: false,
        bottom: false,
        child: ValueListenableBuilder(
          valueListenable: Hive.box<ExpenseModel>('expenses').listenable(),
          builder: (context, box, child) {
            final totals = _service.getCategoryTotals(_selectedMonth);
            final total = _service.getTotalMonthlyExpense(_selectedMonth);
            final allExpenses = _service.getExpensesForMonth(_selectedMonth);

            return CustomScrollView(
          slivers: [
                      // App Bar
                      SliverAppBar(
                        toolbarHeight: 90,
                        floating: true,
                        pinned: true,
                        backgroundColor: Colors.white,
                        elevation: 0,
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.vertical(
                            bottom: Radius.circular(30),
                          ),
                        ),
                        flexibleSpace: ClipRRect(
                          borderRadius: const BorderRadius.vertical(
                            bottom: Radius.circular(30),
                          ),
                          child: Container(
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.black87,
                                  Color(0xDD333333),
                                  Color(0xDD999999),
                                  Colors.white,
                                  Color(0xDD999999),
                                  Color(0xDD333333),
                                  Colors.black87,
                                ],
                                stops: [0.0, 0.25, 0.4, 0.5, 0.6, 0.75, 1.0],
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                              ),
                            ),
                          ),
                        ),
                        title: Lottie.asset(
                          'assets/json/expenses3.json',
                          width: 80,
                          height: 80,
                          fit: BoxFit.contain,
                        ),
                      ),

                      // Category Totals
                      SliverToBoxAdapter(
                        child: FadeTransition(
                          opacity: _fade1,
                          child: ScaleTransition(
                            scale: _scale1,
                            child: Padding(
                              padding: const EdgeInsets.only(left: 20, right: 20, top: 20),
                              child: _buildCategoryTotals(totals),
                            ),
                          ),
                        ),
                      ),

                      // Total Summary Card
                      SliverToBoxAdapter(
                        child: FadeTransition(
                          opacity: _fade2,
                          child: ScaleTransition(
                            scale: _scale2,
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: _buildTotalCard(total),
                            ),
                          ),
                        ),
                      ),

                      // Expenses List
                      SliverToBoxAdapter(
                        child: FadeTransition(
                          opacity: _fade3,
                          child: ScaleTransition(
                            scale: _scale3,
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: _buildExpensesList(allExpenses),
                            ),
                          ),
                        ),
                      ),
                      
                       const SliverToBoxAdapter(
                        child: SizedBox(height: 150),
                      ),
            ]
          );
        },
      ),
    ),
    );
  }

  Widget _buildTotalCard(double total) {
    final now = DateTime.now();
    bool isCurrentMonth = _selectedMonth.year == now.year && _selectedMonth.month == now.month;
    String titleText = isCurrentMonth ? 'This Month' : DateFormat('MMMM yyyy').format(_selectedMonth);

    return NeoCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      borderRadius: 8,
      borderWidth: 2,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: () => _changeMonth(-1),
                child: const Icon(Icons.chevron_left, size: 28),
              ),
              const SizedBox(width: 4),
              Text(
                titleText,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.8),
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 4),
              GestureDetector(
                onTap: isCurrentMonth ? null : () => _changeMonth(1),
                child: Icon(
                  Icons.chevron_right,
                  size: 28,
                  color: isCurrentMonth ? Colors.grey[400] : Colors.black,
                ),
              ),
            ],
          ),
          const SizedBox(width: 16),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(
                '₹${total.toStringAsFixed(2)}',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryTotals(Map<String, double> totals) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Categories',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children:
              ['Grocery', 'Bills', 'Loan'].map((category) {
                final total = totals[category] ?? 0.0;
                return Expanded(
                  child: Container(
                    margin: const EdgeInsets.only(right: 12),
                    child: _buildCategoryCard(category, total),
                  ),
                );
              }).toList(),
        ),
      ],
    );
  }

  Widget _buildCategoryCard(String category, double total) {
    return GestureDetector(
      onTap: () => _addExpense(category),
      child: NeoCard(
        padding: const EdgeInsets.all(16),
        borderRadius: 8,
        borderWidth: 2,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Lottie.asset(
                _categoryAnimations[category] ?? 'assets/json/shopping.json',
                width: 40,
                height: 40,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              category,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '₹${total.toStringAsFixed(0)}',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExpensesList(List<ExpenseModel> allExpenses) {
    if (allExpenses.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(40),
        child: Column(
          children: [
            Icon(
              Icons.receipt_long_outlined,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'No expenses yet',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Start tracking your expenses by adding one',
              style: TextStyle(fontSize: 14, color: Colors.grey[500]),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Recent Expenses',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 16),
        ...allExpenses.map((expense) => _buildExpenseItem(expense)),
      ],
    );
  }

  Widget _buildExpenseItem(ExpenseModel expense) {
    return NeoCard(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      borderRadius: 8,
      borderWidth: 2,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Lottie.asset(
              _categoryAnimations[expense.category] ?? 'assets/json/shopping.json',
              width: 36,
              height: 36,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  expense.description,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${expense.category} • ${expense.date.day}/${expense.date.month}/${expense.date.year}',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '₹${expense.amount.toStringAsFixed(2)}',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  GestureDetector(
                    onTap: () => _editExpense(expense),
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Icon(
                        Icons.edit_outlined,
                        color: Colors.black,
                        size: 16,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () => _deleteExpense(expense),
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Icon(
                        Icons.delete_outline,
                        color: Colors.black,
                        size: 16,
                      ),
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
}

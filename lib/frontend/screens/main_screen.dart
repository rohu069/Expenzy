import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'home_screen.dart';
import 'expenses_screen.dart';
import 'salary_screen.dart';
import 'history_screen.dart';
import '../../backend/expense_service.dart';
import '../../backend/models/expense_model.dart';
import '../widgets/neo_card.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _indicatorController;
  Animation<double>? _indicatorAnimation;
  late final ValueNotifier<double> _scrollOffsetNotifier;
  late final ValueNotifier<int> _currentIndexNotifier;
  int _lastHapticIndex = 0;

  final List<Widget> _screens = const [
    HomeScreen(key: ValueKey(0)),
    ExpensesScreen(key: ValueKey(1)),
    SalaryScreen(key: ValueKey(2)),
    HistoryScreen(key: ValueKey(3)),
  ];

  @override
  void initState() {
    super.initState();
    _scrollOffsetNotifier = ValueNotifier<double>(0.0);
    _currentIndexNotifier = ValueNotifier<int>(0);

    _indicatorController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );

    _indicatorController.addListener(() {
      if (_indicatorAnimation != null) {
        _scrollOffsetNotifier.value = _indicatorAnimation!.value;
      }
    });
  }

  @override
  void dispose() {
    _indicatorController.dispose();
    _scrollOffsetNotifier.dispose();
    _currentIndexNotifier.dispose();
    super.dispose();
  }

  void _onTabChanged(int index) {
    if (_currentIndexNotifier.value == index && _scrollOffsetNotifier.value == index.toDouble()) return;

    _currentIndexNotifier.value = index;

    _indicatorAnimation = Tween<double>(
      begin: _scrollOffsetNotifier.value,
      end: index.toDouble(),
    ).animate(CurvedAnimation(
      parent: _indicatorController,
      curve: Curves.easeOutBack,
    ));

    _indicatorController
      ..reset()
      ..forward();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: ValueListenableBuilder<int>(
        valueListenable: _currentIndexNotifier,
        builder: (context, index, child) {
          return AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            switchInCurve: Curves.easeOut,
            switchOutCurve: Curves.easeOut,
            transitionBuilder: (Widget child, Animation<double> animation) {
              return FadeTransition(
                opacity: animation,
                child: child,
              );
            },
            child: _screens[index],
          );
        },
      ),
      floatingActionButton: ValueListenableBuilder<int>(
        valueListenable: _currentIndexNotifier,
        builder: (context, index, child) {
          if (index != 0) return const SizedBox.shrink();
          return Padding(
            padding: const EdgeInsets.only(bottom: 5.0),
            child: Container(
              height: 50,
              width: 50,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(25),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Colors.white.withValues(alpha: Theme.of(context).brightness == Brightness.dark ? 0.15 : 0.3),
                          Colors.white.withValues(alpha: Theme.of(context).brightness == Brightness.dark ? 0.05 : 0.1),
                        ],
                      ),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: Theme.of(context).brightness == Brightness.dark ? 0.2 : 0.4),
                        width: 1.5,
                      ),
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () {
                          _showAddExpenseBottomSheet(context);
                        },
                        child: Icon(
                          Icons.add,
                          color: Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black87,
                          size: 26,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      bottomNavigationBar: _buildBottomNavBar(context),
    );
  }

  Widget _buildBottomNavBar(BuildContext context) {
    final double totalWidth = MediaQuery.of(context).size.width;
    final double navBarWidth = totalWidth - 32; // 16 margin on each side
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(40),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: GestureDetector(
            onHorizontalDragUpdate: (details) {
              final localX = (details.localPosition.dx).clamp(0.0, navBarWidth);
              final itemWidth = navBarWidth / 4;
              final targetPage = ((localX - (itemWidth / 2)) / itemWidth).clamp(0.0, 3.0);

              _scrollOffsetNotifier.value = targetPage;

              final roundedIndex = targetPage.round();
              if (roundedIndex != _lastHapticIndex) {
                HapticFeedback.lightImpact();
                _lastHapticIndex = roundedIndex;
              }
            },
            onHorizontalDragEnd: (details) {
              final nearestPage = _scrollOffsetNotifier.value.round();
              _onTabChanged(nearestPage);
              HapticFeedback.heavyImpact();
            },
            child: Container(
              height: 70,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.white.withValues(alpha: isDark ? 0.15 : 0.25),
                    Colors.white.withValues(alpha: isDark ? 0.05 : 0.08),
                  ],
                ),
                borderRadius: BorderRadius.circular(40),
                border: Border.all(
                  width: 1.5,
                  color: Colors.white.withValues(alpha: isDark ? 0.2 : 0.4),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 30,
                    offset: const Offset(0, 15),
                    spreadRadius: -5,
                  ),
                  BoxShadow(
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.05),
                    blurRadius: 20,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  _buildAnimatedIndicator(navBarWidth),
                  Row(
                    children: [
                      _buildNavItem(Icons.home_outlined, Icons.home, 'Home', 0),
                      _buildNavItem(Icons.receipt_long_outlined, Icons.receipt_long, 'Expenses', 1),
                      _buildNavItem(Icons.payments_outlined, Icons.payments, 'Salary', 2),
                      _buildNavItem(Icons.history_outlined, Icons.history, 'History', 3),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAnimatedIndicator(double navBarWidth) {
    final itemWidth = navBarWidth / 4;
    final primaryColor = Theme.of(context).colorScheme.primary;

    return ValueListenableBuilder<double>(
      valueListenable: _scrollOffsetNotifier,
      builder: (context, offset, child) {
        final leftPosition = offset * itemWidth;
        final double distanceToNext = (offset - offset.round()).abs();
        final double stretch = 1.0 + (distanceToNext * 0.4);

        return Positioned(
          left: leftPosition + (itemWidth * 0.05),
          top: 7,
          child: Transform.scale(
            scaleX: stretch,
            child: Container(
              width: itemWidth * 0.9,
              height: 56,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    primaryColor.withValues(alpha: 0.35),
                    primaryColor.withValues(alpha: 0.12),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(
                  width: 1.2,
                  color: primaryColor.withValues(alpha: 0.25),
                ),
                boxShadow: [
                  BoxShadow(
                    color: primaryColor.withValues(alpha: 0.2),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildNavItem(IconData outlineIcon, IconData solidIcon, String label, int index) {
    final primaryColor = Theme.of(context).colorScheme.primary;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _onTabChanged(index),
        child: SizedBox(
          height: double.infinity,
          child: ValueListenableBuilder<double>(
            valueListenable: _scrollOffsetNotifier,
            builder: (context, offset, child) {
              final distance = (offset - index).abs();
              final opacity = (1.0 - distance).clamp(0.0, 1.0);
              final scale = 0.85 + (opacity * 0.15);
              final active = opacity > 0.5;

              return Transform.scale(
                scale: scale,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      active ? solidIcon : outlineIcon,
                      color: active ? primaryColor : (isDark ? Colors.grey.shade400 : Colors.grey.shade600),
                      size: 24,
                    ),
                    const SizedBox(height: 4),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        label,
                        style: TextStyle(
                          color: active ? primaryColor : (isDark ? Colors.grey.shade400 : Colors.grey.shade600),
                          fontSize: 10.5,
                          fontWeight: active ? FontWeight.bold : FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  void _showAddExpenseBottomSheet(BuildContext context) {
    final amountController = TextEditingController();
    final descriptionController = TextEditingController();
    String selectedCategory = 'Grocery/Food';
    final categories = ['Grocery/Food', 'Bills', 'Loan'];
    final ExpenseService service = ExpenseService();
    DateTime selectedDate = DateTime.now();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (BuildContext context, StateSetter setModalState) {
          final isDark = Theme.of(context).brightness == Brightness.dark;
          final bgColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
          final textColor = isDark ? Colors.white : Colors.black87;

          return Container(
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
            ),
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom,
              left: 24,
              right: 24,
              top: 24,
            ),
            child: SingleChildScrollView(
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
                      color: isDark ? Colors.grey[600] : Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Add New Expense',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        Text(
                          DateFormat('dd MMM').format(selectedDate),
                          style: TextStyle(fontSize: 14, color: isDark ? Colors.grey[400] : Colors.grey[600]),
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
                                  color: bgColor,
                                  child: SafeArea(
                                    top: false,
                                    child: CupertinoTheme(
                                      data: CupertinoThemeData(
                                        brightness: isDark ? Brightness.dark : Brightness.light,
                                      ),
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
                                  ),
                                );
                              },
                            );
                          },
                          child: NeoCard(
                            borderRadius: 8,
                            borderWidth: 2,
                            padding: const EdgeInsets.all(8),
                            backgroundColor: bgColor,
                            child: Icon(Icons.calendar_today_outlined, color: textColor, size: 20),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Amount Field
                NeoCard(
                  borderRadius: 8,
                  borderWidth: 2,
                  backgroundColor: bgColor,
                  padding: EdgeInsets.zero,
                  child: TextField(
                    controller: amountController,
                    keyboardType: TextInputType.number,
                    style: TextStyle(fontSize: 16, color: textColor),
                    decoration: InputDecoration(
                      labelText: 'Amount (₹)',
                      labelStyle: TextStyle(color: isDark ? Colors.grey[400] : Colors.grey[600]),
                      prefixIcon: Icon(Icons.currency_rupee, color: textColor),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Description Field
                NeoCard(
                  borderRadius: 8,
                  borderWidth: 2,
                  backgroundColor: bgColor,
                  padding: EdgeInsets.zero,
                  child: TextField(
                    controller: descriptionController,
                    style: TextStyle(fontSize: 16, color: textColor),
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: 'What did you spend on?',
                      labelStyle: TextStyle(color: isDark ? Colors.grey[400] : Colors.grey[600]),
                      prefixIcon: Icon(Icons.description_outlined, color: textColor),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Category Dropdown
                NeoCard(
                  borderRadius: 8,
                  borderWidth: 2,
                  backgroundColor: bgColor,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: selectedCategory,
                      isExpanded: true,
                      dropdownColor: bgColor,
                      icon: Icon(Icons.arrow_drop_down, color: textColor),
                      items: categories.map((String category) {
                        return DropdownMenuItem<String>(
                          value: category,
                          child: Text(category, style: TextStyle(fontSize: 16, color: textColor)),
                        );
                      }).toList(),
                      onChanged: (String? newValue) {
                        if (newValue != null) {
                          setModalState(() {
                            selectedCategory = newValue;
                          });
                        }
                      },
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
                        child: Text(
                          'Cancel',
                          style: TextStyle(fontSize: 16, color: textColor),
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
                            service.addExpense(
                              ExpenseModel(
                                category: selectedCategory,
                                amount: amount,
                                description: description,
                                date: selectedDate,
                              ),
                            );
                            setState(() {}); 
                            HapticFeedback.lightImpact();
                            Navigator.pop(ctx);
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isDark ? Colors.white : Colors.black87,
                          foregroundColor: isDark ? Colors.black87 : Colors.white,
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
              ],
            ),
          ),
          );
        },
      ),
    );
  }
}

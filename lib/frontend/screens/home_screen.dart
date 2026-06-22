import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../backend/expense_service.dart';
import '../../backend/models/expense_model.dart';
import '../widgets/neo_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  final ExpenseService _expenseService = ExpenseService();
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

    _fade1 = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: const Interval(0.0, 0.6, curve: Curves.easeOut)),
    );
    _scale1 = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: const Interval(0.0, 0.6, curve: Curves.easeOutBack)),
    );

    _fade2 = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: const Interval(0.2, 0.8, curve: Curves.easeOut)),
    );
    _scale2 = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: const Interval(0.2, 0.8, curve: Curves.easeOutBack)),
    );

    _fade3 = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: const Interval(0.4, 1.0, curve: Curves.easeOut)),
    );
    _scale3 = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: const Interval(0.4, 1.0, curve: Curves.easeOutBack)),
    );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async {
        await Future.delayed(const Duration(milliseconds: 800));
        setState(() {});
      },
      child: Scaffold(
        extendBodyBehindAppBar: true,
      appBar: AppBar(
        toolbarHeight: 90,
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
          'assets/json/splash.json',
          width: 60,
          height: 60,
          fit: BoxFit.contain,
        ),
      ),
      body: SafeArea(
        bottom: false,
        top: false,
          child: ValueListenableBuilder(
            valueListenable: Hive.box<ExpenseModel>('expenses').listenable(),
            builder: (context, box, child) {
              double total = _expenseService.getTotalMonthlyExpense();
              return AnimatedBuilder(
                animation: _animationController,
                builder: (context, child) {
                  return SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.only(
                  top: 140.0,
                  left: 20.0,
                  right: 20.0,
                  bottom: 20.0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Total Expense Card
                    FadeTransition(
                      opacity: _fade1,
                      child: ScaleTransition(
                        scale: _scale1,
                        child: _buildTotalExpenseCard(total),
                      ),
                    ),
                    const SizedBox(height: 40),

                    // Quick Stats
                    FadeTransition(
                      opacity: _fade2,
                      child: ScaleTransition(
                        scale: _scale2,
                        child: _buildQuickStats(),
                      ),
                    ),
                    const SizedBox(height: 30),

                    // Weekly Chart
                    FadeTransition(
                      opacity: _fade3,
                      child: ScaleTransition(
                        scale: _scale3,
                        child: WeeklyChartCard(expenseService: _expenseService),
                      ),
                    ),
                    const SizedBox(height: 130), // Increased space for bottom nav and FAB
                  ],
                ),
              );
            },
          );
        },
      ),
      )),

  );
}



  Widget _buildTotalExpenseCard(double total) {
    return NeoCard(
      padding: const EdgeInsets.all(20),
      borderRadius: 8,
      borderWidth: 2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Monthly Expenses',
                style: TextStyle(
                  fontSize: 14,
                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.8),
                  fontWeight: FontWeight.w500,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'Till Today',
                  style: TextStyle(
                    fontSize: 10,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '₹${total.toStringAsFixed(2)}',
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStats() {
    // Calculate this week's expenses
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    
    // Find Sunday of the current week (consistent with WeeklyChartCard)
    final startOfWeek = today.subtract(Duration(days: today.weekday % 7));
    final endOfWeek = startOfWeek.add(const Duration(days: 6, hours: 23, minutes: 59, seconds: 59));

    final allExpenses = _expenseService.getAllExpenses();

    // Filter expenses for this week
    final thisWeekExpenses =
        allExpenses.where((expense) {
          return expense.date.isAfter(startOfWeek.subtract(const Duration(seconds: 1))) &&
                 expense.date.isBefore(endOfWeek.add(const Duration(seconds: 1)));
        }).toList();

    final thisWeekTotal = thisWeekExpenses.fold<double>(
      0.0,
      (sum, expense) => sum + expense.amount,
    );

    // Calculate average daily expense for current month
    final startOfMonth = DateTime(now.year, now.month, 1);
    final daysSinceStartOfMonth = now.difference(startOfMonth).inDays + 1;
    final monthlyTotal = _expenseService.getTotalMonthlyExpense();
    final averageDaily =
        daysSinceStartOfMonth > 0 ? monthlyTotal / daysSinceStartOfMonth : 0.0;

    // Determine trend for this week
    final previousWeekStart = startOfWeek.subtract(const Duration(days: 7));
    final previousWeekEnd = endOfWeek.subtract(const Duration(days: 7));

    final previousWeekExpenses =
        allExpenses.where((expense) {
          return expense.date.isAfter(previousWeekStart.subtract(const Duration(seconds: 1))) &&
                 expense.date.isBefore(previousWeekEnd.add(const Duration(seconds: 1)));
        }).toList();

    final previousWeekTotal = previousWeekExpenses.fold<double>(
      0.0,
      (sum, expense) => sum + expense.amount,
    );

    final isIncreasing = thisWeekTotal > previousWeekTotal;
    final weekTrendIcon =
        isIncreasing ? Icons.trending_up : Icons.trending_down;
    final weekTrendColor = isIncreasing ? Colors.black : Colors.black;

    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            'This Week',
            '₹${thisWeekTotal.toStringAsFixed(0)}',
            weekTrendIcon,
            weekTrendColor,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildStatCard(
            'Daily Average',
            '₹${averageDaily.toStringAsFixed(0)}',
            Icons.analytics_outlined,
            Colors.black,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return NeoCard(
      padding: const EdgeInsets.all(16),
      borderRadius: 8,
      borderWidth: 2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

class WeeklyChartCard extends StatefulWidget {
  final ExpenseService expenseService;
  const WeeklyChartCard({super.key, required this.expenseService});

  @override
  State<WeeklyChartCard> createState() => _WeeklyChartCardState();
}

class _WeeklyChartCardState extends State<WeeklyChartCard> {
  int _touchedIndex = -1;
  int _weeksAgo = 0;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    
    // Find Sunday of the selected week
    final currentWeekSunday = today.subtract(Duration(days: today.weekday % 7));
    final startOfWeek = currentWeekSunday.subtract(Duration(days: 7 * _weeksAgo));
    final endOfWeek = startOfWeek.add(const Duration(days: 6));
    
    final allExpenses = widget.expenseService.getAllExpenses();
    
    List<double> dailyTotals = List.filled(7, 0.0);
    
    for (var i = 0; i < 7; i++) {
      final day = startOfWeek.add(Duration(days: i));
      final expensesForDay = allExpenses.where((e) => 
        e.date.year == day.year && 
        e.date.month == day.month && 
        e.date.day == day.day
      );
      dailyTotals[i] = expensesForDay.fold(0.0, (sum, item) => sum + item.amount);
    }

    final maxVal = dailyTotals.reduce((a, b) => a > b ? a : b);
    final maxY = maxVal == 0 ? 100.0 : (maxVal * 1.2);

    final isCurrentWeek = _weeksAgo == 0;
    final dateStr = '${startOfWeek.day}/${startOfWeek.month} - ${endOfWeek.day}/${endOfWeek.month}';

    return NeoCard(
      padding: const EdgeInsets.all(24),
      borderRadius: 8,
      borderWidth: 2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Weekly Overview',
                    style: TextStyle(
                      fontSize: 16,
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.8),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    dateStr,
                    style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left),
                    onPressed: () {
                      setState(() {
                        _weeksAgo++;
                        _touchedIndex = -1;
                      });
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right),
                    onPressed: isCurrentWeek ? null : () {
                      setState(() {
                        _weeksAgo--;
                        _touchedIndex = -1;
                      });
                    },
                    color: isCurrentWeek ? Colors.grey : Theme.of(context).colorScheme.onSurface,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 32),
          AspectRatio(
            aspectRatio: 1.5,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: maxY,
                barTouchData: BarTouchData(
                  enabled: true,
                  touchCallback: (FlTouchEvent event, barTouchResponse) {
                    setState(() {
                      if (!event.isInterestedForInteractions ||
                          barTouchResponse == null ||
                          barTouchResponse.spot == null) {
                        _touchedIndex = -1;
                        return;
                      }
                      _touchedIndex = barTouchResponse.spot!.touchedBarGroupIndex;
                    });
                  },
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (_) => Colors.black87,
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      return BarTooltipItem(
                        '₹${rod.toY.toStringAsFixed(0)}',
                        const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      );
                    },
                  ),
                ),
                titlesData: FlTitlesData(
                  show: true,
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        const days = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
                        final isToday = isCurrentWeek && (value.toInt() == now.weekday % 7);
                        final isTouched = value.toInt() == _touchedIndex;
                        return Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Text(
                            days[value.toInt()],
                            style: TextStyle(
                              color: isTouched || (isToday && _touchedIndex == -1)
                                  ? Theme.of(context).colorScheme.primary 
                                  : Theme.of(context).colorScheme.onSurfaceVariant,
                              fontWeight: isTouched || (isToday && _touchedIndex == -1) ? FontWeight.bold : FontWeight.w500,
                              fontSize: 12,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  leftTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: maxY / 4,
                  getDrawingHorizontalLine: (value) => FlLine(
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.05),
                    strokeWidth: 1,
                  ),
                ),
                borderData: FlBorderData(show: false),
                barGroups: List.generate(7, (index) {
                  final isToday = isCurrentWeek && (index == now.weekday % 7);
                  final isTouched = index == _touchedIndex;
                  return BarChartGroupData(
                    x: index,
                    barRods: [
                      BarChartRodData(
                        toY: dailyTotals[index],
                        color: isTouched || (isToday && _touchedIndex == -1)
                            ? Theme.of(context).colorScheme.primary 
                            : Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
                        width: 16,
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                        backDrawRodData: BackgroundBarChartRodData(
                          show: true,
                          toY: maxY,
                          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.05),
                        ),
                      ),
                    ],
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

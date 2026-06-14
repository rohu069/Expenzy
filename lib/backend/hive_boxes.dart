import 'package:hive_flutter/hive_flutter.dart';
import 'models/expense_model.dart';

class HiveBoxes {
  static const String expenseBox = 'expenses';
  static const String settingsBox = 'settings';

  static Future<void> initHive() async {
    await Hive.initFlutter();
    Hive.registerAdapter(ExpenseModelAdapter());
    await Hive.openBox<ExpenseModel>(expenseBox);
    await Hive.openBox(settingsBox);
  }
}

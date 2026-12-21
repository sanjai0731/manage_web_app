import 'package:hive/hive.dart';

class AppData {
  static Map<String, double> profitByDate = {};

  static List<Map<String, dynamic>> expenses = [];

  static List<Map<String, dynamic>> employees = [];

  static List<Map<String, dynamic>> ownCredits = [];

  static List<Map<String, dynamic>> peopleCredits = [];

  static List<Map<String, dynamic>> orders = [];

  // ================= EMPLOYEES =================

  static void loadEmployees() {
    final box = Hive.box('employees');

    employees = box.values
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  static void saveEmployees() {
    final box = Hive.box('employees');

    box.clear();

    for (var employee in employees) {
      box.add(employee);
    }
  }

  // ================= EXPENSES =================

  static void loadExpenses() {
    final box = Hive.box('expenses');

    expenses = box.values
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  static void saveExpenses() {
    final box = Hive.box('expenses');

    box.clear();

    for (var expense in expenses) {
      box.add(expense);
    }
  }

  // ================= PROFIT =================

  static void loadProfit() {
    final box = Hive.box('credits');

    profitByDate = Map<String, double>.from(
      box.get(
        'profitByDate',
        defaultValue: {},
      ),
    );
  }

  static void saveProfit() {
    final box = Hive.box('credits');

    box.put(
      'profitByDate',
      profitByDate,
    );
  }

  // ================= CREDITS =================

  static void loadCredits() {
    final box = Hive.box('credits');

    ownCredits = (box.get(
      'ownCredits',
      defaultValue: [],
    ) as List)
        .map(
          (e) => Map<String, dynamic>.from(
            e as Map,
          ),
        )
        .toList();

    peopleCredits = (box.get(
      'peopleCredits',
      defaultValue: [],
    ) as List)
        .map(
          (e) => Map<String, dynamic>.from(
            e as Map,
          ),
        )
        .toList();
  }

  static void saveCredits() {
    final box = Hive.box('credits');

    box.put(
      'ownCredits',
      ownCredits,
    );

    box.put(
      'peopleCredits',
      peopleCredits,
    );
  }
  // ================= ORDERS =================

  static void loadOrders() {
    final box = Hive.box('orders');

    orders = (box.values)
        .map(
          (e) => Map<String, dynamic>.from(
            e as Map,
          ),
        )
        .toList();
  }

  static void saveOrders() {
    final box = Hive.box('orders');

    box.clear();

    for (var order in orders) {
      box.add(order);
    }
  }
}

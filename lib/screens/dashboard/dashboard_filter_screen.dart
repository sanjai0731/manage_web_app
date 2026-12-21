import 'package:flutter/material.dart';
import '../../data/app_data.dart';

class DashboardFilterScreen extends StatefulWidget {
  const DashboardFilterScreen({super.key});

  @override
  State<DashboardFilterScreen> createState() =>
      _DashboardFilterScreenState();
}

class _DashboardFilterScreenState
    extends State<DashboardFilterScreen> {

  String selectedFilter = "Today";

  DateTime? fromDate;
  DateTime? toDate;

  double sales = 0;
  double expense = 0;
  double profit = 0;

  @override
  void initState() {
    super.initState();

    DateTime now = DateTime.now();

    calculateData(
      DateTime(now.year, now.month, now.day),
      DateTime(now.year, now.month, now.day),
    );
  }

  double getExpenseBetween(
    DateTime start,
    DateTime end,
  ) {
    double total = 0;

    for (var e in AppData.expenses) {

      DateTime date = e["date"];

      DateTime cleanDate = DateTime(
        date.year,
        date.month,
        date.day,
      );

      DateTime cleanStart = DateTime(
        start.year,
        start.month,
        start.day,
      );

      DateTime cleanEnd = DateTime(
        end.year,
        end.month,
        end.day,
      );

      if (!cleanDate.isBefore(cleanStart) &&
          !cleanDate.isAfter(cleanEnd)) {

        total +=
            (e["amount"] as num).toDouble();
      }
    }

    return total;
  }

  double getSalesBetween(
    DateTime start,
    DateTime end,
  ) {
    double total = 0;

    AppData.profitByDate.forEach((date, value) {

      DateTime d = DateTime.parse(date);

      DateTime cleanDate = DateTime(
        d.year,
        d.month,
        d.day,
      );

      DateTime cleanStart = DateTime(
        start.year,
        start.month,
        start.day,
      );

      DateTime cleanEnd = DateTime(
        end.year,
        end.month,
        end.day,
      );

      if (!cleanDate.isBefore(cleanStart) &&
          !cleanDate.isAfter(cleanEnd)) {

        total += value;
      }
    });

    return total;
  }

  void calculateData(
    DateTime start,
    DateTime end,
  ) {

    sales = getSalesBetween(
      start,
      end,
    );

    expense = getExpenseBetween(
      start,
      end,
    );

    profit = sales - expense;

    setState(() {});
  }

  void applyFilter() {

    DateTime now = DateTime.now();

    if (selectedFilter == "Today") {

      calculateData(
        DateTime(
          now.year,
          now.month,
          now.day,
        ),
        DateTime(
          now.year,
          now.month,
          now.day,
        ),
      );

    } else if (selectedFilter == "Week") {

      DateTime start = now.subtract(
        Duration(days: now.weekday - 1),
      );

      calculateData(start, now);

    } else if (selectedFilter == "Month") {

      DateTime start = DateTime(
        now.year,
        now.month,
        1,
      );

      calculateData(start, now);

    } else if (selectedFilter == "Custom") {

      if (fromDate != null &&
          toDate != null) {

        calculateData(
          fromDate!,
          toDate!,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
 
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Filter",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xFF2E5B88),
        centerTitle: true,
        elevation: 0,
      ),
      backgroundColor: const Color(0xFFF5F7FA),

      body: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          children: [

            DropdownButton<String>(
              value: selectedFilter,
              isExpanded: true,

              items: const [

                DropdownMenuItem(
                  value: "Today",
                  child: Text("Today"),
                ),

                DropdownMenuItem(
                  value: "Week",
                  child: Text("This Week"),
                ),

                DropdownMenuItem(
                  value: "Month",
                  child: Text("This Month"),
                ),

                DropdownMenuItem(
                  value: "Custom",
                  child: Text("Custom Range"),
                ),
              ],

              onChanged: (value) async {

                setState(() {
                  selectedFilter = value!;
                });

                if (value == "Custom") {

                  final range =
                      await showDateRangePicker(
                    context: context,
                    firstDate: DateTime(2024),
                    lastDate: DateTime(2035),
                  );

                  if (range != null) {

                    fromDate = range.start;
                    toDate = range.end;

                    applyFilter();
                  }

                } else {

                  applyFilter();
                }
              },
            ),

            const SizedBox(height: 20),

            Card(
              child: ListTile(
                title: const Text("Sales"),
                trailing: Text(
                  "₹${sales.toStringAsFixed(0)}",
                ),
              ),
            ),

            Card(
              child: ListTile(
                title: const Text("Expense"),
                trailing: Text(
                  "₹${expense.toStringAsFixed(0)}",
                ),
              ),
            ),

            Card(
              child: ListTile(
                title: const Text("Profit"),
                trailing: Text(
                  "₹${profit.toStringAsFixed(0)}",
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
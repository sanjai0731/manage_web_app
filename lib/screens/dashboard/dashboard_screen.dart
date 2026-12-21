
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../data/app_data.dart';
import '../../utils/locator.dart';
import '../../utils/responsive.dart';
import 'dashboard_filter_screen.dart';
class DashboardScreen extends StatefulWidget {
  final Function(int) onTabChange;

  const DashboardScreen({super.key, required this.onTabChange});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {

  String selectedRange = "Weekly";

  BoxDecoration card() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.05),
          blurRadius: 8,
        )
      ],
    );
  }

  String formatAmount(double v) {
    if (v >= 1000) return "${(v / 1000).toStringAsFixed(0)}K";
    return v.toInt().toString();
  }

  String getMonth(int m) {
    const months = ["Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"];
    return months[m - 1];
  }

  String getDateKey(DateTime d) {
    return "${d.year}-${d.month.toString().padLeft(2,'0')}-${d.day.toString().padLeft(2,'0')}";
  }

  double getSalesForLabel(String label) {
    final parts = label.split(" ");
    int day = int.parse(parts[0]);
    DateTime now = DateTime.now();
    DateTime date = DateTime(now.year, now.month, day);
    return AppData.profitByDate[getDateKey(date)] ?? 0;
  }

  double getSalesForMonth(String month) {
    double total = 0;
    AppData.profitByDate.forEach((date, value) {
      DateTime d = DateTime.parse(date);
      if (getMonth(d.month) == month) {
        total += value;
      }
    });
    return total;
  }

  Map<String, double> getWeeklyExpense() {
    DateTime now = DateTime.now();
    Map<String, double> result = {};

    for (int i = 6; i >= 0; i--) {
      DateTime d = now.subtract(Duration(days: i));
      result["${d.day} ${getMonth(d.month)}"] = 0;
    }

    for (var e in AppData.expenses) {
      DateTime d = e["date"];
      String key = "${d.day} ${getMonth(d.month)}";
      if (result.containsKey(key)) {
        result[key] = result[key]! + (e["amount"] as num).toDouble();
      }
    }
    return result;
  }

  Map<String, double> getMonthlyExpense() {
    Map<String, double> result = {};
    for (int i = 1; i <= 12; i++) {
      result[getMonth(i)] = 0;
    }

    for (var e in AppData.expenses) {
      DateTime d = e["date"];
      String key = getMonth(d.month);
      result[key] = result[key]! + (e["amount"] as num).toDouble();
    }
    return result;
  }

  double getMaxY(Map<String,double> data, List<String> labels) {
    double maxVal = 0;

    for (var label in labels) {
      double sales = selectedRange == "Weekly"
          ? getSalesForLabel(label)
          : getSalesForMonth(label);

      double expense = data[label]!;
      double profit = sales - expense;

      maxVal = [maxVal, sales, expense, profit]
          .reduce((a,b)=> a>b?a:b);
    }

    return maxVal * 1.3;
  }

  List<BarChartGroupData> buildBars(List<String> labels, Map<String,double> data) {
    return List.generate(labels.length, (i) {

      final expense = data[labels[i]]!;

      double sales = selectedRange == "Weekly"
          ? getSalesForLabel(labels[i])
          : getSalesForMonth(labels[i]);

      final profit = sales - expense;

      return BarChartGroupData(
        x: i,
        barsSpace: 3,
        barRods: [
          BarChartRodData(toY: sales, width: 8, color: Colors.blue),
          BarChartRodData(toY: profit < 0 ? 0 : profit, width: 8, color: Colors.green),
          BarChartRodData(toY: expense, width: 8, color: Colors.red),
        ],
      );
    });
  }

  double todayExpense() {
    DateTime now = DateTime.now();

    return AppData.expenses.where((e) {
      DateTime d = e["date"];
      return d.year == now.year &&
          d.month == now.month &&
          d.day == now.day;
    }).fold<double>(0,(s,e)=>s+(e["amount"] as num).toDouble());
  }

  double getTodaySales() {
    return AppData.profitByDate[getDateKey(DateTime.now())] ?? 0;
  }

  double getTotalSales() {
    return AppData.profitByDate.values.fold(0, (a, b) => a + b);
  }

  @override
  Widget build(BuildContext context) {

    final data = selectedRange == "Weekly"
        ? getWeeklyExpense()
        : getMonthlyExpense();

    final labels = data.keys.toList();

    double totalSales = getTotalSales();
    double totalExpense = AppData.expenses.fold<double>(
      0,(s,e)=> s + (e["amount"] as num).toDouble(),
    );

    Map<String,List<Map>> grouped = {};
    for(var e in AppData.expenses){
      String date = e["date"].toString().split(" ")[0];
      grouped.putIfAbsent(date,()=>[]);
      grouped[date]!.add(e);
    }

    var keys = grouped.keys.toList()
      ..sort((a,b)=>b.compareTo(a));

    keys = keys.take(3).toList();

    final wide = MediaQuery.sizeOf(context).width >= Breakpoints.desktop;

    final chartCard = locator(
      'dashboard_chart_card',
      container: true,
      child: Container(
                padding: const EdgeInsets.all(12),
                decoration: card(),
                child: Column(
                  children: [
    
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        locator('dashboard_chart_title', header: true,
                            child: const Text("Sales, Profit & Expense")),
                        locator(
                          'dashboard_range_dropdown',
                          label: 'Chart range',
                          child: DropdownButton<String>(
                          value: selectedRange,
                          items: ["Weekly","Monthly"]
                              .map((e)=>DropdownMenuItem(value:e,child:Text(e)))
                              .toList(),
                          onChanged:(v)=>setState(()=>selectedRange=v!),
                        ))
                      ],
                    ),
    
                    const SizedBox(height: 10),
    
                    locator(
                      'dashboard_chart',
                      label: 'Bar chart of sales, profit and expense',
                      image: true,
                      child: SizedBox(
                      height: wide ? 320 : 210,
                      child: BarChart(
                        BarChartData(
                          maxY: getMaxY(data, labels),
                          barGroups: buildBars(labels, data),
                          borderData: FlBorderData(show: false),
    
                          titlesData: FlTitlesData(
                            topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            leftTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 40,
                                getTitlesWidget: (v, _) => Text(formatAmount(v)),
                              ),
                            ),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (v, _) {
                                  if (v.toInt() >= labels.length) return const SizedBox();
                                  return Text(labels[v.toInt()]);
                                },
                              ),
                            ),
                          ),
    
                          // ✅ ✅ IMPROVED TOOLTIP
                          barTouchData: BarTouchData(
                            enabled: true,
                            touchTooltipData: BarTouchTooltipData(
                              tooltipMargin: 10,
                      
                              getTooltipColor: (_) => const Color(0xFF4B5563),
    
                              
                              tooltipPadding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
    
                              getTooltipItem: (group, _, rod, rodIndex) {
    
                                final date = labels[group.x];
                                final expense = data[date]!;
    
                                double sales = selectedRange == "Weekly"
                                    ? getSalesForLabel(date)
                                    : getSalesForMonth(date);
    
                                final profit = sales - expense;
    
                                return BarTooltipItem(
                                  "$date\n"
                                  "Sales: ₹${formatAmount(sales)}\n"
                                  "Profit: ₹${formatAmount(profit)}\n"
                                  "Expense: ₹${formatAmount(expense)}",
                                  const TextStyle(color: Colors.white, fontSize: 12, height: 1.5),
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                    ),
                    ),
                  ],
                ),
              ),
    );

    final recentActivity = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        locator('dashboard_recent_title', header: true,
            child: const Text("Recent Activity",
                  style: TextStyle(fontWeight: FontWeight.bold))),
    
              const SizedBox(height: 8),
    
              ...keys.map((date){
    
                final items = grouped[date]!;
    
                final total = items.fold<double>(
                    0,(s,e)=> s + (e["amount"] as num).toDouble());
    
                return locator(
                  'dashboard_recent_item_$date',
                  container: true,
                  child: Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: card(),
                  child: ExpansionTile(
                    title: Text(date),
                    children: [
                      ...items.map((e)=>ListTile(
                        dense:true,
                        title: Text(e["category"]),
                        trailing: Text("- ₹${e["amount"]}",
                            style: const TextStyle(color: Colors.red)),
                      )),
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text("Total"),
                            Text("₹$total"),
                          ],
                        ),
                      )
                    ],
                  ),
                ));
              }),
      ],
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),

      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [

          // ✅ TOP CARD
          locator(
            'dashboard_today_card',
            container: true,
            child: Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color.fromARGB(255, 60, 94, 168), Color(0xFF2E5B88)],
              ),
              borderRadius: BorderRadius.all(Radius.circular(20)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                locator('dashboard_today_profit_title',
                    child: const Text("Today's Profit", style: TextStyle(color: Colors.white70))),
                locator('dashboard_today_profit_value',
                  child: Text(
                  "₹ ${(getTodaySales() - todayExpense()).toStringAsFixed(0)}",
                  style: const TextStyle(color: Colors.white,fontSize: 22,fontWeight: FontWeight.bold),
                )),
                locator('dashboard_today_expense_value',
                  child: Text("Today's Expense ₹ ${todayExpense()}",
                    style: const TextStyle(color: Colors.white70))),
                locator('dashboard_today_sales_value',
                  child: Text("Today's Sales ₹ ${getTodaySales()}",
                    style: const TextStyle(color: Colors.white70))),
              ],
            ),
          ),
          ),

          const SizedBox(height: 10),

          // ✅ METRICS
          Row(
            children: [
              Expanded(child: metric("dashboard_total_sales", "Total Sales", totalSales, Colors.blue)),
              const SizedBox(width: 8),
              Expanded(child: metric("dashboard_total_expense", "Total Expense", totalExpense, Colors.red)),
              const SizedBox(width: 8),
              Expanded(child: metric("dashboard_total_profit", "Total Profit", totalSales - totalExpense, Colors.green)),
            ],
          ),

          const SizedBox(height: 10),

          // ✅ ACTIONS
          Row(
            children: [
              Expanded(child: action("dashboard_action_leave", Icons.leave_bags_at_home, "leave")),
              const SizedBox(width: 8),
              Expanded(
                child: GestureDetector(

                  onTap: () {

                    Navigator.push(
                      context,

                      MaterialPageRoute(
                        builder: (_) =>
                            const DashboardFilterScreen(),
                      ),
                    );
                  },

                  child: action(
                    "dashboard_action_filter",
                    Icons.filter_alt,
                    "Filter",
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(child: action("dashboard_action_orders", Icons.shopping_cart, "Orders")),
            ],
          ),

          const SizedBox(height: 10),

          // Chart and recent activity: side by side on wide screens
          if (wide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 3, child: chartCard),
                const SizedBox(width: 16),
                Expanded(flex: 2, child: recentActivity),
              ],
            )
          else ...[
            chartCard,
            const SizedBox(height: 12),
            recentActivity,
          ],
        ],
      ),
    );
  }

  Widget metric(String id, String title, double value, Color color) {
    return locator(
      '${id}_card',
      container: true,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: card(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            locator('${id}_title', child: Text(title)),
            const SizedBox(height: 4),
            locator(
              '${id}_value',
              child: Text("₹${value.toStringAsFixed(0)}",
                  style: TextStyle(color: color, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  Widget action(String id, IconData icon, String text) {
    return locator(
      id,
      label: text,
      button: true,
      container: true,
      child: ExcludeSemantics(
        child: Container(
          height: 65,
          decoration: card(),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Colors.blue),
              const SizedBox(height: 4),
              Text(text),
            ],
          ),
        ),
      ),
    );
  }
}
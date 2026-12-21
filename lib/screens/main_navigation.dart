import 'package:flutter/material.dart';
import 'package:manage_web_app/screens/credit/credit_screen.dart';
import 'dashboard/dashboard_screen.dart';
import 'expense/expense_screen.dart';
import 'employee/employee_screen.dart';
import 'orders/orders_screen.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final screens = [
      DashboardScreen(
        onTabChange: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
      ),

      ExpenseScreen(),

      // ✅ Employee Module
      const EmployeeScreen(),

      // ✅ Temporary Screens
      const CreditScreen(),

      const OrdersScreen(),
     
    ];

    return Scaffold(
      body: screens[selectedIndex],

      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,

        onDestinationSelected: (index) {
          setState(() {
            selectedIndex = index;
          });
        },

        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard),
            label: "Dashboard",
          ),

          NavigationDestination(
            icon: Icon(Icons.money),
            label: "Expense",
          ),

          NavigationDestination(
            icon: Icon(Icons.people),
            label: "Employee",
          ),

          NavigationDestination(
            icon: Icon(Icons.credit_card),
            label: "Credit",
          ),

          NavigationDestination(
            icon: Icon(Icons.shopping_cart),
            label: "Orders",
          ),
        ],
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../utils/locator.dart';
import '../utils/responsive.dart';
import 'credit/credit_screen.dart';
import 'dashboard/dashboard_screen.dart';
import 'employee/employee_screen.dart';
import 'expense/expense_screen.dart';
import 'orders/orders_screen.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int selectedIndex = 0;

  static const _items = [
    (Icons.dashboard, 'Dashboard'),
    (Icons.money, 'Expense'),
    (Icons.people, 'Employee'),
    (Icons.credit_card, 'Credit'),
    (Icons.shopping_cart, 'Orders'),
  ];

  /// Test locator for a menu entry, e.g. `nav_dashboard`, `nav_orders`.
  static String _navId(String name) => 'nav_${name.toLowerCase()}';

  @override
  void initState() {
    super.initState();
    // Centre and limit the app width on very large monitors once logged in.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      appFrameEnabled.value = true;
    });
  }

  void _select(int index) => setState(() => selectedIndex = index);

  @override
  Widget build(BuildContext context) {
    final screens = [
      DashboardScreen(onTabChange: _select),
      ExpenseScreen(),
      const EmployeeScreen(),
      const CreditScreen(),
      const OrdersScreen(),
    ];

    final width = MediaQuery.sizeOf(context).width;
    final useSideMenu = width >= Breakpoints.tablet;

    if (!useSideMenu) {
      // Phone layout: bottom navigation bar.
      return Scaffold(
        body: screens[selectedIndex],
        bottomNavigationBar: NavigationBar(
          selectedIndex: selectedIndex,
          onDestinationSelected: _select,
          destinations: [
            for (final item in _items)
              NavigationDestination(
                icon: locator(_navId(item.$2), child: Icon(item.$1)),
                label: item.$2,
              ),
          ],
        ),
      );
    }

    // Tablet / desktop layout: side menu.
    final extended = width >= Breakpoints.wideDesktop;

    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            extended: extended,
            minExtendedWidth: 220,
            selectedIndex: selectedIndex,
            onDestinationSelected: _select,
            labelType: extended
                ? NavigationRailLabelType.none
                : NavigationRailLabelType.all,
            backgroundColor: const Color(0xFF0F2A44),
            indicatorColor: const Color(0xFFFFD700),
            selectedIconTheme: const IconThemeData(color: Color(0xFF0F2A44)),
            unselectedIconTheme: const IconThemeData(color: Colors.white70),
            selectedLabelTextStyle: const TextStyle(
              color: Color(0xFFFFD700),
              fontWeight: FontWeight.w600,
            ),
            unselectedLabelTextStyle: const TextStyle(color: Colors.white70),
            leading: Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Column(
                children: [
                  locator(
                    'nav_logo',
                    label: 'Ajai Tiffen Center logo',
                    image: true,
                    child: const CircleAvatar(
                      radius: 28,
                      backgroundImage: AssetImage('lib/images/Image.jpg'),
                    ),
                  ),
                  if (extended) ...[
                    const SizedBox(height: 10),
                    Text(
                      'AJAI TIFFEN\nCENTER',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.cinzel(
                        color: const Color(0xFFFFD700),
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            destinations: [
              for (final item in _items)
                NavigationRailDestination(
                  icon: locator(_navId(item.$2), child: Icon(item.$1)),
                  label: Text(item.$2),
                ),
            ],
          ),
          Expanded(child: screens[selectedIndex]),
        ],
      ),
    );
  }
}

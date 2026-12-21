import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'data/app_data.dart';
import 'screens/auth/login_screen.dart';
import 'utils/responsive.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Keep Flutter's accessibility tree on from the start. It is what makes the
  // named locators (see utils/locator.dart) appear as real elements in the
  // browser, so tests and DevTools can find them without an extra click.
  SemanticsBinding.instance.ensureSemantics();

  await Hive.initFlutter();

  await Hive.openBox('employees');
  await Hive.openBox('expenses');
  await Hive.openBox('credits');
  await Hive.openBox('orders');

  AppData.loadEmployees();
  AppData.loadExpenses();
  AppData.loadProfit();
  AppData.loadCredits();
  AppData.loadOrders();

  runApp(const MyApp());
}

/// Lets users scroll lists by dragging with the mouse or a trackpad, as well
/// as by touch and the mouse wheel.
class _WebScrollBehavior extends MaterialScrollBehavior {
  const _WebScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
      };
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Ajai Tiffen Center',
      scrollBehavior: const _WebScrollBehavior(),
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF5F7FA),
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      builder: (context, child) => AppFrame(child: child!),
      home: const LoginScreen(),
    );
  }
}

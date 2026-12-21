import 'package:flutter/material.dart';
import 'screens/auth/login_screen.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'data/app_data.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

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

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Hotel Management',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF5F7FA),
      ),
      home: const LoginScreen(),
    );
  }
}
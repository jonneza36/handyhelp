import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:handyhelp/admin/admin_dashboard.dart';
import 'auth/login_screen.dart';
import 'auth/register_screen.dart';
import 'customer/home_screen.dart';
import 'customer/my_bookings_screen.dart';
import 'config/supabase_config.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: SupabaseConfig.supabaseUrl,
    anonKey: SupabaseConfig.supabaseAnonKey,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'HandyHelp',
      home: LoginScreen(),
      routes: {
        '/register': (context) => RegisterScreen(),
        '/customer-home': (context) => const HomeScreen(),
        '/bookings': (context) => const MyBookingsScreen(),
        '/admin-dashboard': (context) => const AdminDashboard(),
      },
    );
  }
}
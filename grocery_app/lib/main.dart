import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'auth_page.dart';
import 'admin_dashboard.dart';
import 'user_dashboard.dart';
import 'logoutpage.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
   url: 'https://polxffcpgkxvbbmnanhe.supabase.co',
    anonKey:'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InBvbHhmZmNwZ2t4dmJibW5hbmhlIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTE5NzQ0OTQsImV4cCI6MjA2NzU1MDQ5NH0.xebi8xquwlIQLLydi6AiCmEQ3Sw28DLSSg8NK8nIbxY',
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Event Planner',
      theme: ThemeData(
        primarySwatch: Colors.green,
      ),
      initialRoute: '/',
     routes: {
  '/': (context) => const AuthPage(),
  '/admin': (context) => const AdminDashboard(),
  '/user': (context) => const UserDashboard(),
  '/logout': (context) => const LogoutPage(), 
},
      
    );
  }
}

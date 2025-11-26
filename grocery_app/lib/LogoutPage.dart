import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class LogoutPage extends StatefulWidget {
  const LogoutPage({super.key});

  @override
  State<LogoutPage> createState() => _LogoutPageState();
}

class _LogoutPageState extends State<LogoutPage> {
  final SupabaseClient client = Supabase.instance.client;

  @override
  void initState() {
    super.initState();
    // Make sure logout runs after the widget is fully loaded
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _logoutUser();
    });
  }

  Future<void> _logoutUser() async {
    try {
      await client.auth.signOut();

      // ✅ Redirect to the login page (which is registered as '/')
      Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Logout failed: $e')),
        );
      }
      Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Show a spinner while logging out
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}

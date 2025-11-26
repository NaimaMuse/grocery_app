import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class UserProfileViewPage extends StatefulWidget {
  const UserProfileViewPage({super.key});

  @override
  State<UserProfileViewPage> createState() => _UserProfileViewPageState();
}

class _UserProfileViewPageState extends State<UserProfileViewPage> {
  final SupabaseClient client = Supabase.instance.client;

  bool _isLoading = true;
  String _errorMessage = '';
  Map<String, dynamic>? _profileData;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    final user = client.auth.currentUser;
    if (user == null) {
      setState(() {
        _errorMessage = 'No logged in user found.';
        _isLoading = false;
      });
      return;
    }

    try {
      final data = await client
          .from('profiles')
          .select()
          .eq('id', user.id)
          .single();

      if (data == null) {
        setState(() {
          _errorMessage = 'Profile not found.';
          _isLoading = false;
        });
        return;
      }

      setState(() {
        _profileData = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to load profile: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        backgroundColor: Colors.green,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _errorMessage.isNotEmpty
                ? Center(
                    child: Text(
                      _errorMessage,
                      style: const TextStyle(color: Colors.red),
                    ),
                  )
                : ListView(
                    children: [
                      ListTile(
                        title: const Text('Full Name'),
                        subtitle: Text(_profileData?['full_name'] ?? ''),
                      ),
                      const Divider(),
                      ListTile(
                        title: const Text('Phone'),
                        subtitle: Text(_profileData?['phone'] ?? ''),
                      ),
                      const Divider(),
                      ListTile(
                        title: const Text('Address'),
                        subtitle: Text(_profileData?['address'] ?? ''),
                      ),
                      const Divider(),
                      ListTile(
                        title: const Text('Role'),
                        subtitle: Text(_profileData?['role'] ?? ''),
                      ),
                    ],
                  ),
      ),
    );
  }
}

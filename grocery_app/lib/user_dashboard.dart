import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'products_page.dart';
import 'cart_page.dart';
import 'profile_page.dart';  // Make sure this points to UserProfilePage
import 'userprofileviewpage.dart';  // Make sure this points to UserProfilePage

class UserDashboard extends StatelessWidget {
  const UserDashboard({super.key});

  // ✅ Logout function: signs out and navigates to login page
  void _handleLogout(BuildContext context) async {
    final client = Supabase.instance.client;

    try {
      await client.auth.signOut();

      // ✅ Clear navigation stack and redirect to login
      Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Logout failed: $e')),
        );
      }
    }
  }

  Widget _buildCard(
    BuildContext context,
    IconData icon,
    String label,
    MaterialColor color,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: color),
            const SizedBox(height: 10),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: color[700],
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('User Dashboard'),
        backgroundColor: Colors.green,
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: Colors.green),
              child: const Center(
                child: Text(
                  'User Menu',
                  style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.shopping_bag, color: Colors.green),
              title: const Text('Browse Products'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context,
                    MaterialPageRoute(builder: (context) => const ProductsPage()));
              },
            ),
            ListTile(
              leading: const Icon(Icons.shopping_cart, color: Colors.orange),
              title: const Text('My Cart'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context,
                    MaterialPageRoute(builder: (context) => const CartPage()));
              },
            ),
            ListTile(
              leading: const Icon(Icons.person, color: Colors.blue),
              title: const Text('Profile'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context,
                    MaterialPageRoute(builder: (context) => const UserProfileViewPage()));
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('Logout'),
              onTap: () => _handleLogout(context),
            ),
          ],
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 20,
          mainAxisSpacing: 20,
          children: [
            _buildCard(
              context,
              Icons.shopping_bag,
              "Browse Products",
              Colors.green,
              () {
                Navigator.push(context,
                    MaterialPageRoute(builder: (context) => const ProductsPage()));
              },
            ),
            _buildCard(
              context,
              Icons.shopping_cart,
              "My Cart",
              Colors.orange,
              () {
                Navigator.push(context,
                    MaterialPageRoute(builder: (context) => const CartPage()));
              },
            ),
            _buildCard(
              context,
              Icons.person,
              "Profile",
              Colors.blue,
              () {
                Navigator.push(context,
                    MaterialPageRoute(builder: (context) => const UserProfilePage()));
              },
            ),
            _buildCard(
              context,
              Icons.logout,
              "Logout",
              Colors.red,
              () => _handleLogout(context),
            ),
          ],
        ),
      ),
    );
  }
}

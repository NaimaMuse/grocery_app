import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'add_products_page.dart';
import 'add_customer_page.dart';
import 'orders_page.dart';
import 'create_order_page.dart';  // Import the create order page

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  final client = Supabase.instance.client;
  int _selectedIndex = 0;

  // Updated titles list without removed pages
  final List<String> _titles = [
    'Dashboard',
    'Add Product',
    'Customers',
    'Orders',
    'Create Order',
  ];

  Future<void> _handleLogout() async {
    try {
      await client.auth.signOut();
      if (context.mounted) {
        Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Logout failed: $e')),
        );
      }
    }
  }

  Widget _buildPage() {
    switch (_selectedIndex) {
      case 1:
        return const AddProductsPage();
      case 2:
        return const AddCustomerPage();
      case 3:
        return const OrdersPage();
      case 4:
        return const CreateOrderPage();
      default:
        return _dashboardPage();
    }
  }

  Widget _dashboardPage() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: GridView.count(
        crossAxisCount: 2,
        crossAxisSpacing: 20,
        mainAxisSpacing: 20,
        children: [
          _buildStatCard('Total Fruits', '3', Icons.shopping_bag),
          _buildStatCard('Total Vegetables', '3', Icons.grass),
          _buildStatCard('Total Orders', '350', Icons.shopping_cart),
          _buildStatCard('Pending Orders', '15', Icons.pending_actions),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String count, IconData icon) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.green[50],
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 5, offset: Offset(2, 2))],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 48, color: Colors.green[700]),
          const SizedBox(height: 10),
          Text(
            count,
            style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Colors.green[800]),
          ),
          const SizedBox(height: 6),
          Text(title, style: TextStyle(fontSize: 18, color: Colors.green[700])),
        ],
      ),
    );
  }

  void _onSelectItem(int index) {
    if (index == 5) {
      _handleLogout();
      return;
    }

    setState(() {
      _selectedIndex = index;
    });
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_selectedIndex]),
        backgroundColor: Colors.green,
      ),
      drawer: Drawer(
        child: Column(
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: Colors.green),
              child: Center(
                child: Text(
                  'Admin Panel',
                  style: TextStyle(fontSize: 24, color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.dashboard),
              title: const Text('Dashboard'),
              selected: _selectedIndex == 0,
              onTap: () => _onSelectItem(0),
            ),
            ListTile(
              leading: const Icon(Icons.add_box),
              title: const Text('Add Product'),
              selected: _selectedIndex == 1,
              onTap: () => _onSelectItem(1),
            ),
            ListTile(
              leading: const Icon(Icons.people),
              title: const Text('Customers'),
              selected: _selectedIndex == 2,
              onTap: () => _onSelectItem(2),
            ),
            ListTile(
              leading: const Icon(Icons.shopping_cart),
              title: const Text('Orders'),
              selected: _selectedIndex == 3,
              onTap: () => _onSelectItem(3),
            ),
            ListTile(
              leading: const Icon(Icons.add_shopping_cart),
              title: const Text('Create Order'),
              selected: _selectedIndex == 4,
              onTap: () => _onSelectItem(4),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('Logout'),
              onTap: () => _onSelectItem(5),
            ),
          ],
        ),
      ),
      body: _buildPage(),
    );
  }
}

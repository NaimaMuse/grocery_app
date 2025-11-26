import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'admin_dashboard.dart'; // <-- Make sure this path is correct

class OrdersPage extends StatefulWidget {
  const OrdersPage({Key? key}) : super(key: key);

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  final supabase = Supabase.instance.client;
  bool isLoading = true;
  List<Map<String, dynamic>> orders = [];

  @override
  void initState() {
    super.initState();
    fetchOrders();
  }

  Future<void> fetchOrders() async {
    setState(() => isLoading = true);
    try {
      final data = await supabase
          .from('orders')
          .select()
          .order('created_at', ascending: false);

      setState(() {
        orders = List<Map<String, dynamic>>.from(data);
      });
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Failed to load orders: $e')));
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<List<Map<String, dynamic>>> fetchOrderItems(String orderId) async {
    final data = await supabase
        .from('order_items')
        .select('quantity, price, product:products(name)')
        .eq('order_id', orderId);

    return List<Map<String, dynamic>>.from(data);
  }

  void showOrderDetailsDialog(Map<String, dynamic> order) async {
    final items = await fetchOrderItems(order['id']);

    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: Text('Order Details - ID: ${order['id']}'),
          content: SizedBox(
            width: double.maxFinite,
            child: items.isEmpty
                ? const Text('No items found')
                : ListView.separated(
                    shrinkWrap: true,
                    itemCount: items.length,
                    separatorBuilder: (_, __) => const Divider(),
                    itemBuilder: (_, index) {
                      final item = items[index];
                      final productName =
                          item['product']?['name'] ?? 'Unnamed Product';
                      final quantity = item['quantity'] ?? 0;
                      final price = item['price'] ?? 0;
                      return ListTile(
                        title: Text(productName),
                        subtitle: Text('Quantity: $quantity'),
                        trailing: Text('\$${price.toString()}'),
                      );
                    },
                  ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'))
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Orders'),
        backgroundColor: Colors.green,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const AdminDashboard()),
            );
          },
          tooltip: 'Go Back',
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : orders.isEmpty
              ? const Center(child: Text('No orders found'))
              : ListView.builder(
                  itemCount: orders.length,
                  itemBuilder: (context, index) {
                    final order = orders[index];
                    return Card(
                      margin:
                          const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      child: ListTile(
                        title: Text('Order ID: ${order['id']}'),
                        subtitle: Text('Status: ${order['status']}'),
                        trailing: Text('\$${order['total']}'),
                        onTap: () => showOrderDetailsDialog(order),
                      ),
                    );
                  },
                ),
    );
  }
}

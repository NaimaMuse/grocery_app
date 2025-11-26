import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'orders_page.dart';  // Make sure OrdersPage is imported

class CreateOrderPage extends StatefulWidget {
  const CreateOrderPage({super.key});

  @override
  State<CreateOrderPage> createState() => _CreateOrderPageState();
}

class _CreateOrderPageState extends State<CreateOrderPage> {
  final supabase = Supabase.instance.client;

  bool isLoading = true;
  List<Map<String, dynamic>> users = [];
  List<Map<String, dynamic>> products = [];

  String? selectedUserId;
  List<OrderItem> orderItems = [OrderItem()];
  String status = 'pending';

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    setState(() => isLoading = true);
    try {
      final usersData = await supabase
          .from('profiles')
          .select('id, full_name')
          .eq('role', 'user');

      final productsData = await supabase
          .from('products')
          .select('id, name, price');

      setState(() {
        users = List<Map<String, dynamic>>.from(usersData);
        products = List<Map<String, dynamic>>.from(productsData);
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading data: $e')),
      );
    }
  }

  void addOrderItem() {
    setState(() => orderItems.add(OrderItem()));
  }

  void removeOrderItem(int index) {
    setState(() => orderItems.removeAt(index));
  }

  Future<void> createOrder() async {
    if (selectedUserId == null || orderItems.any((item) => item.productId == null)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select user and all product items')),
      );
      return;
    }

    try {
      double total = 0;
      for (var item in orderItems) {
        final product = products.firstWhere((p) => p['id'] == item.productId);
        item.price = double.parse(product['price'].toString());
        total += item.price! * item.quantity;
      }

      final orderRes = await supabase.from('orders').insert({
        'user_id': selectedUserId,
        'total': total,
        'status': status,
      }).select().single();

      final orderId = orderRes['id'];

      for (var item in orderItems) {
        await supabase.from('order_items').insert({
          'order_id': orderId,
          'product_id': item.productId,
          'quantity': item.quantity,
          'price': item.price,
        });
      }

      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Order created successfully')));

      // Redirect to OrdersPage after successful creation
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const OrdersPage()),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to create order: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Order'), backgroundColor: Colors.green),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Select Customer:', style: TextStyle(fontWeight: FontWeight.bold)),
                    DropdownButtonFormField<String>(
                      value: selectedUserId,
                      items: users.map((user) {
                        return DropdownMenuItem<String>(
                          value: user['id'] as String,
                          child: Text(user['full_name'] ?? 'Unknown'),
                        );
                      }).toList(),
                      onChanged: (value) => setState(() => selectedUserId = value),
                      decoration: const InputDecoration(border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 20),
                    const Text('Order Items:', style: TextStyle(fontWeight: FontWeight.bold)),
                    ...orderItems.asMap().entries.map((entry) {
                      final index = entry.key;
                      final item = entry.value;
                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            children: [
                              DropdownButtonFormField<String>(
                                value: item.productId,
                                items: products.map((product) {
                                  return DropdownMenuItem<String>(
                                    value: product['id'] as String,
                                    child: Text(product['name'] ?? 'Unnamed'),
                                  );
                                }).toList(),
                                onChanged: (value) => setState(() => item.productId = value),
                                decoration: const InputDecoration(labelText: 'Select Product'),
                              ),
                              const SizedBox(height: 8),
                              TextFormField(
                                initialValue: item.quantity.toString(),
                                decoration: const InputDecoration(labelText: 'Quantity'),
                                keyboardType: TextInputType.number,
                                onChanged: (value) =>
                                    item.quantity = int.tryParse(value) ?? 1,
                              ),
                              const SizedBox(height: 10),
                              if (orderItems.length > 1)
                                TextButton.icon(
                                  onPressed: () => removeOrderItem(index),
                                  icon: const Icon(Icons.delete, color: Colors.red),
                                  label: const Text('Remove', style: TextStyle(color: Colors.red)),
                                ),
                            ],
                          ),
                        ),
                      );
                    }),
                    const SizedBox(height: 10),
                    TextButton.icon(
                      onPressed: addOrderItem,
                      icon: const Icon(Icons.add),
                      label: const Text('Add Item'),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: createOrder,
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                        child: const Text('Create Order'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

class OrderItem {
  String? productId;
  int quantity;
  double? price;

  OrderItem({this.productId, this.quantity = 1});
}

import 'package:flutter/material.dart';
import 'cart.dart'; // Your Cart singleton

class ProductsPage extends StatelessWidget {
  const ProductsPage({super.key});

  final List<Map<String, dynamic>> fruits = const [
    {
      'id': 'uuid-fruit-1', // Replace with real UUIDs from your products table
      'name': 'Banana',
      'price': 1.2,
      'image': 'assets/banana.jpg',
    },
    {
      'id': 'uuid-fruit-2',
      'name': 'Apple',
      'price': 2.0,
      'image': 'assets/apple.jpg',
    },
    {
      'id': 'uuid-fruit-3',
      'name': 'Mango',
      'price': 1.8,
      'image': 'assets/mango.jpg',
    },
  ];

  final List<Map<String, dynamic>> vegetables = const [
    {
      'id': 'uuid-veggie-1',
      'name': 'Onion',
      'price': 0.9,
      'image': 'assets/onion.jpg',
    },
    {
      'id': 'uuid-veggie-2',
      'name': 'Tomato',
      'price': 1.1,
      'image': 'assets/xabuub.jpg',
    },
    {
      'id': 'uuid-veggie-3',
      'name': 'Potato',
      'price': 1.6,
      'image': 'assets/potato.jpg',
    },
  ];

  Widget buildSection(String title, List<Map<String, dynamic>> items, BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$title Section',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.green[800],
          ),
        ),
        const SizedBox(height: 20),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: items.map((item) {
              return Container(
                width: 160,
                margin: const EdgeInsets.only(right: 16),
                decoration: BoxDecoration(
                  color: Colors.green[50],
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(2, 2)),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                      child: Image.asset(
                        item['image'],
                        width: 160,
                        height: 120,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        children: [
                          Text(
                            item['name'],
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.green[800],
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '\$${item['price'].toStringAsFixed(2)}',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.green[600],
                            ),
                          ),
                          const SizedBox(height: 10),
                          ElevatedButton(
                            onPressed: () {
                              Cart().addItem(
                                CartItem(
                                  productId: item['id'],
                                  name: item['name'],
                                  price: item['price'],
                                ),
                              );
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('${item['name']} added to cart')),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              minimumSize: const Size(120, 36),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: const Text('Add to Cart'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 30),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
        backgroundColor: Colors.green,
      ),
      body: Container(
        color: Colors.white,
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            buildSection('Fruits', fruits, context),
            buildSection('Vegetables', vegetables, context),
          ],
        ),
      ),
    );
  }
}

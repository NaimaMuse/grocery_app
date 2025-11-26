import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AddCustomerPage extends StatefulWidget {
  const AddCustomerPage({super.key});

  @override
  State<AddCustomerPage> createState() => _AddCustomerPageState();
}

class _AddCustomerPageState extends State<AddCustomerPage> {
  final client = Supabase.instance.client;

  List<dynamic> customers = [];
  bool isLoading = false;

  final _formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  String? editingCustomerId; // ✅ Changed from int? to String?

  @override
  void initState() {
    super.initState();
    _fetchCustomers();
  }

  Future<void> _fetchCustomers() async {
    setState(() => isLoading = true);
    final res = await client.from('customers').select().order('id', ascending: true);
    setState(() {
      customers = res;
      isLoading = false;
    });
  }

  Future<void> _saveCustomer() async {
    if (!_formKey.currentState!.validate()) return;

    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final phone = phoneController.text.trim();

    if (editingCustomerId == null) {
      await client.from('customers').insert({'name': name, 'email': email, 'phone': phone});
    } else {
      await client
          .from('customers')
          .update({'name': name, 'email': email, 'phone': phone})
          .eq('id', editingCustomerId); // ✅ Now uses string ID
    }

    _clearForm();
    await _fetchCustomers();
    _showMessage(editingCustomerId == null ? "✅ Customer added" : "✅ Customer updated");
  }

  Future<void> _deleteCustomer(dynamic id) async {
    await client.from('customers').delete().eq('id', id);
    if (editingCustomerId == id.toString()) _clearForm();
    await _fetchCustomers();
    _showMessage("🗑️ Customer deleted");
  }

  void _editCustomer(dynamic customer) {
    setState(() {
      editingCustomerId = customer['id'].toString(); // ✅ Ensure ID is string
      nameController.text = customer['name'] ?? '';
      emailController.text = customer['email'] ?? '';
      phoneController.text = customer['phone'] ?? '';
    });
  }

  void _clearForm() {
    setState(() {
      editingCustomerId = null;
      nameController.clear();
      emailController.clear();
      phoneController.clear();
    });
  }

  void _showMessage(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green[50],
      appBar: AppBar(
        title: const Text('Add Customers'),
        backgroundColor: Colors.green,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              color: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      Text(
                        editingCustomerId == null ? "➕ Add New Customer" : "✏️ Edit Customer",
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.green[800]),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: nameController,
                        decoration: const InputDecoration(
                          labelText: "Name",
                          focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.green)),
                        ),
                        validator: (val) => val == null || val.isEmpty ? "Enter a name" : null,
                      ),
                      TextFormField(
                        controller: emailController,
                        decoration: const InputDecoration(
                          labelText: "Email",
                          focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.green)),
                        ),
                        validator: (val) {
                          if (val == null || val.isEmpty) return "Enter an email";
                          final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
                          if (!emailRegex.hasMatch(val)) return "Enter a valid email";
                          return null;
                        },
                      ),
                      TextFormField(
                        controller: phoneController,
                        decoration: const InputDecoration(
                          labelText: "Phone",
                          focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.green)),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          ElevatedButton.icon(
                            onPressed: _saveCustomer,
                            icon: const Icon(Icons.save),
                            label: Text(editingCustomerId == null ? "Add Customer" : "Update"),
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                          ),
                          const SizedBox(width: 16),
                          if (editingCustomerId != null)
                            TextButton(
                              onPressed: _clearForm,
                              child: const Text("Cancel"),
                            ),
                        ],
                      )
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : customers.isEmpty
                      ? const Center(child: Text("No customers found"))
                      : ListView.builder(
                          itemCount: customers.length,
                          itemBuilder: (context, index) {
                            final customer = customers[index];
                            return Card(
                              color: Colors.white,
                              margin: const EdgeInsets.symmetric(vertical: 6),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: Colors.green[100],
                                  child: const Icon(Icons.person, color: Colors.green),
                                ),
                                title: Text(customer['name'] ?? ''),
                                subtitle: Text(customer['email'] ?? ''),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit, color: Colors.blue),
                                      onPressed: () => _editCustomer(customer),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete, color: Colors.red),
                                      onPressed: () => _deleteCustomer(customer['id']),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}

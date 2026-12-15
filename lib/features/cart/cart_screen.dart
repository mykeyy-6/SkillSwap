import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:skillswap/core/models/cart_item_model.dart';
import 'package:skillswap/features/cart/checkout_screen.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      return const Scaffold(body: Center(child: Text('Please sign in')));
    }
    final cart = FirebaseFirestore.instance.collection('Users').doc(uid).collection('Cart');
    return Scaffold(
      appBar: AppBar(title: const Text('My Cart')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: cart.snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const Center(child: Text('Unable to load cart.'));
          }
          final docs = snapshot.data?.docs ?? [];
          if (docs.isEmpty) {
            return const Center(child: Text('Your cart is empty'));
          }
          final items = docs.map(CartItemModel.fromDocument).toList();
          double subtotal = 0;
          for (final item in items) {
            subtotal += item.price * item.quantity;
          }
          const fee = 1.50;
          final total = subtotal + fee;
          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final doc = docs[index];
                    final item = items[index];
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(item.title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 16)),
                                  Text(item.providerName, style: Theme.of(context).textTheme.bodySmall),
                                  const SizedBox(height: 6),
                                  Text('\$${item.price.toStringAsFixed(2)}', style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold)),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.remove),
                              onPressed: () async {
                                final newQuantity = item.quantity - 1;
                                if (newQuantity <= 0) {
                                  await doc.reference.delete();
                                } else {
                                  await doc.reference.update({'quantity': newQuantity});
                                }
                              },
                            ),
                            Text('${item.quantity}'),
                            IconButton(
                              icon: const Icon(Icons.add),
                              onPressed: () => doc.reference.update({'quantity': item.quantity + 1}),
                            ),
                            IconButton(
                              tooltip: 'Remove',
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () => doc.reference.delete(),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  border: Border(top: BorderSide(color: Theme.of(context).dividerColor)),
                ),
                child: Column(
                  children: [
                    _summaryRow(context, 'Subtotal', subtotal),
                    _summaryRow(context, 'Student Platform Fee', fee),
                    const Divider(),
                    _summaryRow(context, 'Total', total, bold: true),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => CheckoutScreen(
                              subtotal: subtotal,
                              serviceFee: fee,
                              total: total,
                              items: items,
                            ),
                          ),
                        ),
                        child: const Text('Proceed to Checkout'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _summaryRow(BuildContext context, String label, double amount, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: bold ? Theme.of(context).textTheme.titleLarge : null),
          Text('\$${amount.toStringAsFixed(2)}', style: bold ? Theme.of(context).textTheme.titleLarge : null),
        ],
      ),
    );
  }
}

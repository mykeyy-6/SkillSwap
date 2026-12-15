import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:skillswap/core/models/cart_item_model.dart';
import 'package:skillswap/features/cart/order_success_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({
    super.key,
    required this.subtotal,
    required this.serviceFee,
    required this.total,
    required this.items,
  });

  final double subtotal;
  final double serviceFee;
  final double total;
  final List<CartItemModel> items;

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _notesController = TextEditingController();
  String _paymentMethod = 'Vodafone Cash / InstaPay';
  bool _placing = false;

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _placeOrder() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    setState(() => _placing = true);
    try {
      final orderItems = widget.items.map((item) => item.toOrderMap()).toList();
      await FirebaseFirestore.instance.collection('Orders').add({
        'buyerId': user.uid,
        'buyerEmail': user.email ?? '',
        'items': orderItems,
        'subtotal': widget.subtotal,
        'serviceFee': widget.serviceFee,
        'total': widget.total,
        'paymentMethod': _paymentMethod,
        'notes': _notesController.text.trim(),
        'status': 'Confirmed',
        'createdAt': Timestamp.now(),
      });
      final cart = FirebaseFirestore.instance.collection('Users').doc(user.uid).collection('Cart');
      final snapshot = await cart.get();
      for (final doc in snapshot.docs) {
        await doc.reference.delete();
      }
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => OrderSuccessScreen(
            total: widget.total,
            paymentMethod: _paymentMethod,
          ),
        ),
      );
    } on FirebaseException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.message ?? 'Unable to place order.')),
        );
      }
    } finally {
      if (mounted) setState(() => _placing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Order Summary', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            for (final item in widget.items)
              Card(
                child: ListTile(
                  title: Text(item.title),
                  subtitle: Text('Quantity: ${item.quantity}'),
                  trailing: Text('\$${item.price.toStringAsFixed(2)}'),
                ),
              ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notesController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Task notes (optional)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            Text('Payment Method', style: Theme.of(context).textTheme.titleLarge),
            RadioGroup<String>(
              groupValue: _paymentMethod,
              onChanged: (value) => setState(() => _paymentMethod = value ?? _paymentMethod),
              child: Column(
                children: ['Vodafone Cash / InstaPay', 'Credit / Debit Card', 'Cash on Campus'].map(
                  (method) => RadioListTile<String>(
                    value: method,
                    title: Text(method),
                  ),
                ).toList(),
              ),
            ),
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Total', style: Theme.of(context).textTheme.titleLarge),
                Text('\$${widget.total.toStringAsFixed(2)}', style: Theme.of(context).textTheme.titleLarge),
              ],
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _placing ? null : _placeOrder,
              child: _placing
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Place Order'),
            ),
          ],
        ),
      ),
    );
  }
}

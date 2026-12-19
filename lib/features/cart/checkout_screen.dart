import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:skillswap/core/models/cart_item_model.dart';
import 'package:skillswap/core/theme/app_theme.dart';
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

  static const _paymentOptions = [
    (
      title: 'Vodafone Cash / InstaPay',
      subtitle: 'Instant campus wallet transfer',
      icon: Icons.phone_android_rounded,
    ),
    (
      title: 'Credit / Debit Card',
      subtitle: 'Visa or Mastercard',
      icon: Icons.credit_card_rounded,
    ),
    (
      title: 'Cash on Campus',
      subtitle: 'Pay in person at lab or library',
      icon: Icons.handshake_outlined,
    ),
  ];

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
      final orderRef = await FirebaseFirestore.instance
          .collection('Orders')
          .add({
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
      final cart = FirebaseFirestore.instance
          .collection('Users')
          .doc(user.uid)
          .collection('Cart');
      final snapshot = await cart.get();
      for (final doc in snapshot.docs) {
        await doc.reference.delete();
      }
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => OrderSuccessScreen(
            orderId: orderRef.id,
            total: widget.total,
            paymentMethod: _paymentMethod,
            itemCount: widget.items.fold<int>(
              0,
              (total, item) => total + item.quantity,
            ),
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
            Text(
              'Order Summary',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 10),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    for (int i = 0; i < widget.items.length; i++) ...[
                      if (i > 0) const Divider(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.items[i].title,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.deepSlate,
                                  ),
                                ),
                                Text(
                                  '${widget.items[i].providerName} • Qty ${widget.items[i].quantity}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.mutedSlate,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '\$${(widget.items[i].price * widget.items[i].quantity).toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppTheme.deepSlate,
                            ),
                          ),
                        ],
                      ),
                    ],
                    const Divider(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Platform Fee',
                          style: TextStyle(color: AppTheme.mutedSlate),
                        ),
                        Text('\$${widget.serviceFee.toStringAsFixed(2)}'),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.deepSlate,
                          ),
                        ),
                        Text(
                          '\$${widget.total.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF059669),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Task Notes / Repo Link',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _notesController,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'Share your GitHub repo link, assignment PDF notes, or preferred meeting time...',
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Payment Method',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 10),
            for (final option in _paymentOptions) ...[
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: InkWell(
                  onTap: () => setState(() => _paymentMethod = option.title),
                  borderRadius: BorderRadius.circular(16),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: _paymentMethod == option.title
                          ? AppTheme.primary.withValues(alpha: 0.06)
                          : AppTheme.cardSurface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: _paymentMethod == option.title
                            ? AppTheme.primary
                            : AppTheme.border,
                        width: _paymentMethod == option.title ? 1.8 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: _paymentMethod == option.title
                                ? AppTheme.primary.withValues(alpha: 0.14)
                                : AppTheme.scaffoldBackground,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            option.icon,
                            color: _paymentMethod == option.title
                                ? AppTheme.primary
                                : AppTheme.mutedSlate,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                option.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                  color: AppTheme.deepSlate,
                                ),
                              ),
                              Text(
                                option.subtitle,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.mutedSlate,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          _paymentMethod == option.title
                              ? Icons.check_circle_rounded
                              : Icons.radio_button_unchecked_rounded,
                          color: _paymentMethod == option.title
                              ? AppTheme.primary
                              : AppTheme.mutedSlate,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _placing ? null : _placeOrder,
              child: _placing
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Confirm & Place Order'),
            ),
          ],
        ),
      ),
    );
  }
}

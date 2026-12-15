import 'package:cloud_firestore/cloud_firestore.dart';

class CartItemModel {
  const CartItemModel({
    required this.id,
    required this.serviceId,
    required this.title,
    required this.providerName,
    required this.price,
    required this.quantity,
    required this.category,
  });

  final String id;
  final String serviceId;
  final String title;
  final String providerName;
  final double price;
  final int quantity;
  final String category;

  factory CartItemModel.fromDocument(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? <String, dynamic>{};
    return CartItemModel(
      id: doc.id,
      serviceId: data['serviceId'] as String? ?? doc.id,
      title: data['title'] as String? ?? '',
      providerName: data['providerName'] as String? ?? '',
      price: (data['price'] as num?)?.toDouble() ?? 0,
      quantity: (data['quantity'] as num?)?.toInt() ?? 1,
      category: data['category'] as String? ?? '',
    );
  }

  Map<String, dynamic> toOrderMap() {
    return {
      'serviceId': serviceId,
      'title': title,
      'providerName': providerName,
      'price': price,
      'quantity': quantity,
      'category': category,
    };
  }
}

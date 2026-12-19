import 'package:cloud_firestore/cloud_firestore.dart';

class ServiceModel {
  const ServiceModel({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.price,
    required this.providerId,
    required this.providerName,
    required this.specialization,
    required this.deliveryDays,
    required this.rating,
    required this.imageUrl,
    this.providerYear = 'Year 3',
  });

  final String id;
  final String title;
  final String description;
  final String category;
  final double price;
  final String providerId;
  final String providerName;
  final String specialization;
  final int deliveryDays;
  final double rating;
  final String imageUrl;
  final String providerYear;

  factory ServiceModel.fromDocument(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? <String, dynamic>{};
    return ServiceModel(
      id: doc.id,
      title: data['title'] as String? ?? '',
      description: data['description'] as String? ?? '',
      category: data['category'] as String? ?? 'Programming',
      price: (data['price'] as num?)?.toDouble() ?? 0,
      providerId: data['providerId'] as String? ?? '',
      providerName: data['providerName'] as String? ?? 'Student',
      specialization: data['specialization'] as String? ?? 'Computer Science',
      deliveryDays: (data['deliveryDays'] as num?)?.toInt() ?? 1,
      rating: (data['rating'] as num?)?.toDouble() ?? 5.0,
      imageUrl: data['imageUrl'] as String? ?? '',
      providerYear: data['providerYear'] as String? ?? 'Year 3',
    );
  }

  Map<String, dynamic> toMap({String? overrideProviderId}) {
    return {
      'title': title,
      'description': description,
      'category': category,
      'price': price,
      'providerId': overrideProviderId ?? providerId,
      'providerName': providerName,
      'specialization': specialization,
      'providerYear': providerYear,
      'deliveryDays': deliveryDays,
      'rating': rating,
      'imageUrl': imageUrl,
      'createdAt': Timestamp.now(),
    };
  }
}

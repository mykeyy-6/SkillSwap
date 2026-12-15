import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:skillswap/core/models/service_model.dart';
import 'package:skillswap/features/cart/cart_screen.dart';
import 'package:skillswap/features/home/widgets/category_card.dart';
import 'package:skillswap/features/home/widgets/featured_banner.dart';
import 'package:skillswap/features/services/create_service_screen.dart';
import 'package:skillswap/features/services/service_details_screen.dart';
import 'package:skillswap/features/services/services_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.swap_horiz),
            SizedBox(width: 8),
            Flexible(child: Text('SkillSwap', overflow: TextOverflow.ellipsis)),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CreateServiceScreen())),
            icon: const Icon(Icons.add),
            label: const Text('Post Skill'),
          ),
          if (uid != null)
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('Users').doc(uid).collection('Cart').snapshots(),
              builder: (context, snapshot) {
                final count = snapshot.data?.docs.length ?? 0;
                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.shopping_cart),
                      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CartScreen())),
                    ),
                    if (count > 0)
                      Positioned(
                        right: 2,
                        top: 2,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(color: Theme.of(context).colorScheme.error, shape: BoxShape.circle),
                          constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                          child: Text('$count', style: const TextStyle(color: Colors.white, fontSize: 10), textAlign: TextAlign.center),
                        ),
                      ),
                  ],
                );
              },
            ),
          IconButton(
            tooltip: 'Sign out',
            icon: const Icon(Icons.logout),
            onPressed: () => FirebaseAuth.instance.signOut(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FeaturedBanner(
              onOfferSkill: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CreateServiceScreen())),
            ),
            const SizedBox(height: 20),
            Text('Categories', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 10),
            Row(
              children: [
                _category(context, 'Programming', Icons.code),
                _category(context, 'Tutoring', Icons.school),
                _category(context, 'Projects', Icons.folder_special),
                _category(context, 'Design', Icons.brush),
              ],
            ),
            const SizedBox(height: 20),
            Text('Featured CS Services', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 10),
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('Services').orderBy('createdAt', descending: true).limit(6).snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator()));
                }
                if (snapshot.hasError) {
                  return const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text('Unable to load services right now.'),
                    ),
                  );
                }
                final docs = snapshot.data?.docs ?? [];
                if (docs.isEmpty) {
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          const Text('No services yet. Add sample listings to explore the marketplace.'),
                          const SizedBox(height: 12),
                          OutlinedButton.icon(
                            onPressed: () => _seedServices(context),
                            icon: const Icon(Icons.auto_awesome),
                            label: const Text('Seed Sample CS Services'),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final doc = docs[index] as DocumentSnapshot<Map<String, dynamic>>;
                    final service = ServiceModel.fromDocument(doc);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        tileColor: Theme.of(context).colorScheme.surface,
                        leading: CircleAvatar(
                          backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                          child: Icon(Icons.code, color: Theme.of(context).colorScheme.primary),
                        ),
                        title: Text(service.title),
                        subtitle: Text('${service.category} • \$${service.price.toStringAsFixed(2)}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.star, size: 16, color: Colors.amber),
                            Text(service.rating.toStringAsFixed(1)),
                          ],
                        ),
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ServiceDetailsScreen(service: service))),
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _category(BuildContext context, String title, IconData icon) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3),
        child: CategoryCard(
          title: title,
          icon: icon,
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ServicesScreen(initialCategory: title))),
        ),
      ),
    );
  }

  Future<void> _seedServices(BuildContext context) async {
    final user = FirebaseAuth.instance.currentUser;
    final samples = [
      ['Python & Data Structures Tutoring', 'Tutoring', 15.0, 'Personalized Python and data structures tutoring with practice problems.'],
      ['Flutter Bug Fixing & UI Polish', 'Programming', 25.0, 'Fix Flutter bugs and improve a mobile app interface with polished Material widgets.'],
      ['SQL Database Schema Design', 'Projects', 30.0, 'Design a normalized SQL schema, relationships, constraints, and sample queries.'],
      ['Figma Mobile App Prototype', 'Design', 20.0, 'Create a clean student-friendly Figma prototype for a mobile application.'],
    ];
    final batch = FirebaseFirestore.instance.batch();
    for (final sample in samples) {
      final ref = FirebaseFirestore.instance.collection('Services').doc();
      batch.set(ref, {
        'title': sample[0],
        'description': sample[3],
        'category': sample[1],
        'price': sample[2],
        'providerId': user?.uid ?? '',
        'providerName': user?.displayName ?? 'SkillSwap Student',
        'specialization': 'Computer Science',
        'deliveryDays': 3,
        'rating': 5.0,
        'imageUrl': '',
        'createdAt': Timestamp.now(),
      });
    }
    try {
      await batch.commit();
    } on FirebaseException catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.message ?? 'Unable to seed sample services.')),
        );
      }
    }
  }
}

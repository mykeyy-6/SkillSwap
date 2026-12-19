import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:skillswap/core/models/service_model.dart';
import 'package:skillswap/core/theme/app_theme.dart';

class CategoryStyle {
  const CategoryStyle({
    required this.icon,
    required this.color,
    required this.gradient,
    required this.tint,
  });

  final IconData icon;
  final Color color;
  final List<Color> gradient;
  final Color tint;
}

class SampleServices {
  static const List<String> categories = [
    'Programming',
    'Tutoring',
    'Projects',
    'Design',
  ];

  static CategoryStyle styleFor(String category) {
    switch (category) {
      case 'Tutoring':
        return const CategoryStyle(
          icon: Icons.school_rounded,
          color: Color(0xFF0EA5E9),
          gradient: [Color(0xFF0284C7), Color(0xFF38BDF8)],
          tint: Color(0xFFE0F2FE),
        );
      case 'Projects':
        return const CategoryStyle(
          icon: Icons.rocket_launch_rounded,
          color: Color(0xFF10B981),
          gradient: [Color(0xFF059669), Color(0xFF34D399)],
          tint: Color(0xFFD1FAE5),
        );
      case 'Design':
        return const CategoryStyle(
          icon: Icons.palette_rounded,
          color: Color(0xFFF59E0B),
          gradient: [Color(0xFFD97706), Color(0xFFFBBF24)],
          tint: Color(0xFFFEF3C7),
        );
      case 'Programming':
      default:
        return const CategoryStyle(
          icon: Icons.code_rounded,
          color: AppTheme.primary,
          gradient: [Color(0xFF4338CA), Color(0xFF6366F1)],
          tint: Color(0xFFE0E7FF),
        );
    }
  }

  static const List<ServiceModel> items = [
    ServiceModel(
      id: 'demo-python-ds',
      title: 'Fix Python & Data Structures Bugs',
      description:
          'Fast, clean debugging for Python scripts, recursion, trees, graphs, and dynamic programming assignments.\n\n'
          'Deliverables:\n'
          '- Root-cause bug fix with clean, PEP-8 compliant Python code\n'
          '- Time & space complexity notes for every fixed function\n'
          '- Unit test cases verifying edge cases\n'
          '- 15-minute walkthrough so you understand every change',
      category: 'Programming',
      price: 15.0,
      providerId: 'demo-ahmed',
      providerName: 'Ahmed Hassan',
      specialization: 'CS',
      providerYear: 'Year 3',
      deliveryDays: 1,
      rating: 4.9,
      imageUrl:
          'https://images.unsplash.com/photo-1526374965328-7f61d4dc18c5?auto=format&fit=crop&w=900&q=80',
    ),
    ServiceModel(
      id: 'demo-sql-db',
      title: 'Database Normalization & SQL Queries',
      description:
          'Master ER diagrams, 1NF/2NF/3NF/BCNF normalization, and complex SQL joins, subqueries, and indexing.\n\n'
          'Deliverables:\n'
          '- Step-by-step schema normalization up to 3NF/BCNF\n'
          '- Clean DDL scripts with primary & foreign key constraints\n'
          '- Optimized SQL queries with sample test data\n'
          '- Annotated PDF cheat-sheet for your exam or lab',
      category: 'Tutoring',
      price: 20.0,
      providerId: 'demo-sara',
      providerName: 'Sara Ashraf',
      specialization: 'IS',
      providerYear: 'Year 4',
      deliveryDays: 2,
      rating: 4.8,
      imageUrl:
          'https://images.unsplash.com/photo-1544383835-bda2bc66a55d?auto=format&fit=crop&w=900&q=80',
    ),
    ServiceModel(
      id: 'demo-flutter-firebase',
      title: 'Flutter UI Polish & Firebase Auth Setup',
      description:
          'Turn your Flutter prototype into a crisp Material 3 app with working Firebase Auth and Firestore integration.\n\n'
          'Deliverables:\n'
          '- Clean Material 3 theme, responsive layouts, and zero overflows\n'
          '- Complete Email/Password Firebase Auth & AuthGate flow\n'
          '- Firestore CRUD service with proper error handling\n'
          '- Clean Git commit history and setup README',
      category: 'Projects',
      price: 35.0,
      providerId: 'demo-youssef',
      providerName: 'Youssef Osama',
      specialization: 'SE',
      providerYear: 'Year 4',
      deliveryDays: 3,
      rating: 5.0,
      imageUrl:
          'https://images.unsplash.com/photo-1551650975-87deedd944c3?auto=format&fit=crop&w=900&q=80',
    ),
    ServiceModel(
      id: 'demo-figma-proto',
      title: 'Figma Mobile App Prototype (5 Screens)',
      description:
          'Modern, interactive 5-screen Figma mobile prototype ready for your HCI course, hackathon, or graduation pitch.\n\n'
          'Deliverables:\n'
          '- 5 high-fidelity mobile screens with auto-layout\n'
          '- Clickable Figma prototype flow for live demos\n'
          '- Reusable color & typography style tokens\n'
          '- Exported PNG assets and developer handoff link',
      category: 'Design',
      price: 25.0,
      providerId: 'demo-mariam',
      providerName: 'Mariam Khaled',
      specialization: 'CS',
      providerYear: 'Year 3',
      deliveryDays: 2,
      rating: 4.9,
      imageUrl:
          'https://images.unsplash.com/photo-1586717791821-3f44a563fa4c?auto=format&fit=crop&w=900&q=80',
    ),
    ServiceModel(
      id: 'demo-algo-prep',
      title: '1-on-1 Algorithms & Big-O Exam Prep',
      description:
          'Focused 60-minute 1-on-1 session covering Asymptotic Analysis, Divide & Conquer, Greedy, and DP.\n\n'
          'Deliverables:\n'
          '- Live 60-minute interactive problem-solving session\n'
          '- Recurrence relations & Big-O proof walkthroughs\n'
          '- Curated set of 10 exam-style practice problems\n'
          '- Session recording & summary notes',
      category: 'Tutoring',
      price: 18.0,
      providerId: 'demo-omar',
      providerName: 'Omar Tarek',
      specialization: 'AI',
      providerYear: 'Year 3',
      deliveryDays: 1,
      rating: 4.7,
      imageUrl:
          'https://images.unsplash.com/photo-1516321318423-f06f85e504b3?auto=format&fit=crop&w=900&q=80',
    ),
    ServiceModel(
      id: 'demo-rest-api',
      title: 'Build REST API with FastAPI / Node.js',
      description:
          'Production-structured backend REST API with JWT auth, validation, and Swagger/OpenAPI docs for your project.\n\n'
          'Deliverables:\n'
          '- Modular FastAPI or Express/Node.js REST endpoints\n'
          '- Request validation, error middleware, and JWT auth\n'
          '- Interactive Swagger / Postman collection\n'
          '- Docker or local run instructions',
      category: 'Projects',
      price: 40.0,
      providerId: 'demo-karim',
      providerName: 'Karim Nabil',
      specialization: 'SE',
      providerYear: 'Year 4',
      deliveryDays: 4,
      rating: 4.9,
      imageUrl:
          'https://images.unsplash.com/photo-1555066931-4365d14bab8c?auto=format&fit=crop&w=900&q=80',
    ),
    ServiceModel(
      id: 'demo-cpp-pointers',
      title: 'Debug C++ Pointers & Memory Leaks',
      description:
          'Eliminate segmentation faults, dangling pointers, and Valgrind memory leaks in your C/C++ coursework.\n\n'
          'Deliverables:\n'
          '- Fixed C++ source with zero Valgrind leaks\n'
          '- Clear inline comments explaining pointer & heap ownership\n'
          '- Smart pointer (unique_ptr/shared_ptr) refactor option\n'
          '- Makefile / CMake build verification',
      category: 'Programming',
      price: 12.0,
      providerId: 'demo-nour',
      providerName: 'Nour El-Din',
      specialization: 'CS',
      providerYear: 'Year 2',
      deliveryDays: 1,
      rating: 4.8,
      imageUrl:
          'https://images.unsplash.com/photo-1515879218367-8466d910aaa4?auto=format&fit=crop&w=900&q=80',
    ),
    ServiceModel(
      id: 'demo-dashboard-ui',
      title: 'Modern Dashboard UI & Wireframing',
      description:
          'Clean SaaS-style admin dashboard wireframes and UI kit tailored for web & graduation project demos.\n\n'
          'Deliverables:\n'
          '- Low-fi wireframe + high-fi dashboard design in Figma\n'
          '- Data table, analytics cards, and sidebar navigation system\n'
          '- Responsive desktop & tablet breakpoints\n'
          '- Ready-to-code spacing and hex color specs',
      category: 'Design',
      price: 30.0,
      providerId: 'demo-salma',
      providerName: 'Salma Adel',
      specialization: 'CS',
      providerYear: 'Year 3',
      deliveryDays: 2,
      rating: 4.9,
      imageUrl:
          'https://images.unsplash.com/photo-1507238691740-187a5b1d37b8?auto=format&fit=crop&w=900&q=80',
    ),
  ];

  static Future<bool> seedDemoServices(BuildContext context) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return false;
    final batch = FirebaseFirestore.instance.batch();
    for (final item in items) {
      final ref = FirebaseFirestore.instance.collection('Services').doc(item.id);
      batch.set(ref, item.toMap(overrideProviderId: user.uid));
    }
    try {
      await batch.commit();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Loaded 8 demo CS services into marketplace!')),
        );
      }
      return true;
    } on FirebaseException catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.message ?? 'Unable to load demo services.')),
        );
      }
      return false;
    }
  }

  static Future<void> addToCart(
    BuildContext context,
    ServiceModel service, {
    VoidCallback? onGoToCart,
  }) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    try {
      final cartRef = FirebaseFirestore.instance
          .collection('Users')
          .doc(uid)
          .collection('Cart')
          .doc(service.id);
      final existing = await cartRef.get();
      final quantity = existing.exists
          ? ((existing.data()?['quantity'] as num?)?.toInt() ?? 1) + 1
          : 1;
      await cartRef.set({
        'serviceId': service.id,
        'title': service.title,
        'providerName': service.providerName,
        'price': service.price,
        'quantity': quantity,
        'category': service.category,
      }, SetOptions(merge: true));
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Added "${service.title}" to cart'),
          action: onGoToCart != null
              ? SnackBarAction(
                  label: 'Go to Cart',
                  textColor: AppTheme.secondary,
                  onPressed: onGoToCart,
                )
              : null,
        ),
      );
    } on FirebaseException catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message ?? 'Unable to add to cart.')),
      );
    }
  }
}

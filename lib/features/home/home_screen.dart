import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:skillswap/core/data/sample_services.dart';
import 'package:skillswap/core/models/service_model.dart';
import 'package:skillswap/core/theme/app_theme.dart';
import 'package:skillswap/features/cart/cart_screen.dart';
import 'package:skillswap/features/home/widgets/category_card.dart';
import 'package:skillswap/features/home/widgets/featured_banner.dart';
import 'package:skillswap/features/services/create_service_screen.dart';
import 'package:skillswap/features/services/service_details_screen.dart';
import 'package:skillswap/features/services/services_screen.dart';
import 'package:skillswap/features/services/widgets/service_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  String _exploreCategory = 'All';

  void _openExplore([String category = 'All']) {
    setState(() {
      _exploreCategory = category;
      _currentIndex = 1;
    });
  }

  void _switchTab(int index) {
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    final pages = [
      _HomeFeedTab(
        onBrowseSkills: () => _openExplore('All'),
        onCategoryTap: _openExplore,
        onPostSkill: () => _switchTab(2),
        onGoToCart: () => _switchTab(3),
      ),
      ServicesScreen(
        key: ValueKey(_exploreCategory),
        initialCategory: _exploreCategory,
        embedded: true,
        onGoToCart: () => _switchTab(3),
      ),
      CreateServiceScreen(
        embedded: true,
        onPublished: () => _openExplore('All'),
      ),
      CartScreen(
        embedded: true,
        onExploreSkills: () => _openExplore('All'),
      ),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppTheme.cardSurface,
          border: Border(top: BorderSide(color: AppTheme.border)),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: _switchTab,
          type: BottomNavigationBarType.fixed,
          backgroundColor: AppTheme.cardSurface,
          selectedItemColor: AppTheme.primary,
          unselectedItemColor: AppTheme.mutedSlate,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
          unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 12),
          elevation: 0,
          items: [
            const BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.explore_outlined),
              activeIcon: Icon(Icons.explore_rounded),
              label: 'Explore',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.add_circle_outline_rounded),
              activeIcon: Icon(Icons.add_circle_rounded),
              label: 'Post',
            ),
            BottomNavigationBarItem(
              icon: _CartBadgeIcon(uid: uid, active: false),
              activeIcon: _CartBadgeIcon(uid: uid, active: true),
              label: 'Cart',
            ),
          ],
        ),
      ),
    );
  }
}

class _CartBadgeIcon extends StatelessWidget {
  const _CartBadgeIcon({required this.uid, required this.active});

  final String? uid;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final icon = Icon(active ? Icons.shopping_cart_rounded : Icons.shopping_cart_outlined);
    if (uid == null) return icon;

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('Users')
          .doc(uid)
          .collection('Cart')
          .snapshots(),
      builder: (context, snapshot) {
        final docs = snapshot.data?.docs ?? [];
        int count = 0;
        for (final doc in docs) {
          count += (doc.data()['quantity'] as num?)?.toInt() ?? 1;
        }
        if (count == 0) return icon;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            icon,
            Positioned(
              right: -8,
              top: -4,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(
                  color: AppTheme.secondary,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.white, width: 1.2),
                ),
                constraints: const BoxConstraints(minWidth: 18, minHeight: 16),
                child: Text(
                  count > 99 ? '99+' : '$count',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _HomeFeedTab extends StatefulWidget {
  const _HomeFeedTab({
    required this.onBrowseSkills,
    required this.onCategoryTap,
    required this.onPostSkill,
    required this.onGoToCart,
  });

  final VoidCallback onBrowseSkills;
  final ValueChanged<String> onCategoryTap;
  final VoidCallback onPostSkill;
  final VoidCallback onGoToCart;

  @override
  State<_HomeFeedTab> createState() => _HomeFeedTabState();
}

class _HomeFeedTabState extends State<_HomeFeedTab> {
  bool _seeding = false;

  Future<void> _handleSeed() async {
    setState(() => _seeding = true);
    await SampleServices.seedDemoServices(context);
    if (mounted) setState(() => _seeding = false);
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final uid = user?.uid;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 68,
        title: uid == null
            ? const Text('SkillSwap')
            : StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                stream: FirebaseFirestore.instance.collection('Users').doc(uid).snapshots(),
                builder: (context, snapshot) {
                  final data = snapshot.data?.data();
                  final rawName = (data?['name'] as String?)?.trim();
                  final displayName = (rawName != null && rawName.isNotEmpty)
                      ? rawName.split(' ').first
                      : (user?.displayName?.split(' ').first ??
                          user?.email?.split('@').first ??
                          'Student');
                  final spec = (data?['specialization'] as String?) ?? 'Computer Science';
                  return Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [AppTheme.primary, AppTheme.secondary],
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.swap_horiz_rounded, color: Colors.white, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Hey, $displayName 👋',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.deepSlate,
                                letterSpacing: -0.3,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppTheme.primary.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                spec,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            icon: const Icon(Icons.logout_rounded, color: AppTheme.mutedSlate),
            onPressed: () => FirebaseAuth.instance.signOut(),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FeaturedBanner(
              onBrowseSkills: widget.onBrowseSkills,
              onOfferSkill: widget.onPostSkill,
            ),
            const SizedBox(height: 16),
            const Row(
              children: [
                Expanded(
                  child: _StatPill(
                    icon: Icons.groups_rounded,
                    value: '50+ Peers',
                    color: AppTheme.primary,
                  ),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: _StatPill(
                    icon: Icons.bolt_rounded,
                    value: 'Avg. 24h Delivery',
                    color: AppTheme.secondary,
                  ),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: _StatPill(
                    icon: Icons.auto_awesome,
                    value: 'AI Priced',
                    color: Color(0xFFF59E0B),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Browse Categories', style: Theme.of(context).textTheme.titleLarge),
                TextButton(
                  onPressed: widget.onBrowseSkills,
                  child: const Text('See All'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 2.35,
              children: [
                CategoryCard(
                  title: 'Programming',
                  subtitle: 'Python, C++, Web',
                  icon: Icons.code_rounded,
                  onTap: () => widget.onCategoryTap('Programming'),
                ),
                CategoryCard(
                  title: 'Tutoring',
                  subtitle: '1-on-1 & Exam Prep',
                  icon: Icons.school_rounded,
                  onTap: () => widget.onCategoryTap('Tutoring'),
                ),
                CategoryCard(
                  title: 'Projects',
                  subtitle: 'APIs, Flutter, SQL',
                  icon: Icons.rocket_launch_rounded,
                  onTap: () => widget.onCategoryTap('Projects'),
                ),
                CategoryCard(
                  title: 'Design',
                  subtitle: 'Figma & UI Kits',
                  icon: Icons.palette_rounded,
                  onTap: () => widget.onCategoryTap('Design'),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Trending Now', style: Theme.of(context).textTheme.titleLarge),
                TextButton(
                  onPressed: widget.onBrowseSkills,
                  child: const Text('Explore Marketplace'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection('Services')
                  .orderBy('createdAt', descending: true)
                  .limit(8)
                  .snapshots(),
              builder: (context, snapshot) {
                final docs = snapshot.data?.docs ?? [];
                final isEmpty = docs.isEmpty;
                final services = isEmpty
                    ? SampleServices.items
                    : docs.map(ServiceModel.fromDocument).toList();

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (isEmpty && snapshot.connectionState != ConnectionState.waiting)
                      Container(
                        margin: const EdgeInsets.only(bottom: 14),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppTheme.primary.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppTheme.primary.withValues(alpha: 0.2)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.auto_awesome, color: AppTheme.primary),
                            const SizedBox(width: 10),
                            const Expanded(
                              child: Text(
                                'Showing curated CS demo skills. Save them to your live Firestore catalog?',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.deepSlate,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            FilledButton(
                              onPressed: _seeding ? null : _handleSeed,
                              style: FilledButton.styleFrom(
                                backgroundColor: AppTheme.primary,
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                minimumSize: Size.zero,
                              ),
                              child: _seeding
                                  ? const SizedBox(
                                      width: 14,
                                      height: 14,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Text('Load Demo Services', style: TextStyle(fontSize: 12)),
                            ),
                          ],
                        ),
                      ),
                    SizedBox(
                      height: 256,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: services.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 12),
                        itemBuilder: (context, index) {
                          final service = services[index];
                          return SizedBox(
                            width: 215,
                            child: ServiceCard(
                              service: service,
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ServiceDetailsScreen(service: service),
                                ),
                              ),
                              onAddToCart: () => SampleServices.addToCart(
                                context,
                                service,
                                onGoToCart: widget.onGoToCart,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({
    required this.icon,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.cardSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppTheme.deepSlate,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

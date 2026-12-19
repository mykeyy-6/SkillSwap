import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:skillswap/core/data/sample_services.dart';
import 'package:skillswap/core/models/service_model.dart';
import 'package:skillswap/core/theme/app_theme.dart';
import 'package:skillswap/features/cart/cart_screen.dart';
import 'package:skillswap/features/services/service_details_screen.dart';
import 'package:skillswap/features/services/widgets/service_card.dart';

class ServicesScreen extends StatefulWidget {
  const ServicesScreen({
    super.key,
    this.initialCategory = 'All',
    this.embedded = false,
    this.onGoToCart,
  });

  final String initialCategory;
  final bool embedded;
  final VoidCallback? onGoToCart;

  @override
  State<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends State<ServicesScreen> {
  final _searchController = TextEditingController();
  late String _category;
  String _sortBy = 'Newest';
  bool _seeding = false;

  static const _categories = [
    'All',
    'Programming',
    'Tutoring',
    'Projects',
    'Design',
  ];

  static const _sortOptions = [
    'Newest',
    'Price: Low → High',
    'Top Rated',
  ];

  @override
  void initState() {
    super.initState();
    _category = widget.initialCategory;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _seed() async {
    setState(() => _seeding = true);
    await SampleServices.seedDemoServices(context);
    if (mounted) setState(() => _seeding = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: !widget.embedded,
        title: const Text('Explore CS Skills'),
        actions: [
          PopupMenuButton<String>(
            initialValue: _sortBy,
            tooltip: 'Sort services',
            icon: const Icon(Icons.sort_rounded),
            onSelected: (value) => setState(() => _sortBy = value),
            itemBuilder: (_) => _sortOptions
                .map(
                  (option) => PopupMenuItem<String>(
                    value: option,
                    child: Row(
                      children: [
                        Icon(
                          _sortBy == option ? Icons.check_circle_rounded : Icons.circle_outlined,
                          size: 16,
                          color: _sortBy == option ? AppTheme.primary : AppTheme.mutedSlate,
                        ),
                        const SizedBox(width: 8),
                        Text(option),
                      ],
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        child: Column(
          children: [
            TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Search Python, SQL, Flutter, Figma...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        tooltip: 'Clear search',
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                        },
                      )
                    : null,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 38,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _categories.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final category = _categories[index];
                        final selected = _category == category;
                        return ChoiceChip(
                          label: Text(category),
                          selected: selected,
                          showCheckmark: false,
                          labelStyle: TextStyle(
                            color: selected ? Colors.white : AppTheme.deepSlate,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                          selectedColor: AppTheme.primary,
                          backgroundColor: AppTheme.cardSurface,
                          side: BorderSide(
                            color: selected ? AppTheme.primary : AppTheme.border,
                          ),
                          onSelected: (_) => setState(() => _category = category),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Text(
                  'Sorted by: $_sortBy',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.mutedSlate,
                  ),
                ),
                const Spacer(),
                InkWell(
                  onTap: () {
                    final nextIndex = (_sortOptions.indexOf(_sortBy) + 1) % _sortOptions.length;
                    setState(() => _sortBy = _sortOptions[nextIndex]);
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                    child: Row(
                      children: [
                        Icon(Icons.swap_vert_rounded, size: 15, color: AppTheme.primary),
                        SizedBox(width: 4),
                        Text(
                          'Switch Sort',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Expanded(
              child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: FirebaseFirestore.instance
                    .collection('Services')
                    .orderBy('createdAt', descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final docs = snapshot.data?.docs ?? [];
                  final usingSampleFallback = docs.isEmpty;
                  final rawList = usingSampleFallback
                      ? List<ServiceModel>.from(SampleServices.items)
                      : docs.map(ServiceModel.fromDocument).toList();

                  final query = _searchController.text.trim().toLowerCase();
                  final filtered = rawList
                      .where((service) => _category == 'All' || service.category == _category)
                      .where(
                        (service) =>
                            query.isEmpty ||
                            service.title.toLowerCase().contains(query) ||
                            service.description.toLowerCase().contains(query) ||
                            service.providerName.toLowerCase().contains(query),
                      )
                      .toList();

                  if (_sortBy == 'Price: Low → High') {
                    filtered.sort((a, b) => a.price.compareTo(b.price));
                  } else if (_sortBy == 'Top Rated') {
                    filtered.sort((a, b) => b.rating.compareTo(a.rating));
                  }

                  if (filtered.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 68,
                              height: 68,
                              decoration: BoxDecoration(
                                color: AppTheme.primary.withValues(alpha: 0.1),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.search_off_rounded, size: 34, color: AppTheme.primary),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              'No matching skills found',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Try clearing your search or switching categories.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: AppTheme.mutedSlate, fontSize: 13),
                            ),
                            const SizedBox(height: 16),
                            OutlinedButton(
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _category = 'All');
                              },
                              child: const Text('Reset Filters'),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return Column(
                    children: [
                      if (usingSampleFallback)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: AppTheme.primary.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppTheme.primary.withValues(alpha: 0.2)),
                            ),
                            child: Row(
                              children: [
                                const Expanded(
                                  child: Text(
                                    'Browsing demo CS catalog',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: AppTheme.deepSlate,
                                    ),
                                  ),
                                ),
                                TextButton(
                                  onPressed: _seeding ? null : _seed,
                                  style: TextButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    minimumSize: Size.zero,
                                  ),
                                  child: Text(
                                    _seeding ? 'Loading...' : 'Load Demo Services',
                                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      Expanded(
                        child: GridView.builder(
                          padding: const EdgeInsets.only(bottom: 16),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisExtent: 256,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                          ),
                          itemCount: filtered.length,
                          itemBuilder: (context, index) {
                            final service = filtered[index];
                            return ServiceCard(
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
                                onGoToCart: widget.onGoToCart ??
                                    () => Navigator.push(
                                          context,
                                          MaterialPageRoute(builder: (_) => const CartScreen()),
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
            ),
          ],
        ),
      ),
    );
  }
}

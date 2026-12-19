import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skillswap/core/models/service_model.dart';
import 'package:skillswap/core/theme/app_theme.dart';
import 'package:skillswap/features/cart/order_success_screen.dart';
import 'package:skillswap/features/home/widgets/category_card.dart';
import 'package:skillswap/features/home/widgets/featured_banner.dart';
import 'package:skillswap/features/services/create_service_screen.dart';
import 'package:skillswap/features/services/widgets/service_card.dart';

void main() {
  test('AppTheme.light configures Material 3, palette, and TextTheme', () {
    final theme = AppTheme.light;
    expect(theme.useMaterial3, isTrue);
    expect(theme.colorScheme.primary, const Color(0xFF4F46E5));
    expect(theme.colorScheme.secondary, const Color(0xFF10B981));
    expect(theme.scaffoldBackgroundColor, const Color(0xFFF1F5F9));
    expect(theme.textTheme.headlineLarge?.fontSize, 32);
    expect(theme.textTheme.headlineMedium?.fontSize, 24);
    expect(theme.textTheme.titleLarge?.fontSize, 20);
  });

  testWidgets('FeaturedBanner renders Stack + Positioned and triggers both CTAs', (tester) async {
    var browseTapped = false;
    var postTapped = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: SizedBox(
            width: 380,
            child: FeaturedBanner(
              onBrowseSkills: () => browseTapped = true,
              onOfferSkill: () => postTapped = true,
            ),
          ),
        ),
      ),
    );

    expect(find.byType(Stack), findsWidgets);
    expect(find.byType(Positioned), findsNWidgets(2));
    expect(find.text('Need help with a CS task?'), findsOneWidget);

    await tester.tap(find.text('Browse Skills'));
    await tester.tap(find.text('AI Post Skill'));
    expect(browseTapped, isTrue);
    expect(postTapped, isTrue);
  });

  testWidgets('CategoryCard and ServiceCard display details and handle taps', (tester) async {
    var categoryTapped = false;
    var serviceTapped = false;
    var addTapped = false;
    const sample = ServiceModel(
      id: 'svc-1',
      title: 'Flutter UI Polish & Firebase Auth Setup',
      description: 'Fix UI issues',
      category: 'Programming',
      price: 25,
      providerId: 'u-1',
      providerName: 'Omar Tarek',
      specialization: 'SE',
      deliveryDays: 2,
      rating: 4.9,
      imageUrl: '',
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: SizedBox(
            width: 360,
            child: Column(
              children: [
                CategoryCard(
                  title: 'Programming',
                  subtitle: 'Python, C++, Web',
                  icon: Icons.code_rounded,
                  onTap: () => categoryTapped = true,
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 256,
                  width: 215,
                  child: ServiceCard(
                    service: sample,
                    onTap: () => serviceTapped = true,
                    onAddToCart: () => addTapped = true,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    expect(find.text('Programming'), findsNWidgets(2));
    expect(find.text('Flutter UI Polish & Firebase Auth Setup'), findsOneWidget);
    expect(find.text('\$25'), findsOneWidget);
    expect(find.text('4.9'), findsOneWidget);

    await tester.tap(find.byType(CategoryCard));
    await tester.tap(find.text('Add'));
    await tester.tap(find.text('Flutter UI Polish & Firebase Auth Setup'));
    expect(categoryTapped, isTrue);
    expect(addTapped, isTrue);
    expect(serviceTapped, isTrue);
  });

  testWidgets('CreateServiceScreen AI helper generates description, price, and live preview', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const CreateServiceScreen(),
      ),
    );

    await tester.enterText(find.widgetWithText(TextFormField, 'Service Title'), 'SQL Schema Design');
    await tester.tap(find.text('Generate Description & Price'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('25.00'), findsOneWidget);
    expect(find.textContaining('Service: SQL Schema Design'), findsOneWidget);
    expect(find.text('Live Card Preview'), findsOneWidget);
  });

  testWidgets('OrderSuccessScreen displays confirmation details', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const OrderSuccessScreen(
          orderId: 'ORD987654321',
          total: 26.50,
          paymentMethod: 'Vodafone Cash / InstaPay',
          itemCount: 2,
        ),
      ),
    );

    expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
    expect(find.text('Order Confirmed!'), findsOneWidget);
    expect(find.text('\$26.50'), findsOneWidget);
    expect(find.text('Vodafone Cash / InstaPay'), findsOneWidget);
    expect(find.text('Back to Home'), findsOneWidget);
  });
}

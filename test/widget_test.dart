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
  test('AppTheme.light configures Material 3, background, and TextTheme', () {
    final theme = AppTheme.light;
    expect(theme.useMaterial3, isTrue);
    expect(theme.scaffoldBackgroundColor, const Color(0xFFF8FAFC));
    expect(theme.textTheme.headlineLarge?.fontSize, 32);
    expect(theme.textTheme.headlineMedium?.fontSize, 24);
    expect(theme.textTheme.titleLarge?.fontSize, 20);
    expect(theme.textTheme.bodyMedium?.fontSize, 15);
    expect(theme.textTheme.bodySmall?.fontSize, 12);
  });

  testWidgets('FeaturedBanner renders Stack + Positioned and triggers CTA', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: SizedBox(
            width: 360,
            child: FeaturedBanner(onOfferSkill: () => tapped = true),
          ),
        ),
      ),
    );

    expect(find.byType(Stack), findsWidgets);
    expect(find.byType(Positioned), findsOneWidget);
    expect(find.text('Peer CS Help, Fast & Affordable'), findsOneWidget);
    await tester.tap(find.text('Offer a Skill'));
    expect(tapped, isTrue);
  });

  testWidgets('CategoryCard and ServiceCard display details and handle taps', (tester) async {
    var categoryTapped = false;
    var serviceTapped = false;
    const sample = ServiceModel(
      id: 'svc-1',
      title: 'Flutter Bug Fixing & UI Polish',
      description: 'Fix UI issues',
      category: 'Programming',
      price: 25,
      providerId: 'u-1',
      providerName: 'Omar',
      specialization: 'Software Engineering',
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
                  icon: Icons.code,
                  onTap: () => categoryTapped = true,
                ),
                SizedBox(
                  height: 220,
                  width: 180,
                  child: ServiceCard(
                    service: sample,
                    onTap: () => serviceTapped = true,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    expect(find.text('Programming'), findsNWidgets(2));
    expect(find.text('Flutter Bug Fixing & UI Polish'), findsOneWidget);
    expect(find.text('\$25.00'), findsOneWidget);
    expect(find.text('4.9'), findsOneWidget);

    await tester.tap(find.byType(CategoryCard));
    await tester.tap(find.byType(ServiceCard));
    expect(categoryTapped, isTrue);
    expect(serviceTapped, isTrue);
  });

  testWidgets('CreateServiceScreen AI helper generates description and price', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const CreateServiceScreen(),
      ),
    );

    await tester.enterText(find.widgetWithText(TextFormField, 'Service Title'), 'SQL Schema Design');
    await tester.tap(find.text('AI Generate Description & Price'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('25.00'), findsOneWidget);
    expect(find.textContaining('Service: SQL Schema Design'), findsOneWidget);
    expect(find.text('AI generated description & suggested price!'), findsOneWidget);
  });

  testWidgets('OrderSuccessScreen displays confirmation details', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const OrderSuccessScreen(
          total: 26.50,
          paymentMethod: 'Vodafone Cash / InstaPay',
        ),
      ),
    );

    expect(find.byIcon(Icons.check_circle), findsOneWidget);
    expect(find.text('Order Confirmed'), findsOneWidget);
    expect(
      find.text('Your order for \$26.50 was confirmed using Vodafone Cash / InstaPay.'),
      findsOneWidget,
    );
    expect(find.text('Back to Home'), findsOneWidget);
  });
}

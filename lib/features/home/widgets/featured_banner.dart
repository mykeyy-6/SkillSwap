import 'package:flutter/material.dart';

class FeaturedBanner extends StatelessWidget {
  const FeaturedBanner({super.key, required this.onOfferSkill});

  final VoidCallback onOfferSkill;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      constraints: const BoxConstraints(minHeight: 190),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [colors.primary, colors.primaryContainer],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            right: -12,
            bottom: -12,
            child: Icon(
              Icons.auto_awesome,
              size: 120,
              color: colors.onPrimary.withValues(alpha: 0.12),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: colors.onPrimary.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.auto_awesome, size: 16, color: colors.onPrimary),
                      const SizedBox(width: 6),
                      Text(
                        'AI-powered listings',
                        style: textTheme.bodySmall?.copyWith(color: colors.onPrimary),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Peer CS Help, Fast & Affordable',
                  style: textTheme.headlineMedium?.copyWith(color: colors.onPrimary),
                ),
                const SizedBox(height: 8),
                Text(
                  'Find student experts or earn from your CS skills.',
                  style: textTheme.bodyMedium?.copyWith(color: colors.onPrimary),
                ),
                const SizedBox(height: 12),
                FilledButton.tonal(
                  onPressed: onOfferSkill,
                  child: const Text('Offer a Skill'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:v4_career_app/core/widgets/neumorphic_container.dart';

class StatCard extends StatelessWidget {
  final String title;
  final int count;
  final IconData icon;

  const StatCard({
    super.key,
    required this.title,
    required this.count,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return NeumorphicContainer(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: Theme.of(context).iconTheme.color),
            const SizedBox(height: 16),
            Text(
              count.toString(),
              style: textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            // THIS IS THE FIX: Using a slightly smaller text style and ensuring wrapping.
            Text(
              title,
              style: textTheme.titleSmall, // Changed from titleMedium
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
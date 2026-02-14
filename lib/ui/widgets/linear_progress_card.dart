import 'package:flutter/material.dart';

class LinearProgressCard extends StatelessWidget {
  final String title;
  final double progress; // 0.0 à 1.0
  final String subtitle;

  const LinearProgressCard({
    super.key,
    required this.title,
    required this.progress,
    this.subtitle = "Progression",
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 0.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              borderRadius: BorderRadius.circular(4),
            ),
            const SizedBox(height: 8),
            Text(
              "$subtitle: ${(progress * 100).toInt()}%",
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
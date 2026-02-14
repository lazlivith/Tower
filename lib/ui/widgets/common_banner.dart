import 'package:flutter/material.dart';

class CommonBanner extends StatelessWidget {
  final String title;
  final String subtitle;
  final String imageUrl;

  const CommonBanner({
    super.key,
    required this.title,
    this.subtitle = "Expertise technique en ingénierie des structures",
    required this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 350, // Hauteur généreuse type Figma
      width: double.infinity,
      decoration: BoxDecoration(
        image: DecorationImage(
          image: NetworkImage(imageUrl),
          fit: BoxFit.cover,
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.black.withOpacity(0.3),
              Colors.black.withOpacity(0.7),
            ],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              title.toUpperCase(),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 48,
                fontWeight: FontWeight.bold,
                letterSpacing: 4,
              ),
            ),
            const SizedBox(height: 15),
            Container(
              height: 4,
              width: 60,
              color: const Color(0xFFFFC107), // Ligne d'accent jaune
            ),
            const SizedBox(height: 15),
            Text(
              subtitle,
              style: const TextStyle(color: Colors.white70, fontSize: 18),
            ),
          ],
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';

class TestimonialsSection extends StatelessWidget {
  const TestimonialsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 64),
      color: Colors.grey[50],
      child: Column(
        children: [
          Text(
            "TÉMOIGNAGES CLIENTS",
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).primaryColor,
                  letterSpacing: 1.1,
                ),
          ),
          const SizedBox(height: 48),
          SizedBox(
            height: 320, // Hauteur suffisante pour les cartes
            child: PageView(
              controller: PageController(viewportFraction: 0.85),
              children: const [
                _TestimonialCard(
                  name: "Jean Dupont",
                  role: "Directeur de Projet, Eiffage",
                  text: "Une expertise structurelle hors pair. TowerStructure a su optimiser nos coûts tout en garantissant une sécurité maximale sur le projet Tour A.",
                  rating: 5,
                ),
                _TestimonialCard(
                  name: "Marie Curie",
                  role: "Architecte Principale",
                  text: "La formation sur Graitec OMD a transformé la productivité de mon équipe. Pédagogie et technique au rendez-vous.",
                  rating: 5,
                ),
                _TestimonialCard(
                  name: "Ahmed Benali",
                  role: "Ingénieur Civil",
                  text: "Réactifs et précis. Leurs notes de calculs sont d'une clarté exemplaire pour les bureaux de contrôle.",
                  rating: 4,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TestimonialCard extends StatelessWidget {
  final String name;
  final String role;
  final String text;
  final int rating;

  const _TestimonialCard({
    required this.name,
    required this.role,
    required this.text,
    required this.rating,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (index) {
                return Icon(
                  index < rating ? Icons.star : Icons.star_border,
                  color: Colors.amber,
                );
              }),
            ),
            const SizedBox(height: 16),
            Text(
              '"$text"',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, fontStyle: FontStyle.italic),
            ),
            const SizedBox(height: 24),
            Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            Text(role, style: TextStyle(color: Colors.grey[600])),
          ],
        ),
      ),
    );
  }
}
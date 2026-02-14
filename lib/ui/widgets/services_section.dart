import 'package:flutter/material.dart';

class ServicesSection extends StatelessWidget {
  const ServicesSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 64, horizontal: 24),
      color: Colors.white,
      child: Column(
        children: [
          Text(
            "NOS EXPERTISES",
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).primaryColor,
                  letterSpacing: 1.1,
                ),
          ),
          const SizedBox(height: 16),
          Text(
            "Des solutions d'ingénierie de pointe pour vos projets complexes",
            style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.grey[600]),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 56),
          LayoutBuilder(
            builder: (context, constraints) {
              // Layout Responsive : Colonne sur mobile (< 800px), Ligne sur Desktop
              if (constraints.maxWidth < 800) {
                return const Column(
                  children: [
                    _ServiceCard(
                      icon: Icons.layers,
                      title: "BIM & Modélisation",
                      description: "Conception de maquettes numériques 3D et coordination technique.",
                    ),
                    SizedBox(height: 40),
                    _ServiceCard(
                      icon: Icons.architecture,
                      title: "Calcul de Structure",
                      description: "Dimensionnement béton armé, charpente métallique et audit de stabilité.",
                    ),
                    SizedBox(height: 40),
                    _ServiceCard(
                      icon: Icons.school,
                      title: "Formation",
                      description: "Programmes certifiants sur les Eurocodes et logiciels (Graitec, Revit).",
                    ),
                  ],
                );
              } else {
                return const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _ServiceCard(icon: Icons.layers, title: "BIM & Modélisation", description: "Conception de maquettes numériques 3D et coordination technique.")),
                    SizedBox(width: 32),
                    Expanded(child: _ServiceCard(icon: Icons.architecture, title: "Calcul de Structure", description: "Dimensionnement béton armé, charpente métallique et audit de stabilité.")),
                    SizedBox(width: 32),
                    Expanded(child: _ServiceCard(icon: Icons.school, title: "Formation", description: "Programmes certifiants sur les Eurocodes et logiciels (Graitec, Revit).")),
                  ],
                );
              }
            },
          ),
        ],
      ),
    );
  }
}

class _ServiceCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const _ServiceCard({required this.icon, required this.title, required this.description});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.secondary.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 48, color: Theme.of(context).colorScheme.secondary),
        ),
        const SizedBox(height: 24),
        Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
        const SizedBox(height: 12),
        Text(description, style: TextStyle(color: Colors.grey[600], height: 1.5), textAlign: TextAlign.center),
      ],
    );
  }
}
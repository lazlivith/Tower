import 'package:flutter/material.dart';
import '../../widgets/common/common_banner.dart';
import '../../widgets/common/footer.dart';
import '../../widgets/common/nav_bar.dart'; // Import NavBar
import '../../widgets/home/testimonials_section.dart';
import 'service_detail_view.dart';

class ServicesView extends StatelessWidget {
  const ServicesView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const NavBar(), // Utilisation de NavBar
      endDrawer: const Drawer(), // Placeholder pour le drawer mobile (à implémenter ou réutiliser _MobileDrawer)
      body: SingleChildScrollView(
        child: Column(
          children: [
            const CommonBanner(title: "NOS EXPERTISES", subtitle: "Des solutions techniques pour chaque étape de votre projet"),
            
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 60, horizontal: 20),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isMobile = constraints.maxWidth < 800;
                  return Wrap(
                    spacing: 30,
                    runSpacing: 30,
                    alignment: WrapAlignment.center,
                    children: [
                      _ServiceDetailCard(
                        title: "Études Structurelles",
                        icon: Icons.foundation,
                        description: "Calculs de structure béton armé, métal et bois selon les Eurocodes. Optimisation des matériaux et garantie de la stabilité de l'ouvrage.",
                        isMobile: isMobile,
                      ),
                      _ServiceDetailCard(
                        title: "Modélisation BIM",
                        icon: Icons.view_in_ar,
                        description: "Création de maquettes numériques 3D (Revit) pour une meilleure collaboration, détection des conflits et gestion du cycle de vie du bâtiment.",
                        isMobile: isMobile,
                      ),
                      _ServiceDetailCard(
                        title: "Diagnostic & Audit",
                        icon: Icons.analytics,
                        description: "Inspection de structures existantes, analyse de pathologies (fissures, corrosion) et préconisations de renforcement ou de réparation.",
                        isMobile: isMobile,
                      ),
                      _ServiceDetailCard(
                        title: "Maîtrise d'Oeuvre",
                        icon: Icons.construction,
                        description: "Suivi technique de chantier, visa des plans d'exécution et assistance aux opérations de réception pour garantir la conformité.",
                        isMobile: isMobile,
                      ),
                      _ServiceDetailCard(
                        title: "Génie Civil",
                        icon: Icons.engineering,
                        description: "Conception d'ouvrages d'art, fondations spéciales, murs de soutènement et infrastructures de transport.",
                        isMobile: isMobile,
                      ),
                      _ServiceDetailCard(
                        title: "Conseil & Formation",
                        icon: Icons.school,
                        description: "Accompagnement technique des équipes et formations spécialisées sur les logiciels de calcul et la réglementation.",
                        isMobile: isMobile,
                      ),
                    ],
                  );
                },
              ),
            ),
            const TestimonialsSection(),
            const Footer(),
          ],
        ),
      ),
    );
  }
}

class _ServiceDetailCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final String description;
  final bool isMobile;

  const _ServiceDetailCard({required this.title, required this.icon, required this.description, required this.isMobile});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ServiceDetailView(
              title: title,
              icon: icon,
              description: description,
            ),
          ),
        );
      },
      child: Container(
        width: isMobile ? double.infinity : 350,
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15, offset: const Offset(0, 5))],
          border: Border.all(color: Colors.grey.shade100),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: const Color(0xFFFFC107).withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, size: 32, color: const Color(0xFFFFC107)),
            ),
            const SizedBox(height: 24),
            Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Text(description, style: const TextStyle(fontSize: 15, color: Colors.black54, height: 1.6)),
          ],
        ),
      ),
    );
  }
}
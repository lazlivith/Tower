import 'package:flutter/material.dart';
import '../../widgets/common/common_banner.dart';
import '../../widgets/common/footer.dart';
import '../../widgets/common/nav_bar.dart';
import '../../widgets/common/mobile_drawer.dart';

class AboutView extends StatelessWidget {
  const AboutView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const NavBar(),
      endDrawer: const MobileDrawer(),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const CommonBanner(
              title: "NOTRE HISTOIRE",
              subtitle: "L'ingénierie est notre passion, l'excellence notre mission",
            ),
            _buildHistorySection(),
            _buildValuesSection(),
            _buildTeamSection(),
            const Footer(),
          ],
        ),
      ),
    );
  }

  Widget _buildHistorySection() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 80),
      child: LayoutBuilder(
        builder: (context, constraints) {
          bool isMobile = constraints.maxWidth < 800;
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1000),
              child: isMobile
                  ? Column(children: _historyContent())
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 2, child: _historyContent()[0]),
                        const SizedBox(width: 50),
                        Expanded(flex: 3, child: _historyContent()[1]),
                      ],
                    ),
            ),
          );
        },
      ),
    );
  }

  List<Widget> _historyContent() {
    return [
      Image.asset('assets/photoB.jpg', height: 400, fit: BoxFit.cover),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Text(
            "Depuis 2005, Tower Structure repousse les limites de l'ingénierie structurelle. Fondée par des passionnés de construction, notre mission a toujours été de transformer des visions architecturales audacieuses en réalités solides et durables.",
            style: TextStyle(fontSize: 18, height: 1.7, color: Colors.black87),
          ),
          SizedBox(height: 20),
          Text(
            "Nous avons commencé comme un petit bureau d'études à Paris, et grâce à notre engagement envers la qualité et l'innovation, nous sommes devenus un partenaire de confiance pour les plus grands noms du BTP en France et en Europe. L'adoption précoce du BIM a été un tournant, nous permettant d'offrir une précision et une collaboration inégalées.",
            style: TextStyle(fontSize: 16, height: 1.6, color: Colors.grey),
          ),
        ],
      )
    ];
  }

  Widget _buildValuesSection() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 80, horizontal: 20),
      width: double.infinity,
      child: Column(
        children: [
          const Text("NOS VALEURS", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          const Text("Ce qui nous guide au quotidien.", style: TextStyle(color: Colors.grey, fontSize: 16)),
          const SizedBox(height: 50),
          Wrap(
            spacing: 30,
            runSpacing: 30,
            alignment: WrapAlignment.center,
            children: const [
              _ValueCard(title: "Innovation", icon: Icons.lightbulb_outline, description: "Toujours à la pointe de la technologie."),
              _ValueCard(title: "Intégrité", icon: Icons.verified_user_outlined, description: "Transparence et honnêteté dans nos relations."),
              _ValueCard(title: "Excellence", icon: Icons.star_outline, description: "La qualité sans compromis."),
              _ValueCard(title: "Durabilité", icon: Icons.eco_outlined, description: "Construire pour demain, en respectant l'environnement."),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTeamSection() {
    return Container(
      width: double.infinity,
      color: Colors.grey[100],
      padding: const EdgeInsets.symmetric(vertical: 80, horizontal: 20),
      child: Column(
        children: [
          const Text("NOTRE ÉQUIPE", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          const Text("Des experts dédiés à la réussite de vos projets.", style: TextStyle(color: Colors.grey, fontSize: 16)),
          const SizedBox(height: 50),
          Wrap(
            spacing: 30,
            runSpacing: 30,
            alignment: WrapAlignment.center,
            children: const [
              _TeamMemberCard(
                name: "Alice Martin",
                role: "Directrice Technique",
                imageUrl: "assets/imageD.jpg",
              ),
              _TeamMemberCard(
                name: "Marc Dubois",
                role: "Chef de Projet BIM",
                imageUrl: "assets/OIP (2).webp",
              ),
              _TeamMemberCard(
                name: "Sophie Bernard",
                role: "Ingénieur Structure Senior",
                imageUrl: "assets/simple.avif",
              ),
            ],
          )
        ],
      ),
    );
  }
}

class _ValueCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final String description;

  const _ValueCard({required this.title, required this.icon, required this.description});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 250,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Column(
        children: [
          Icon(icon, size: 40, color: const Color(0xFFFFC107)),
          const SizedBox(height: 16),
          Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(description, textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }
}

class _TeamMemberCard extends StatelessWidget {
  final String name;
  final String role;
  final String imageUrl;

  const _TeamMemberCard({required this.name, required this.role, required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 300,
      child: Column(
        children: [
          CircleAvatar(
            radius: 80,
            backgroundImage: AssetImage(imageUrl),
          ),
          const SizedBox(height: 20),
          Text(name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(role, style: const TextStyle(color: Color(0xFFFFC107), fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
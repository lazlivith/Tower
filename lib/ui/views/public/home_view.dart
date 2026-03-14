import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../widgets/common/footer.dart';
import '../../widgets/common/nav_bar.dart';
import '../../widgets/home/testimonials_section.dart';
import '../../widgets/common/mobile_drawer.dart';
import 'formation_view.dart'; // Pour réutiliser les widgets de formation si possible, ou créer une section dédiée
import 'portfolio_view.dart'; // Idem pour portfolio

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const NavBar(), // Utilisation de la nouvelle NavBar
      endDrawer: const MobileDrawer(), // Ajout du menu mobile
      body: SingleChildScrollView(
        child: Column(
          children: [
            // 1. HERO SECTION (Main Banner)
            _buildHeroSection(context),

            // 2. STATS BAR (The Yellow Bar)
            _buildStatsBar(),

            // 3. ABOUT SECTION (Content in Z-shape)
            _buildAboutSection(context),

            // 4. SERVICES GRID (Specialized Expertise)
            _buildServicesSection(context),

            // 5. PORTFOLIO PREVIEW
            _buildPortfolioPreview(context),

            // 6. FORMATIONS PREVIEW
            _buildFormationsPreview(context),

            // 7. TEMOIGNAGES
            const TestimonialsSection(),

            // 8. CALL TO ACTION (Yellow Box)
            _buildCTASection(),

            // 9. FOOTER
            const Footer(),
          ],
        ),
      ),
    );
  }

  // --- WIDGETS DE CONSTRUCTION ---

  Widget _buildHeroSection(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 900;

    return Container(
      height: 600,
      width: double.infinity,
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/Tower.jpg'),
          fit: BoxFit.cover,
          colorFilter: ColorFilter.mode(Colors.black45, BlendMode.darken),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: isMobile ? 20 : 80),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "WE BUILD YOUR FUTURE",
              style: TextStyle(
                color: Color(0xFFFFC107),
                fontSize: 18,
                fontWeight: FontWeight.bold,
                letterSpacing: 4,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              "Expertise Technique\n& Structures Durables",
              style: TextStyle(
                color: Colors.white,
                fontSize: 40, // Taille réduite par défaut, ajustée si besoin
                fontWeight: FontWeight.w900,
                height: 1.1,
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () => Navigator.pushNamed(context, '/contact'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFFC107),
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 25),
                shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
              ),
              child: const Text("GET A FREE QUOTE", style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsBar() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 600;
        
        return Container(
          color: const Color(0xFFFFC107),
          padding: const EdgeInsets.symmetric(vertical: 40),
          child: isMobile 
            ? Column(
                children: [
                  Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [_statTile("6", "ANS EXP."), _statTile("22", "PROJECTS")]),
                  const SizedBox(height: 20),
                  Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [_statTile("14", "EXPERTS"), _statTile("99%", "SATISFACTION")]),
                ],
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _statTile("6", "ANS EXP."),
                  _statTile("22", "PROJECTS DONE"),
                  _statTile("14", "PROFESSIONALS"),
                  _statTile("99%", "SATISFACTION"),
                ],
              ),
        );
      }
    );
  }

  Widget _statTile(String val, String label) {
    return Column(
      children: [
        Text(val, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w900)),
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1)),
      ],
    );
  }

  Widget _buildAboutSection(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 900;
        final horizontalPadding = isMobile ? 20.0 : 80.0;

        // Contenu de l'image (extrait pour réutilisation)
        Widget imageStack = Stack(
          clipBehavior: Clip.none, // Important pour que le badge dépasse
          children: [
            Container(
              height: 400,
              width: isMobile ? constraints.maxWidth : 450, // Utilise toute la largeur dispo sur mobile
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                image: const DecorationImage(
                  image: AssetImage('assets/R.jpg'),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            Positioned(
              bottom: -20,
              right: isMobile ? 10 : 20, // Ajustement marge mobile
              child: Container(
                padding: const EdgeInsets.all(24),
                color: const Color(0xFFFFC107),
                child: const Text(
                  "25+ Years\nof Quality",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
              ),
            )
          ],
        );

        // Contenu texte (extrait)
        Widget textContent = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("ABOUT OUR COMPANY", style: TextStyle(color: Color(0xFFFFC107), fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Text(
              "L'Excellence dans chaque détail structurel",
              style: TextStyle(fontSize: isMobile ? 32 : 40, fontWeight: FontWeight.w900, height: 1.2),
            ),
            const SizedBox(height: 24),
            const Text(
              "Tower Structure est un bureau d'études leader spécialisé dans la conception technique de structures complexes. Nous accompagnons nos clients du diagnostic initial jusqu'à la modélisation BIM finale.",
              style: TextStyle(fontSize: 16, color: Colors.grey, height: 1.6),
            ),
            const SizedBox(height: 32),
            OutlinedButton(
              onPressed: () => Navigator.pushNamed(context, '/about'),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.black, width: 2),
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
                shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
              ),
              child: const Text("LEARN MORE", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
            ),
          ],
        );

        return Padding(
          padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 100),
          child: isMobile
              ? Column(
                  children: [
                    imageStack,
                    const SizedBox(height: 60),
                    textContent,
                  ],
                )
              : Row(
                  children: [
                    Expanded(child: imageStack),
                    const SizedBox(width: 100),
                    Expanded(child: textContent),
                  ],
                ),
        );
      },
    );
  }

  Widget _buildServicesSection(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 900;

    return Container(
      color: Colors.black,
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 20 : 80, vertical: 100),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text("OUR SERVICES", style: TextStyle(color: Colors.white, fontSize: 40, fontWeight: FontWeight.w900)),
              Text("VIEW ALL SERVICES", style: TextStyle(color: Color(0xFFFFC107), fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 60),
          isMobile
              ? Column(
                  children: [
                    _serviceCard("Construction Management", Icons.architecture),
                    const SizedBox(height: 20),
                    _serviceCard("Structural Engineering", Icons.foundation),
                    const SizedBox(height: 20),
                    _serviceCard("BIM Modeling", Icons.view_in_ar),
                  ],
                )
              : Row(
                  children: [
                    _serviceCard("Construction Management", Icons.architecture),
                    const SizedBox(width: 20),
                    _serviceCard("Structural Engineering", Icons.foundation),
                    const SizedBox(width: 20),
                    _serviceCard("BIM Modeling", Icons.view_in_ar),
                  ],
                ),
        ],
      ),
    );
  }

  Widget _serviceCard(String title, IconData icon) {
    return Expanded(
      flex: 1, // Important pour que Expanded fonctionne dans Row/Column
      child: Container(
        height: 250,
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.white24),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: const Color(0xFFFFC107), size: 48),
            const SizedBox(height: 24),
            Text(title, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            const Text("Solutions techniques sur mesure pour projets complexes.", 
              style: TextStyle(color: Colors.grey, fontSize: 14)),
          ],
        ),
      ),
    );
  }

  Widget _buildPortfolioPreview(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 80),
      child: Column(
        children: [
          const Text("NOS DERNIÈRES RÉALISATIONS", style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
          const SizedBox(height: 40),
          // Ici, idéalement, on afficherait une version simplifiée de la grille du portfolio
          // Pour l'instant, un bouton vers la page complète
          OutlinedButton(
            onPressed: () => Navigator.pushNamed(context, '/portfolio'),
            style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20)),
            child: const Text("VOIR TOUT LE PORTFOLIO", style: TextStyle(color: Colors.black)),
          ),
        ],
      ),
    );
  }

  Widget _buildFormationsPreview(BuildContext context) {
    return Container(
      color: Colors.grey[100],
      padding: const EdgeInsets.symmetric(vertical: 80),
      width: double.infinity,
      child: Column(
        children: [
          const Text("MONTEZ EN COMPÉTENCE", style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          const Text("Découvrez nos formations spécialisées pour ingénieurs", style: TextStyle(fontSize: 16, color: Colors.grey)),
          const SizedBox(height: 40),
          // Ici aussi, un aperçu des formations serait idéal
          ElevatedButton(
            onPressed: () => Navigator.pushNamed(context, '/formations'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.black,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
            ),
            child: const Text("DÉCOUVRIR NOS FORMATIONS"),
          ),
        ],
      ),
    );
  }

  Widget _buildCTASection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 80),
      child: Center(
        child: Container(
          width: 1000,
          padding: const EdgeInsets.all(60),
          color: const Color(0xFFFFC107),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  "Prêt à démarrer votre projet avec nous ?",
                  style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900),
                ),
              ),
              ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 25),
                  shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
                ),
                child: const Text("CONTACT US NOW"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
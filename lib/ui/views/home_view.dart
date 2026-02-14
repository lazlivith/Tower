import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../widgets/footer.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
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

          // 5. CALL TO ACTION (Yellow Box)
          _buildCTASection(),

          // 6. FOOTER
          const Footer(),
        ],
      ),
    );
  }

  // --- WIDGETS DE CONSTRUCTION ---

  Widget _buildHeroSection(BuildContext context) {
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
        padding: const EdgeInsets.symmetric(horizontal: 80),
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
              "Expertise Technique\net Structures Durables",
              style: TextStyle(
                color: Colors.white,
                fontSize: 64,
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
    return Container(
      color: const Color(0xFFFFC107),
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _statTile("25", "YEARS EXP."),
          _statTile("384", "PROJECTS DONE"),
          _statTile("150", "PROFESSIONALS"),
          _statTile("100%", "SATISFACTION"),
        ],
      ),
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
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 80, vertical: 100),
      child: Row(
        children: [
          Expanded(
            child: Stack(
              children: [
                Container(
                  height: 400,
                  width: 450,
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
                  right: 20,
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
            ),
          ),
          const SizedBox(width: 100),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("ABOUT OUR COMPANY", style: TextStyle(color: Color(0xFFFFC107), fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                const Text(
                  "L'Excellence dans chaque détail structurel",
                  style: TextStyle(fontSize: 40, fontWeight: FontWeight.w900, height: 1.2),
                ),
                const SizedBox(height: 24),
                const Text(
                  "Tower Structure est un bureau d'études leader spécialisé dans la conception technique de structures complexes. Nous accompagnons nos clients du diagnostic initial jusqu'à la modélisation BIM finale.",
                  style: TextStyle(fontSize: 16, color: Colors.grey, height: 1.6),
                ),
                const SizedBox(height: 32),
                OutlinedButton(
                  onPressed: () {},
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.black, width: 2),
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
                    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
                  ),
                  child: const Text("LEARN MORE", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServicesSection(BuildContext context) {
    return Container(
      color: Colors.black,
      padding: const EdgeInsets.symmetric(horizontal: 80, vertical: 100),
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
          Row(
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
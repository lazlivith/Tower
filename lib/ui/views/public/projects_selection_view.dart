import 'package:flutter/material.dart';
import '../../widgets/common/common_banner.dart';
import '../../widgets/common/footer.dart';
import '../../widgets/common/nav_bar.dart';
import '../../widgets/common/mobile_drawer.dart';
import 'portfolio_view.dart'; // On réutilise PortfolioView en lui passant un filtre

class ProjectsSelectionView extends StatelessWidget {
  const ProjectsSelectionView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const NavBar(),
      endDrawer: const MobileDrawer(),
      body: Column(
        children: [
          const CommonBanner(title: "NOS PROJETS", subtitle: "Découvrez notre expertise sur le terrain"),
          Expanded(
            child: Row(
              children: [
                _buildSelectionCard(
                  context,
                  title: "PROJETS RÉALISÉS",
                  image: "assets/Tower.jpg", // Remplacez par une image appropriée
                  onTap: () {
                    // Navigation vers PortfolioView avec un argument pour filtrer
                    // Note: Il faudra adapter PortfolioView pour accepter ce filtre initial
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const PortfolioView(initialFilter: 'realises')),
                    );
                  },
                ),
                _buildSelectionCard(
                  context,
                  title: "PROJETS EN COURS",
                  image: "assets/BIM.jpeg", // Remplacez par une image appropriée
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const PortfolioView(initialFilter: 'en_cours')),
                    );
                  },
                ),
              ],
            ),
          ),
          const Footer(),
        ],
      ),
    );
  }

  Widget _buildSelectionCard(BuildContext context, {required String title, required String image, required VoidCallback onTap}) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            image: DecorationImage(
              image: AssetImage(image),
              fit: BoxFit.cover,
              colorFilter: ColorFilter.mode(Colors.black.withOpacity(0.6), BlendMode.darken),
            ),
          ),
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
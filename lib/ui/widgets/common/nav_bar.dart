import 'package:flutter/material.dart';

class NavBar extends StatelessWidget implements PreferredSizeWidget {
  const NavBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(80);

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 900;
    final currentRoute = ModalRoute.of(context)?.settings.name;

    return Container(
      color: Colors.black,
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 20 : 40),
      child: Row(
        children: [
          // Logo / Titre
          InkWell(
            onTap: () => Navigator.pushNamed(context, '/'),
            child: Text(
              "TOWER STRUCTURE",
              style: TextStyle(
                color: Colors.white,
                fontSize: isMobile ? 20 : 24,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
              ),
            ),
          ),
          const Spacer(),
          
          // Liens de navigation (Desktop)
          // Pour le mobile, on pourrait utiliser un Drawer, mais ici on garde simple pour l'instant
          if (!isMobile) ...[
            _NavBarItem(title: "ACCUEIL", route: '/', currentRoute: currentRoute),
            _NavBarItem(title: "SERVICES", route: '/services', currentRoute: currentRoute),
            _NavBarItem(title: "PORTFOLIO", route: '/portfolio', currentRoute: currentRoute),
            _NavBarItem(title: "PROJETS", route: '/projets', currentRoute: currentRoute),
            _NavBarItem(title: "BLOG", route: '/publications', currentRoute: currentRoute),
            _NavBarItem(title: "A PROPOS", route: '/about', currentRoute: currentRoute),
            _NavBarItem(title: "CONTACT", route: '/contact', currentRoute: currentRoute),
            const SizedBox(width: 24),
            // Bouton Connexion Desktop
            ElevatedButton(
              onPressed: () => Navigator.pushNamed(context, '/dashboard'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFFC107),
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                textStyle: const TextStyle(fontWeight: FontWeight.bold),
              ),
              child: const Text("SE CONNECTER"),
            ),
          ] else ...[
            // Menu Mobile (Hamburger)
            IconButton(
              icon: const Icon(Icons.menu, color: Colors.white),
              onPressed: () {
                Scaffold.of(context).openEndDrawer();
              },
            ),
          ],
        ],
      ),
    );
  }
}

class _NavBarItem extends StatelessWidget {
  final String title;
  final String route;
  final String? currentRoute;

  const _NavBarItem({required this.title, required this.route, this.currentRoute});

  @override
  Widget build(BuildContext context) {
    final isActive = currentRoute == route;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: TextButton(
        onPressed: () => Navigator.pushNamed(context, route),
        child: Text(
          title,
          style: TextStyle(color: isActive ? const Color(0xFFFFC107) : Colors.white, fontWeight: isActive ? FontWeight.bold : FontWeight.w600),
        ),
      ),
    );
  }
}
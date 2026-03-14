import 'package:flutter/material.dart';

class MobileDrawer extends StatelessWidget {
  const MobileDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.black,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(color: Color(0xFFFFC107)),
            child: Center(
              child: Text(
                "TOWER STRUCTURE",
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          _drawerItem(context, "ACCUEIL", '/'),
          _drawerItem(context, "SERVICES", '/services'),
          _drawerItem(context, "PORTFOLIO", '/portfolio'),
          _drawerItem(context, "PROJETS", '/projets'),
          _drawerItem(context, "BLOG", '/publications'),
          _drawerItem(context, "A PROPOS", '/about'),
          _drawerItem(context, "CONTACT", '/contact'),
          const Divider(color: Colors.white24),
          _drawerItem(context, "SE CONNECTER", '/dashboard', isButton: true),
        ],
      ),
    );
  }

  Widget _drawerItem(BuildContext context, String title, String route, {bool isButton = false}) {
    return ListTile(
      title: Text(
        title,
        style: TextStyle(
          color: isButton ? const Color(0xFFFFC107) : Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
      onTap: () {
        Navigator.pop(context); // Ferme le drawer
        Navigator.pushNamed(context, route);
      },
    );
  }
}
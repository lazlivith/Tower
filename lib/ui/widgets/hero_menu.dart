import 'package:flutter/material.dart';

class HeroMenu extends StatelessWidget implements PreferredSizeWidget {
  final String currentRoute;
  const HeroMenu({super.key, required this.currentRoute});

  @override
  Widget build(BuildContext context) {
    final menuItems = [
      _MenuItem('Accueil', '/', Icons.home),
      _MenuItem('Services', '/services', Icons.build),
      _MenuItem('Portfolio', '/portfolio', Icons.folder),
      _MenuItem('Formations', '/formations', Icons.school),
      _MenuItem('À propos', '/about', Icons.info_outline),
      _MenuItem('Contact', '/contact', Icons.contact_mail),
    ];
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      automaticallyImplyLeading: false,
      title: Row(
        children: [
          const Text('TowerStructure', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          const Spacer(),
          ...menuItems.map((item) => _buildMenuButton(context, item)).toList(),
        ],
      ),
    );
  }

  Widget _buildMenuButton(BuildContext context, _MenuItem item) {
    final isSelected = ModalRoute.of(context)?.settings.name == item.route || currentRoute == item.route;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: TextButton.icon(
        onPressed: isSelected
            ? null
            : () {
                Navigator.of(context).pushNamed(item.route);
              },
        icon: Icon(item.icon, color: isSelected ? Colors.orange : Colors.white, size: 20),
        label: Text(
          item.label,
          style: TextStyle(
            color: isSelected ? Colors.orange : Colors.white,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        style: TextButton.styleFrom(
          foregroundColor: Colors.white,
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(56);
}

class _MenuItem {
  final String label;
  final String route;
  final IconData icon;
  _MenuItem(this.label, this.route, this.icon);
}

import 'package:flutter/material.dart';

class Footer extends StatelessWidget {
  const Footer({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: Colors.black,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isMobile = constraints.maxWidth < 600;
          return Padding(
            padding: EdgeInsets.symmetric(vertical: 40, horizontal: isMobile ? 20 : 40),
            child: Column(
              children: [
                Text(
                  "© 2026 Tower Structure. Tous droits réservés.",
                  style: TextStyle(color: Colors.white70, fontSize: isMobile ? 14 : 16),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  "Contact : contact@towerstructure.fr",
                  style: TextStyle(color: Colors.white38, fontSize: isMobile ? 12 : 14),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../widgets/common_banner.dart'; // Assurez-vous que le chemin est correct

class AboutView extends StatelessWidget {
  const AboutView({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. BANNIÈRE STYLE FIGMA (Centralisée)
          const CommonBanner(
            title: "About Us",
            subtitle: "Innovation, rigueur technique et écoute client",
            imageUrl: "https://images.unsplash.com/photo-1497366216548-37526070297c?auto=format&fit=crop&w=1200&q=80",
          ),

          // 2. PHILOSOPHIE
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 60, vertical: 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: const [
                Text(
                  "Notre philosophie : garantir la sécurité, la durabilité et l’optimisation des ouvrages, tout en respectant les délais et les budgets. TowerStructure s’appuie sur l’innovation, la rigueur technique et l’écoute client pour proposer des solutions sur-mesure.",
                  style: TextStyle(fontSize: 18, color: Colors.black87, height: 1.5),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),

          // 3. SECTION ONLY THE BEST
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 60, vertical: 24),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Bloc texte
                Expanded(
                  flex: 2,
                  child: Container(
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 15,
                          offset: const Offset(0, 8),
                        )
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text('Only the Best', 
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22, color: Colors.black)),
                        SizedBox(height: 24),
                        _BestItem(
                            title: 'Eco-Friendly Construction',
                            description: 'Nous privilégions des solutions respectueuses de l’environnement et des matériaux durables.'),
                        SizedBox(height: 20),
                        _BestItem(
                            title: 'Time-Relevant Technology',
                            description: 'Utilisation des dernières technologies de modélisation BIM et de calcul de structure.'),
                        SizedBox(height: 20),
                        _BestItem(
                            title: 'High Quality Management',
                            description: 'Suivi rigoureux, du diagnostic à la livraison, pour garantir qualité et sécurité.'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 40),
                // Image à droite
                Expanded(
                  flex: 3,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.network(
                      'https://images.unsplash.com/photo-1464983953574-0892a716854b?auto=format&fit=crop&w=800&q=80',
                      height: 350,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // 4. CHIFFRES CLÉS (STATISTIQUES)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 60, vertical: 40),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                _StatBox(label: 'YEARS EXPERIENCE', value: '12', color: Color(0xFFFFC107)),
                SizedBox(width: 4),
                _StatBox(label: 'COMPLETED PROJECTS', value: '250', color: Colors.black),
                SizedBox(width: 4),
                _StatBox(label: 'PARTNERS', value: '24', color: Color(0xFFFFC107)),
                SizedBox(width: 4),
                _StatBox(label: 'AWARDS WON', value: '18', color: Colors.black),
              ],
            ),
          ),

          // 5. CITATION
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 100, vertical: 40),
            child: Text(
              '“Notre mission : concevoir des ouvrages sûrs, performants et durables, en plaçant l’humain et l’innovation au cœur de chaque projet.”',
              style: TextStyle(fontSize: 24, fontStyle: FontStyle.italic, color: Colors.black54, height: 1.4),
              textAlign: TextAlign.center,
            ),
          ),

          // 6. SECTION CONTACT (FOOTER DE PAGE)
          Container(
            color: const Color(0xFFFFC107),
            padding: const EdgeInsets.symmetric(horizontal: 60, vertical: 60),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Formulaire simplifié
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Contact Us", 
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 32)),
                      const SizedBox(height: 30),
                      Row(
                        children: [
                          Expanded(child: _buildTextField('Name')),
                          const SizedBox(width: 20),
                          Expanded(child: _buildTextField('Email')),
                        ],
                      ),
                      const SizedBox(height: 20),
                      _buildTextField('Message', maxLines: 4),
                      const SizedBox(height: 30),
                      ElevatedButton(
                        onPressed: () {},
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.black,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
                          textStyle: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        child: const Text('SEND MESSAGE'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 60),
                // Infos contact
                Expanded(
                  flex: 1,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 60),
                      const Text('contact@towerstructure.com', 
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 15),
                      const Text('123, Avenue du Bâtiment, Paris', 
                        style: TextStyle(fontSize: 16)),
                      const SizedBox(height: 15),
                      Row(
                        children: const [
                          Icon(Icons.phone, size: 20),
                          SizedBox(width: 10),
                          Text('+33 1 23 45 67 89', style: TextStyle(fontSize: 16)),
                        ],
                      ),
                      const SizedBox(height: 30),
                      Row(
                        children: const [
                          Icon(Icons.facebook, size: 28),
                          SizedBox(width: 20),
                          FaIcon(FontAwesomeIcons.twitter, size: 24),
                          SizedBox(width: 20),
                          FaIcon(FontAwesomeIcons.linkedin, size: 24),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Helper pour les champs de texte
  Widget _buildTextField(String label, {int maxLines = 1}) {
    return TextField(
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        fillColor: Colors.white,
        filled: true,
        border: const OutlineInputBorder(borderSide: BorderSide.none),
      ),
    );
  }
}

// Widgets de support privés
class _BestItem extends StatelessWidget {
  final String title;
  final String description;
  const _BestItem({required this.title, required this.description});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.double_arrow, color: Color(0xFFFFC107), size: 24),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 4),
              Text(description, style: const TextStyle(fontSize: 14, color: Colors.black87)),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatBox extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _StatBox({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        height: 100,
        color: color,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(value, 
              style: TextStyle(
                fontWeight: FontWeight.bold, 
                fontSize: 32, 
                color: color == Colors.black ? Colors.white : Colors.black
              )),
            const SizedBox(height: 4),
            Text(label, 
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.bold, 
                fontSize: 11, 
                color: color == Colors.black ? Colors.white70 : Colors.black54
              )),
          ],
        ),
      ),
    );
  }
}
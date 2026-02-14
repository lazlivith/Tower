import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../widgets/common_banner.dart'; // Assurez-vous que le chemin est correct

class ServicesView extends StatelessWidget {
  const ServicesView({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. BANNIÈRE PRINCIPALE
          const CommonBanner(
            title: "Our Services",
            subtitle: "Expertise technique et solutions structurelles sur-mesure",
            imageUrl: "https://images.unsplash.com/photo-1504307651254-35680f356dfd?auto=format&fit=crop&w=1200&q=80",
          ),

          // 2. SECTION DEVIS RAPIDE (Get a Quote)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 60, vertical: 40),
            child: Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  )
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Expanded(
                    child: Text(
                      'Get a Quote For Your Project',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 26),
                    ),
                  ),
                  OutlinedButton(
                    onPressed: () {},
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.black,
                      side: const BorderSide(color: Colors.black, width: 2),
                      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
                    ),
                    child: const Text('FREE ESTIMATE', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
          ),

          // 3. SECTIONS DE SERVICES DÉTAILLÉES
          _ServiceSection(
            title: 'Building Construction',
            description: 'Nous réalisons la construction de bâtiments résidentiels, tertiaires et industriels, avec une expertise particulière sur les structures béton, métal et bois.',
            points: const [
              'Calculs de structure béton armé',
              'Études de fondations et dallages',
              'Conception de plans d’exécution',
              'Optimisation structurelle',
              'Gestion de projet et suivi de chantier',
              'Respect des normes Eurocodes',
            ],
          ),
          
          _ServiceSection(
            title: 'Repairs & Installations',
            description: 'Nous intervenons sur la rénovation, la réhabilitation et la réparation d’ouvrages existants, ainsi que sur l’installation de solutions structurelles innovantes.',
            points: const [
              'Diagnostic structurel',
              'Renforcement de structures',
              'Réparation de fissures',
              'Mise aux normes',
              'Surélévation et extension',
              'Installation de systèmes anti-sismiques',
            ],
          ),

          _ServiceSection(
            title: 'Custom Design Projects',
            description: 'Notre bureau d’études vous accompagne dans la conception sur-mesure de vos projets, de l’avant-projet à la modélisation BIM.',
            points: const [
              'Conception de plans architecturaux',
              'Modélisation 3D et BIM',
              'Études de faisabilité',
              'Accompagnement permis de construire',
              'Optimisation des coûts',
              'Conseil technique personnalisé',
            ],
          ),

          // 4. LATEST PROJECTS (Galerie)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 60, vertical: 48),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Latest Projects', 
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 28)),
                const SizedBox(height: 32),
                Row(
                  children: const [
                    _LatestProjectCard(
                      imageUrl: 'https://images.unsplash.com/photo-1464983953574-0892a716854b?auto=format&fit=crop&w=400&q=80',
                      title: 'Résidence Tower A',
                      description: 'Construction d’un immeuble R+5, structure béton armé.',
                    ),
                    SizedBox(width: 24),
                    _LatestProjectCard(
                      imageUrl: 'https://images.unsplash.com/photo-1506744038136-46273834b3fb?auto=format&fit=crop&w=400&q=80',
                      title: 'Pont de la Paix',
                      description: 'Étude et réalisation d’un pont urbain, génie civil.',
                    ),
                    SizedBox(width: 24),
                    _LatestProjectCard(
                      imageUrl: 'https://images.unsplash.com/photo-1515378791036-0648a3ef77b2?auto=format&fit=crop&w=400&q=80',
                      title: 'Rénovation C',
                      description: 'Réhabilitation d’un bâtiment ancien, renforcement structurel.',
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                Center(
                  child: OutlinedButton(
                    onPressed: () {},
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.black,
                      side: const BorderSide(color: Colors.black),
                      padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 18),
                    ),
                    child: const Text('VIEW ALL PROJECTS'),
                  ),
                ),
              ],
            ),
          ),

          // 5. FOOTER DE CONTACT (Section Jaune)
          Container(
            color: const Color(0xFFFFC107),
            padding: const EdgeInsets.symmetric(horizontal: 60, vertical: 60),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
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
                          Expanded(child: _buildFooterField('Name')),
                          const SizedBox(width: 20),
                          Expanded(child: _buildFooterField('Email')),
                        ],
                      ),
                      const SizedBox(height: 20),
                      _buildFooterField('Message', maxLines: 4),
                      const SizedBox(height: 30),
                      ElevatedButton(
                        onPressed: () {},
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.black,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
                        ),
                        child: const Text('SEND MESSAGE', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 60),
                Expanded(
                  flex: 1,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 60),
                      const Text('contact@towerstructure.com', 
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 15),
                      const Text('123, Avenue du Bâtiment, Paris', style: TextStyle(fontSize: 16)),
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

  Widget _buildFooterField(String label, {int maxLines = 1}) {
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

// Sous-widgets privés
class _ServiceSection extends StatelessWidget {
  final String title;
  final String description;
  final List<String> points;

  const _ServiceSection({
    required this.title, 
    required this.description, 
    required this.points
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 60, vertical: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(width: 6, height: 32, color: const Color(0xFFFFC107)),
              const SizedBox(width: 16),
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 24)),
            ],
          ),
          const SizedBox(height: 16),
          Text(description, style: const TextStyle(fontSize: 16, color: Colors.black87, height: 1.5)),
          const SizedBox(height: 24),
          Wrap(
            spacing: 40,
            runSpacing: 12,
            children: points.map((point) => SizedBox(
              width: 300,
              child: Row(
                children: [
                  const Icon(Icons.check_circle, color: Color(0xFFFFC107), size: 20),
                  const SizedBox(width: 10),
                  Expanded(child: Text(point, style: const TextStyle(fontSize: 15))),
                ],
              ),
            )).toList(),
          ),
          const SizedBox(height: 32),
          Row(
            children: [
              ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 18),
                ),
                child: const Text('BUY A SERVICE'),
              ),
              const SizedBox(width: 16),
              TextButton(
                onPressed: () {},
                style: TextButton.styleFrom(foregroundColor: Colors.black),
                child: Row(
                  children: const [
                    Text('LEARN MORE', style: TextStyle(fontWeight: FontWeight.bold)),
                    SizedBox(width: 8),
                    Icon(Icons.arrow_forward, size: 18),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 64, thickness: 1),
        ],
      ),
    );
  }
}

class _LatestProjectCard extends StatelessWidget {
  final String imageUrl;
  final String title;
  final String description;

  const _LatestProjectCard({
    required this.imageUrl, 
    required this.title, 
    required this.description
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
              child: Image.network(imageUrl, height: 180, fit: BoxFit.cover),
            ),
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                  const SizedBox(height: 8),
                  Text(
                    description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 14, color: Colors.black54),
                  ),
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: () {},
                    style: TextButton.styleFrom(padding: EdgeInsets.zero),
                    child: const Text('VIEW DETAILS', style: TextStyle(color: Color(0xFFFFC107), fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';
import '../../data/models/projet_model.dart';
import '../../providers/portfolio_provider.dart';

class PortfolioScreen extends StatefulWidget {
  const PortfolioScreen({super.key});

  @override
  State<PortfolioScreen> createState() => _PortfolioScreenState();
}

class _PortfolioScreenState extends State<PortfolioScreen> {
  final provider = PortfolioProvider();
  String selectedCategory = 'Tous';

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          // 1. Section Bannière
          const _BannerSection(),

          // 2. Zone de Filtrage
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: ['Tous', 'Bâtiment', 'Génie Civil'].map((category) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: ChoiceChip(
                    label: Text(category),
                    selected: selectedCategory == category,
                    selectedColor: const Color(0xFFFFC107),
                    onSelected: (isSelected) {
                      if (isSelected) {
                        setState(() => selectedCategory = category);
                      }
                    },
                  ),
                );
              }).toList(),
            ),
          ),

          // 3. Grille de Projets
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32.0),
            child: FutureBuilder<List<Projet>>(
              future: provider.getProjets(category: selectedCategory),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 50),
                    child: Center(child: CircularProgressIndicator()),
                  );
                } else if (snapshot.hasData) {
                  final projets = snapshot.data!;
                  if (projets.isEmpty) {
                    return const Center(child: Text("Aucun projet trouvé."));
                  }
                  return GridView.builder(
                    shrinkWrap: true, // Important pour le SingleChildScrollView
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 32,
                      mainAxisSpacing: 32,
                      childAspectRatio: 0.8,
                    ),
                    itemCount: projets.length,
                    itemBuilder: (context, index) {
                      return _ProjectCard(projet: projets[index]);
                    },
                  );
                } else {
                  return const Center(child: Text("Erreur de chargement"));
                }
              },
            ),
          ),
          const SizedBox(height: 50),
        ],
      ),
    );
  }
}

class _BannerSection extends StatelessWidget {
  const _BannerSection();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        SizedBox(
          width: double.infinity,
          height: 300,
          child: Image.network(
            'assets/BIM.jpeg',
            fit: BoxFit.cover,
          ),
        ),
        Container(
          width: double.infinity,
          height: 300,
          color: Colors.black.withOpacity(0.5),
        ),
        Positioned(
          left: 60,
          bottom: 60,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 6,
                height: 80,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFC107),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 24),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'NOS PROJETS',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  SizedBox(
                    width: 500,
                    child: Text(
                      'Découvrez nos réalisations en ingénierie et structure à travers la France.',
                      style: TextStyle(color: Colors.white70, fontSize: 18),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ProjectCard extends StatefulWidget {
  final Projet projet;
  const _ProjectCard({required this.projet});

  @override
  State<_ProjectCard> createState() => _ProjectCardState();
}

class _ProjectCardState extends State<_ProjectCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: () {
          Navigator.of(context).pushNamed(
            '/project_detail',
            arguments: {'projet': widget.projet},
          );
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          transform: _isHovered ? (Matrix4.identity()..scale(1.02)) : Matrix4.identity(),
          child: Card(
            elevation: _isHovered ? 12 : 4,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Hero(
                    tag: 'projet_img_${widget.projet.id}',
                    child: Image.network(
                      'assets/simple.avif',
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => 
                        Container(color: Colors.grey, child: const Icon(Icons.image_not_supported)),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.projet.titre,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        widget.projet.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 14, color: Colors.black87),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.black,
                            side: const BorderSide(color: Colors.black87),
                          ),
                          onPressed: () {
                            Navigator.of(context).pushNamed(
                              '/project_detail',
                              arguments: {'projet': widget.projet},
                            );
                          },
                          child: const Text('VOIR LES DÉTAILS'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';
import '../../data/models/projet_model.dart';
import '../../providers/portfolio_provider.dart';

class ProjectDetailView extends StatefulWidget {
  final Projet projet;
  const ProjectDetailView({super.key, required this.projet});

  @override
  State<ProjectDetailView> createState() => _ProjectDetailViewState();
}

class _ProjectDetailViewState extends State<ProjectDetailView> {
  final _formKey = GlobalKey<FormState>();
  final PortfolioProvider _provider = PortfolioProvider();

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Demande de devis pour "${widget.projet.titre}" envoyée !')),
      );
      _formKey.currentState!.reset();
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildBanner(),
          _buildAboutSection(),
          _buildContactSection(),
          _buildRelatedProjects(),
        ],
      ),
    );
  }

  // --- Sous-widgets pour la clarté ---

  Widget _buildBanner() {
    return Stack(
      children: [
        SizedBox(
          width: double.infinity,
          height: 260,
          child: Image.asset('assets/photoB.jpg', fit: BoxFit.cover),
        ),
        Container(
          width: double.infinity,
          height: 260,
          color: Colors.black.withOpacity(0.55),
        ),
        Positioned(
          left: 60,
          top: 60,
          child: Row(
            children: [
              Container(width: 8, height: 60, decoration: BoxDecoration(color: const Color(0xFFFFC107), borderRadius: BorderRadius.circular(4))),
              const SizedBox(width: 24),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.projet.titre, style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Text('Catégorie : ${widget.projet.categorie}', style: const TextStyle(color: Colors.white70, fontSize: 16)),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAboutSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 60, vertical: 32),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("About this Project", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22)),
                const SizedBox(height: 18),
                Text(widget.projet.description, style: const TextStyle(fontSize: 16, color: Colors.black87)),
                const SizedBox(height: 24),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset('assets/OIP (2).webp', height: 220, width: double.infinity, fit: BoxFit.cover),
                ),
              ],
            ),
          ),
          const SizedBox(width: 32),
          Expanded(child: Placeholder(fallbackHeight: 200)), // Espace pour une image latérale
        ],
      ),
    );
  }

  Widget _buildContactSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 60, vertical: 32),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Demander un devis", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
                  const SizedBox(height: 16),
                  TextFormField(decoration: const InputDecoration(labelText: 'Nom', border: OutlineInputBorder())),
                  const SizedBox(height: 16),
                  ElevatedButton(onPressed: _submitForm, child: const Text('ENVOYER')),
                ],
              ),
            ),
          ),
          const SizedBox(width: 32),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(color: const Color(0xFFFFC107), borderRadius: BorderRadius.circular(12)),
              child: const Text("Contact Info\n\ncontact@towerstructure.com"),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRelatedProjects() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 60, vertical: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Related Projects", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22)),
          const SizedBox(height: 18),
          FutureBuilder<List<Projet>>(
            future: _provider.getProjets(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) return const CircularProgressIndicator();
              if (snapshot.hasData) {
                final projets = snapshot.data!.where((p) => p.id != widget.projet.id).take(3).toList();
                final assetImages = ['assets/R.jpg', 'assets/imageD.jpg', 'assets/photoB.jpg'];
                return Row(
                  children: projets.asMap().entries.map<Widget>((entry) {
                    final idx = entry.key;
                    final p = entry.value;
                    final img = idx < assetImages.length ? assetImages[idx] : 'assets/simple.avif';
                    return Expanded(
                      child: Card(child: Column(children: [Image.asset(img, height: 100), Text(p.titre)])),
                    );
                  }).toList(),
                );
              }
              return const SizedBox();
            },
          ),
        ],
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:tower_structure/data/services/quote_service.dart'; // À créer
import '../../widgets/common/common_banner.dart';
import '../../widgets/common/footer.dart';

class ServiceDetailView extends StatefulWidget {
  final String title;
  final IconData icon;
  final String description;

  const ServiceDetailView({
    super.key,
    required this.title,
    required this.icon,
    required this.description,
  });

  @override
  State<ServiceDetailView> createState() => _ServiceDetailViewState();
}

class _ServiceDetailViewState extends State<ServiceDetailView> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _detailsController = TextEditingController();
  bool _isLoading = false;
  // final _quoteService = QuoteService(); // Utiliser un service

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(widget.title),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            CommonBanner(title: widget.title.toUpperCase(), subtitle: "Nos Services"),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 60.0, horizontal: 24.0),
              child: Container(
                constraints: const BoxConstraints(maxWidth: 800),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(30),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFC107).withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(widget.icon, size: 80, color: const Color(0xFFFFC107)),
                    ),
                    const SizedBox(height: 40),
                    Text(
                      "À propos de ce service",
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      widget.description,
                      style: const TextStyle(fontSize: 18, height: 1.8, color: Colors.black87),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 60),
                    const Divider(),
                    const SizedBox(height: 60),
                    _buildProjectGallery(),
                    const SizedBox(height: 60),
                    const Divider(),
                    const SizedBox(height: 60),
                    _buildFaqSection(),
                    const SizedBox(height: 60),
                    const Divider(),
                    const SizedBox(height: 60),
                    _buildQuoteForm(),
                  ],
                ),
              ),
            ),
            const Footer(),
          ],
        ),
      ),
    );
  }

  Widget _buildProjectGallery() {
    // Images simulées pour la démo
    final List<String> images = [
      'https://images.unsplash.com/photo-1503387762-592deb58ef4e?auto=format&fit=crop&w=800&q=80',
      'https://images.unsplash.com/photo-1541888946425-d81bb19240f5?auto=format&fit=crop&w=800&q=80',
      'https://images.unsplash.com/photo-1486406146926-c627a92ad1ab?auto=format&fit=crop&w=800&q=80',
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Projets Réalisés", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        const SizedBox(height: 24),
        SizedBox(
          height: 200,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: images.length,
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.only(right: 16.0),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: CachedNetworkImage(
                    imageUrl: images[index],
                    width: 300,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(color: Colors.grey[200]),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }


  Widget _buildFaqSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Questions Fréquentes", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        const SizedBox(height: 30),
        _FaqItem(
          question: "Quels sont les délais pour ce type de prestation ?",
          answer: "Les délais varient selon la complexité du projet. Pour une étude standard, comptez entre 2 et 4 semaines.",
        ),
        _FaqItem(
          question: "Quels documents dois-je fournir ?",
          answer: "Nous aurons généralement besoin des plans architecturaux (DWG/PDF), du rapport de sol et du cahier des charges.",
        ),
        _FaqItem(
          question: "Intervenez-vous sur site ?",
          answer: "Oui, nos ingénieurs se déplacent pour les diagnostics et le suivi de chantier si nécessaire.",
        ),
      ],
    );
  }

  Widget _buildQuoteForm() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Demander un devis pour : ${widget.title}", style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text("Recevez une estimation gratuite sous 48h.", style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 32),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: "Votre Nom", border: OutlineInputBorder(), prefixIcon: Icon(Icons.person)),
              validator: (v) => v!.isEmpty ? "Requis" : null,
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _emailController,
              decoration: const InputDecoration(labelText: "Votre Email", border: OutlineInputBorder(), prefixIcon: Icon(Icons.email)),
              validator: (v) => v!.isEmpty || !v.contains('@') ? "Email valide requis" : null,
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _detailsController,
              maxLines: 4,
              decoration: const InputDecoration(labelText: "Détails du projet (Surface, Localisation...)", border: OutlineInputBorder(), prefixIcon: Icon(Icons.description)),
              validator: (v) => v!.isEmpty ? "Requis" : null,
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _submitQuote,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 20),
                ),
                child: _isLoading 
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Text("ENVOYER LA DEMANDE"),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submitQuote() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      await FirebaseFirestore.instance.collection('quotes').add({
        'service': widget.title,
        'name': _nameController.text,
        'email': _emailController.text,
        'details': _detailsController.text,
        'timestamp': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Demande envoyée avec succès !"), backgroundColor: Colors.green));
        _nameController.clear();
        _emailController.clear();
        _detailsController.clear();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Erreur: $e"), backgroundColor: Colors.red));
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }
}

class _FaqItem extends StatelessWidget {
  final String question;
  final String answer;
  const _FaqItem({required this.question, required this.answer});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(question, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 8),
          Text(answer, style: const TextStyle(color: Colors.black54, height: 1.5)),
        ],
      ),
    );
  }
}
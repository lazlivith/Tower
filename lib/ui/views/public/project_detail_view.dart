import 'package:flutter/material.dart';
import '../../../data/models/projet_model.dart'; // Correction du chemin et du nom
import 'package:cached_network_image/cached_network_image.dart';
import '../../../data/services/api_service.dart'; // Correction du chemin
import '../../widgets/common/common_banner.dart'; // Correction du chemin
import '../../widgets/common/footer.dart'; // Correction du chemin

class ProjectDetailView extends StatelessWidget {
  final int projectId;
  final ApiService _apiService = ApiService();

  ProjectDetailView({super.key, required this.projectId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text("Détail du projet"),
      ),
      body: FutureBuilder<Projet>( // Utilisez 'Projet' si votre modèle est en français
        future: _apiService.getProjectById(projectId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text("Erreur : ${snapshot.error}"));
          }
          if (!snapshot.hasData) {
            return const Center(child: Text("Projet non trouvé."));
          }

          final project = snapshot.data!;

          return SingleChildScrollView(
            child: Column(
              children: [
                CommonBanner(title: project.titre, subtitle: project.categorie), // français
                _buildProjectContent(context, project),
                const Footer(),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildProjectContent(BuildContext context, Projet project) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 900;
        final padding = EdgeInsets.symmetric(
          horizontal: isMobile ? 24.0 : 80.0,
          vertical: 60.0,
        );

        Widget content = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Hero(
                  tag: 'project-img-${project.id}',
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: CachedNetworkImage(
                      imageUrl: project.imageUrl,
                      width: double.infinity,
                      height: 400,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        height: 400,
                        color: Colors.grey[200],
                        child: const Center(child: CircularProgressIndicator()),
                      ),
                      errorWidget: (context, url, error) => Container(
                        height: 400,
                        color: Colors.grey[200],
                        child: const Icon(Icons.broken_image, size: 50, color: Colors.grey),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 16,
                  left: 16,
                  child: FloatingActionButton.small(
                    onPressed: () => Navigator.pop(context),
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black,
                    child: const Icon(Icons.arrow_back),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 40),
            Text(
              project.description,
              style: const TextStyle(fontSize: 16, height: 1.6, color: Colors.black87),
            ),
          ],
        );

        Widget detailsSidebar = Container(
          padding: const EdgeInsets.all(24),
          color: Colors.grey.shade100,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Détails du projet", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const Divider(height: 30),
              _buildDetailRow("Client", project.client ?? "Non spécifié"),
              _buildDetailRow("Catégorie", project.categorie),
              _buildDetailRow("Année", project.annee?.toString() ?? "Non spécifiée"),
            ],
          ),
        );

        if (isMobile) {
          return Padding(
            padding: padding,
            child: Column(
              children: [
                detailsSidebar,
                const SizedBox(height: 40),
                content,
              ],
            ),
          );
        }

        return Padding(
          padding: padding,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 3, child: content),
              const SizedBox(width: 60),
              Expanded(flex: 2, child: detailsSidebar),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Text("$label : ", style: const TextStyle(fontWeight: FontWeight.bold)),
          Expanded(child: Text(value, style: const TextStyle(color: Colors.black54))),
        ],
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../data/models/projet_model.dart';
import '../../providers/portfolio_provider.dart';
import '../widgets/common/common_banner.dart';
import '../widgets/common/footer.dart';
import '../views/public/project_detail_view.dart';

class PortfolioView extends StatelessWidget {
  const PortfolioView({super.key});

  @override
  Widget build(BuildContext context) {
    // On fournit le PortfolioProvider en haut de l'arbre de widgets de cette vue.
    return ChangeNotifierProvider<PortfolioProvider>(
      create: (context) => PortfolioProvider(),
      child: const _PortfolioViewContent(),
    );
  }
}

class _PortfolioViewContent extends StatefulWidget {
  const _PortfolioViewContent();

  @override
  State<_PortfolioViewContent> createState() => _PortfolioViewContentState();
}

class _PortfolioViewContentState extends State<_PortfolioViewContent> {
  @override
  void initState() {
    super.initState();
    // Récupère les projets lors de la création du widget.
    // On utilise listen: false car nous sommes dans initState.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<PortfolioProvider>(context, listen: false).fetchProjects();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            const CommonBanner(title: "Notre Portfolio", subtitle: "Découvrez nos réalisations"),
            _buildFilterChips(),
            _buildPortfolioGrid(),
            const Footer(), // Assurez-vous que le widget Footer existe
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChips() {
    // On utilise un Consumer pour accéder au provider et se reconstruire si les données changent.
    return Consumer<PortfolioProvider>(
      builder: (context, provider, child) {
        // On n'affiche pas les filtres pendant le chargement ou s'il n'y a aucun projet.
        if (provider.isLoading || provider.projects.isEmpty && provider.error == null) {
          return const SizedBox.shrink();
        }

        // Si on a des catégories, on les affiche.
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 32.0),
          child: Wrap(
            spacing: 12.0,
            runSpacing: 12.0,
            alignment: WrapAlignment.center,
            children: provider.categories.map((category) {
              final isSelected = provider.selectedCategory == category;
              return ChoiceChip(
                label: Text(category),
                selected: isSelected,
                onSelected: (selected) {
                  if (selected) {
                    // Appelle la méthode de filtrage du provider.
                    provider.filterByCategory(category);
                  }
                },
                labelStyle: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isSelected ? Colors.black : Colors.black54,
                ),
                selectedColor: Theme.of(context).primaryColor,
                backgroundColor: Colors.white,
                shape: const StadiumBorder(side: BorderSide(color: Colors.black12)),
              );
            }).toList(),
          ),
        );
      },
    );
  }

  Widget _buildPortfolioGrid() {
    // Le widget Consumer reconstruit cette partie de l'arbre lorsque le provider notifie les écouteurs.
    return Consumer<PortfolioProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 100.0),
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (provider.error != null) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 100.0, horizontal: 20),
              child: Text(
                "Une erreur est survenue : ${provider.error}",
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red),
              ),
            ),
          );
        }

        if (provider.projects.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 100.0),
              child: Text("Aucun projet à afficher pour le moment."),
            ),
          );
        }

        return LayoutBuilder(
          builder: (context, constraints) {
            final isMobile = constraints.maxWidth < 800;
            final crossAxisCount = isMobile ? 1 : 3;
            final horizontalPadding = isMobile ? 16.0 : 80.0;

            return AnimationLimiter(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 60),
                child: GridView.builder(
                  shrinkWrap: true, // Important pour GridView dans un SingleChildScrollView
                  physics: const NeverScrollableScrollPhysics(), // Désactive le défilement propre à GridView
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    crossAxisSpacing: 30,
                    mainAxisSpacing: 30,
                    childAspectRatio: 0.8,
                  ),
                  itemCount: provider.projects.length,
                  itemBuilder: (context, index) {
                    final project = provider.projects[index];
                    return AnimationConfiguration.staggeredGrid(
                      position: index,
                      duration: const Duration(milliseconds: 500),
                      columnCount: crossAxisCount,
                      child: SlideAnimation(
                        verticalOffset: 50.0,
                        child: FadeInAnimation(
                          child: _ProjectCard(project: project),
                        ),
                      ),
                    );
                  },
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _ProjectCard extends StatelessWidget {
  final Projet project;

  const _ProjectCard({required this.project});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ProjectDetailView(projectId: project.id),
          ),
        );
      },
      child: Card(
        clipBehavior: Clip.antiAlias,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: CachedNetworkImage(
                imageUrl: project.imageUrl,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  color: Colors.grey[200],
                  child: const Center(child: CircularProgressIndicator(strokeWidth: 2.0)),
                ),
                errorWidget: (context, url, error) => Container(
                  color: Colors.grey[200],
                  child: const Icon(Icons.error, color: Colors.red),
                ),
                fadeInDuration: const Duration(milliseconds: 300),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    project.categorie.toUpperCase(),
                    style: TextStyle(color: Theme.of(context).primaryColor, fontWeight: FontWeight.bold, letterSpacing: 1, fontSize: 12),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    project.titre,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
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
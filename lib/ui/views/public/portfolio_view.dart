import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../data/models/projet_model.dart'; // Correction ici
import 'package:tower_structure/providers/portfolio_provider.dart';
import '../../widgets/common/common_banner.dart';
import '../../widgets/common/async_state_widget.dart';
import '../../widgets/common/footer.dart';
import '../../widgets/common/nav_bar.dart';
import '../../widgets/common/mobile_drawer.dart';
import 'project_detail_view.dart';

class PortfolioView extends StatelessWidget {
  final String? initialFilter; // 'realises' ou 'en_cours'
  const PortfolioView({super.key, this.initialFilter});

  @override
  Widget build(BuildContext context) {
    // On fournit le PortfolioProvider en haut de l'arbre de widgets de cette vue.
    return ChangeNotifierProvider(
      create: (_) => PortfolioProvider(),
      child: _PortfolioViewContent(initialFilter: initialFilter),
    );
  }
}

class _PortfolioViewContent extends StatefulWidget {
  final String? initialFilter;
  const _PortfolioViewContent({this.initialFilter});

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
      final provider = Provider.of<PortfolioProvider>(context, listen: false);
      provider.fetchProjects().then((_) {
        if (widget.initialFilter != null) {
          provider.filterByStatus(widget.initialFilter);
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const NavBar(),
      endDrawer: const MobileDrawer(),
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
        return AsyncStateWidget(
          isLoading: provider.isLoading,
          error: provider.error,
          onRetry: provider.fetchProjects,
          child: provider.projects.isEmpty
              ? const Center(child: Padding(padding: EdgeInsets.all(40), child: Text("Aucun projet trouvé.")))
              : LayoutBuilder(builder: (context, constraints) {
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
          }),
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
              child: Hero(
                tag: 'project-img-${project.id}',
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
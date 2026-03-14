import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../data/models/formation_model.dart';
import '../../../providers/formation_provider.dart';
import '../../widgets/common/async_state_widget.dart';
import '../../widgets/common/common_banner.dart';
import '../../widgets/common/footer.dart';

class FormationView extends StatefulWidget {
  const FormationView({super.key});

  @override
  State<FormationView> createState() => _FormationViewState();
}

class _FormationViewState extends State<FormationView> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<FormationProvider>(context, listen: false).fetchFormations();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold( // Ajout d'un Scaffold pour une structure de page complète
      body: SingleChildScrollView(
        child: Column(
          children: [
            // 1. Section Bannière Visuelle
            const CommonBanner(title: "NOS FORMATIONS", subtitle: "Montez en compétence avec nos experts"),

            // 2. Barre de recherche
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 32.0, horizontal: 24.0),
              child: Container(
                constraints: const BoxConstraints(maxWidth: 800),
                child: TextField(
                  controller: _searchController,
                  onChanged: (query) => Provider.of<FormationProvider>(context, listen: false).filterFormations(query),
                  decoration: InputDecoration(
                    labelText: 'Rechercher une formation (ex: BIM, Eurocodes...)',
                    prefixIcon: const Icon(Icons.search, color: Color(0xFFFFC107)),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: const BorderSide(color: Color(0xFFFFC107)),
                    ),
                  ),
                ),
              ),
            ),

            // 3. Filtres par catégorie
            _buildFilterChips(),

            // 4. Grille des formations
            _buildFormationGrid(),

            // 5. Pagination
            _buildPaginationControls(),

            const Footer(),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChips() {
    return Consumer<FormationProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading || provider.categories.length <= 1) {
          return const SizedBox.shrink();
        }
        return Padding(
          padding: const EdgeInsets.only(bottom: 20.0, left: 24.0, right: 24.0),
          child: Wrap(
            spacing: 10.0,
            runSpacing: 10.0,
            alignment: WrapAlignment.center,
            children: provider.categories.map((category) {
              final isSelected = provider.selectedCategory == category;
              return ChoiceChip(
                label: Text(category),
                selected: isSelected,
                onSelected: (selected) {
                  if (selected) provider.filterByCategory(category);
                },
                selectedColor: const Color(0xFFFFC107),
                backgroundColor: Colors.white,
                labelStyle: TextStyle(
                  color: isSelected ? Colors.black : Colors.black54,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
                shape: const StadiumBorder(side: BorderSide(color: Colors.black12)),
              );
            }).toList(),
          ),
        );
      },
    );
  }

  Widget _buildFormationGrid() {
    return Consumer<FormationProvider>(
      builder: (context, provider, child) {
        return AsyncStateWidget(
          isLoading: provider.isLoading,
          error: provider.error,
          onRetry: provider.fetchFormations,
          child: provider.formations.isEmpty
              ? const Padding(padding: EdgeInsets.all(40), child: Text("Aucune formation ne correspond à votre recherche."))
              : LayoutBuilder(builder: (context, constraints) {
                  final isMobile = constraints.maxWidth < 800;
                  final crossAxisCount = isMobile ? 1 : 3;
                  final horizontalPadding = isMobile ? 16.0 : 80.0;
                  
                  // Utilisation de la liste paginée
                  final paginatedList = provider.paginatedFormations;

                  return AnimationLimiter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 20),
                      child: GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: crossAxisCount,
                          crossAxisSpacing: 30,
                          mainAxisSpacing: 30,
                          childAspectRatio: 0.8,
                        ),
                        itemCount: paginatedList.length,
                        itemBuilder: (context, index) {
                          return AnimationConfiguration.staggeredGrid(
                            position: index,
                            duration: const Duration(milliseconds: 500),
                            columnCount: crossAxisCount,
                            child: SlideAnimation(
                              verticalOffset: 50.0,
                              child: FadeInAnimation(
                                child: _FormationCard(formation: paginatedList[index]),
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

  Widget _buildPaginationControls() {
    return Consumer<FormationProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading || provider.formations.isEmpty || provider.totalPages <= 1) {
          return const SizedBox.shrink();
        }
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 40.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left),
                onPressed: provider.currentPage > 1 
                    ? () => provider.goToPage(provider.currentPage - 1) 
                    : null,
              ),
              ...List.generate(provider.totalPages, (index) {
                final page = index + 1;
                final isCurrent = page == provider.currentPage;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: InkWell(
                    onTap: () => provider.goToPage(page),
                    child: Container(
                      width: 40,
                      height: 40,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isCurrent ? const Color(0xFFFFC107) : Colors.transparent,
                        shape: BoxShape.circle,
                        border: isCurrent ? null : Border.all(color: Colors.grey.shade300),
                      ),
                      child: Text(
                        "$page",
                        style: TextStyle(
                          fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ),
                );
              }),
              IconButton(
                icon: const Icon(Icons.chevron_right),
                onPressed: provider.currentPage < provider.totalPages 
                    ? () => provider.goToPage(provider.currentPage + 1) 
                    : null,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _FormationCard extends StatelessWidget {
  final Formation formation;
  const _FormationCard({required this.formation});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.of(context).pushNamed(
          '/formation_detail',
          arguments: {'formation': formation},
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
                imageUrl: formation.imageUrl,
                fit: BoxFit.cover,
                width: double.infinity,
                placeholder: (context, url) => Container(
                  color: Colors.grey[200],
                  child: const Center(child: CircularProgressIndicator(strokeWidth: 2.0)),
                ),
                errorWidget: (context, url, error) => Container(
                  color: Colors.grey[200],
                  child: const Icon(Icons.error, color: Colors.red),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "${formation.prix.toStringAsFixed(0)} €",
                        style: TextStyle(color: Theme.of(context).primaryColor, fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    formation.titre,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    formation.description,
                    style: const TextStyle(fontSize: 14, color: Colors.grey),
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
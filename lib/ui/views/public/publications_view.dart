import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../widgets/common/common_banner.dart';
import '../../widgets/common/footer.dart';
import '../../widgets/common/nav_bar.dart';
import '../../widgets/common/mobile_drawer.dart';
import 'publication_detail_view.dart';

class PublicationsView extends StatefulWidget {
  const PublicationsView({super.key});

  @override
  State<PublicationsView> createState() => _PublicationsViewState();
}

class _PublicationsViewState extends State<PublicationsView> {
  String _selectedCategory = 'Toutes';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const NavBar(),
      endDrawer: const MobileDrawer(),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const CommonBanner(title: "Blog & Actualités", subtitle: "Les dernières nouvelles du génie civil"),
            
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('publications').orderBy('date', descending: true).snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const SizedBox(height: 200, child: Center(child: CircularProgressIndicator()));
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Padding(padding: EdgeInsets.all(40), child: Text("Aucune publication pour le moment."));
                }

                final allDocs = snapshot.data!.docs;
                final categories = {'Toutes', ...allDocs.map((d) => (d.data() as Map<String, dynamic>)['categorie'] as String? ?? 'Non classé')}.toList();
                categories.sort();

                final filteredDocs = _selectedCategory == 'Toutes'
                    ? allDocs
                    : allDocs.where((d) => ((d.data() as Map<String, dynamic>)['categorie'] ?? 'Non classé') == _selectedCategory).toList();

                return Column(
                  children: [
                    // Filtres
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 32.0),
                      child: Wrap(
                        spacing: 12.0,
                        runSpacing: 12.0,
                        alignment: WrapAlignment.center,
                        children: categories.map((category) {
                          final isSelected = _selectedCategory == category;
                          return ChoiceChip(
                            label: Text(category),
                            selected: isSelected,
                            onSelected: (selected) {
                              if (selected) setState(() => _selectedCategory = category);
                            },
                            labelStyle: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: isSelected ? Colors.black : Colors.black54,
                            ),
                            selectedColor: const Color(0xFFFFC107),
                            backgroundColor: Colors.white,
                            shape: const StadiumBorder(side: BorderSide(color: Colors.black12)),
                          );
                        }).toList(),
                      ),
                    ),

                    // Grille d'articles
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final isMobile = constraints.maxWidth < 800;
                          return GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: isMobile ? 1 : 3,
                              crossAxisSpacing: 30,
                              mainAxisSpacing: 30,
                              childAspectRatio: 0.85,
                            ),
                            itemCount: filteredDocs.length,
                            itemBuilder: (context, index) {
                              final data = filteredDocs[index].data() as Map<String, dynamic>;
                              return _PublicationCard(data: data);
                            },
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
            const Footer(),
          ],
        ),
      ),
    );
  }
}

class _PublicationCard extends StatelessWidget {
  final Map<String, dynamic> data;
  const _PublicationCard({required this.data});

  @override
  Widget build(BuildContext context) {
    final date = (data['date'] as Timestamp?)?.toDate();
    final dateStr = date != null ? "${date.day}/${date.month}/${date.year}" : "";

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PublicationDetailView(data: data),
          ),
        );
      },
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: CachedNetworkImage(
                imageUrl: data['imageUrl'] ?? '',
                fit: BoxFit.cover,
                width: double.infinity,
                placeholder: (context, url) => Container(color: Colors.grey[200]),
                errorWidget: (context, url, error) => Container(color: Colors.grey[200], child: const Icon(Icons.error)),
              ),
            ),
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          (data['categorie'] ?? 'Général').toUpperCase(),
                          style: const TextStyle(color: Color(0xFFFFC107), fontWeight: FontWeight.bold, fontSize: 12),
                        ),
                        Text(dateStr, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      data['titre'] ?? 'Sans titre',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: Text(
                        data['resume'] ?? '',
                        style: const TextStyle(color: Colors.black54, fontSize: 14),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
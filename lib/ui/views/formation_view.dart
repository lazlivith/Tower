import 'package:flutter/material.dart';
import '../../data/models/formation_model.dart';
import '../../data/services/formation_service.dart';

class FormationView extends StatefulWidget {
  const FormationView({super.key});

  @override
  State<FormationView> createState() => _FormationViewState();
}

class _FormationViewState extends State<FormationView> {
  final FormationService _service = FormationService();
  List<Formation> _allFormations = [];
  List<Formation> _filteredFormations = [];
  bool _isLoading = true;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadFormations();
  }

  Future<void> _loadFormations() async {
    final formations = await _service.getFormationsFake();
    if (mounted) {
      setState(() {
        _allFormations = formations;
        _filteredFormations = formations;
        _isLoading = false;
      });
    }
  }

  void _filterFormations(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredFormations = _allFormations;
      } else {
        _filteredFormations = _allFormations
            .where((f) =>
                f.titre.toLowerCase().contains(query.toLowerCase()) ||
                f.description.toLowerCase().contains(query.toLowerCase()))
            .toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // 1. Section Bannière Visuelle
        const _BannerSection(),

        // 2. Barre de recherche
        Padding(
          padding: const EdgeInsets.all(24.0),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 800),
            child: TextField(
              controller: _searchController,
              onChanged: _filterFormations,
              decoration: InputDecoration(
                labelText: 'Rechercher une formation (ex: BIM, Eurocodes...)',
                prefixIcon: const Icon(Icons.search, color: Color(0xFFFFC107)),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.black12),
                ),
              ),
            ),
          ),
        ),

        // 3. Liste des formations
        Expanded(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _filteredFormations.isEmpty
                  ? const Center(child: Text("Aucune formation ne correspond à votre recherche."))
                  : ListView.builder(
                      // CORRECTION ICI : Remplacement de .symmetric par .only
                      padding: const EdgeInsets.only(left: 24, right: 24, bottom: 40),
                      itemCount: _filteredFormations.length,
                      itemBuilder: (context, index) {
                        final formation = _filteredFormations[index];
                        return _FormationCard(formation: formation);
                      },
                    ),
        ),
      ],
    );
  }
}

class _BannerSection extends StatelessWidget {
  const _BannerSection();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 200,
      decoration: const BoxDecoration(
        color: Color(0xFF1A1A1A),
        image: DecorationImage(
          image: NetworkImage('https://images.unsplash.com/photo-1541829070764-84a7d30dee6b?auto=format&fit=crop&w=1200&q=80'),
          fit: BoxFit.cover,
          opacity: 0.4,
        ),
      ),
      child: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'NOS FORMATIONS',
              style: TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold, letterSpacing: 2),
            ),
            SizedBox(height: 10),
            Text(
              'Montez en compétence avec nos experts en ingénierie',
              style: TextStyle(color: Colors.white70, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}

class _FormationCard extends StatelessWidget {
  final Formation formation;
  const _FormationCard({required this.formation});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 900),
        child: Card(
          margin: const EdgeInsets.only(bottom: 16),
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () {
              Navigator.of(context).pushNamed(
                '/formation_detail',
                arguments: {'formation': formation},
              );
            },
            child: Row(
              children: [
                SizedBox(
                  width: 180,
                  height: 140,
                  child: Image.network(
                    formation.imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(color: Colors.grey),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              formation.titre,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                            ),
                            Text(
                              '${formation.prix.toStringAsFixed(0)} €',
                              style: const TextStyle(
                                color: Color(0xFF0D47A1),
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          formation.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: Colors.grey[700], fontSize: 14),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            const Icon(Icons.trending_up, size: 16, color: Colors.orange),
                            const SizedBox(width: 4),
                            Text('Progression: ${formation.progression.toInt()}%'),
                            const Spacer(),
                            const Text(
                              'EN SAVOIR PLUS',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Color(0xFFFFC107),
                                letterSpacing: 1,
                              ),
                            ),
                            const Icon(Icons.chevron_right, color: Color(0xFFFFC107)),
                          ],
                        ),
                      ],
                    ),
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
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../data/models/app_user_model.dart';

class SearchResult {
  final String title;
  final String subtitle;
  final IconData icon;
  final String id;
  final String type; // 'module' or 'student'
  final String? payload; // videoId for module, etc.

  SearchResult({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.id,
    required this.type,
    this.payload,
  });
}

class DashboardSearchDelegate extends SearchDelegate {
  final UserRole userRole;

  DashboardSearchDelegate({required this.userRole});

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      if (query.isNotEmpty)
        IconButton(
          icon: const Icon(Icons.clear),
          onPressed: () {
            query = '';
          },
        ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () {
        close(context, null);
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return _buildSearchResults();
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    if (query.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text("Rechercher un cours ou un étudiant...", style: TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }
    return _buildSearchResults();
  }

  Widget _buildSearchResults() {
    return FutureBuilder<List<SearchResult>>(
      future: _performSearch(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        
        if (snapshot.hasError) {
           return Center(child: Text("Erreur: ${snapshot.error}"));
        }

        final results = snapshot.data ?? [];

        if (results.isEmpty) {
          return const Center(child: Text("Aucun résultat trouvé."));
        }

        return ListView.builder(
          itemCount: results.length,
          itemBuilder: (context, index) {
            final result = results[index];
            return ListTile(
              leading: CircleAvatar(
                backgroundColor: Colors.grey[200],
                child: Icon(result.icon, color: Colors.black),
              ),
              title: Text(result.title, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(result.subtitle),
              onTap: () {
                close(context, result);
              },
            );
          },
        );
      },
    );
  }

  Future<List<SearchResult>> _performSearch() async {
    List<SearchResult> results = [];
    String searchQuery = query.toLowerCase();

    // 1. Recherche Modules (Cours)
    try {
      final modulesSnap = await FirebaseFirestore.instance.collection('modules').get();
      for (var doc in modulesSnap.docs) {
        final data = doc.data();
        final title = (data['title'] ?? '').toString();
        if (title.toLowerCase().contains(searchQuery)) {
          results.add(SearchResult(
            title: title,
            subtitle: "Module de cours",
            icon: Icons.play_circle_fill,
            id: doc.id,
            type: 'module',
            payload: data['videoId'],
          ));
        }
      }
    } catch (e) {
      debugPrint("Erreur recherche modules: $e");
    }

    // 2. Recherche Étudiants (Admin seulement)
    if (userRole == UserRole.admin) {
      try {
        final usersSnap = await FirebaseFirestore.instance
            .collection('users')
            .where('role', isEqualTo: 'student')
            .get();
        
        for (var doc in usersSnap.docs) {
          final data = doc.data();
          final name = (data['name'] ?? '').toString();
          final email = (data['email'] ?? '').toString();
          
          if (name.toLowerCase().contains(searchQuery) || email.toLowerCase().contains(searchQuery)) {
            results.add(SearchResult(
              title: name.isEmpty ? email : name,
              subtitle: "Étudiant ($email)",
              icon: Icons.person,
              id: doc.id,
              type: 'student',
            ));
          }
        }
      } catch (e) {
        debugPrint("Erreur recherche étudiants: $e");
      }
    }

    return results;
  }
}
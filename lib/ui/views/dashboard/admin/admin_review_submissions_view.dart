import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../admin_feedback_dialog.dart';

class AdminReviewSubmissionsView extends StatefulWidget {
  const AdminReviewSubmissionsView({super.key});

  @override
  State<AdminReviewSubmissionsView> createState() => _AdminReviewSubmissionsViewState();
}

class _AdminReviewSubmissionsViewState extends State<AdminReviewSubmissionsView> {
  String _searchQuery = '';
  String _statusFilter = 'Tous';

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: InputDecoration(
                    labelText: "Rechercher un étudiant",
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  onChanged: (val) => setState(() => _searchQuery = val),
                ),
              ),
              const SizedBox(width: 16),
              DropdownButton<String>(
                value: _statusFilter,
                items: ['Tous', 'En attente', 'Corrigé'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                onChanged: (val) => setState(() => _statusFilter = val!),
              ),
            ],
          ),
        ),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('submissions').orderBy('submittedAt', descending: true).snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return const Center(child: Text("Aucun travail déposé pour le moment."));

              final docs = snapshot.data!.docs.where((doc) {
                final data = doc.data() as Map<String, dynamic>;
                final name = (data['studentName'] ?? '').toString().toLowerCase();
                final status = data['status'] ?? 'En attente';
                final matchesSearch = name.contains(_searchQuery.toLowerCase());
                final matchesFilter = _statusFilter == 'Tous' || status == _statusFilter;
                return matchesSearch && matchesFilter;
              }).toList();

              if (docs.isEmpty) return const Center(child: Text("Aucun résultat trouvé."));

              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: docs.length,
                itemBuilder: (context, index) {
                  var doc = docs[index];
                  final data = doc.data() as Map<String, dynamic>? ?? {};

                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      leading: const Icon(Icons.description, color: Colors.blue),
                      title: Text("Projet de : ${data['studentName'] ?? 'Utilisateur anonyme'}"),
                      subtitle: Text("Fichier : ${data['fileName'] ?? 'Non spécifié'}\nStatut : ${data['status'] ?? 'En attente'}"),
                      isThreeLine: true,
                      trailing: IconButton(
                        icon: const Icon(Icons.rate_review, color: Color(0xFFFFC107)),
                        onPressed: () => showFeedbackDialog(context, doc.id),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
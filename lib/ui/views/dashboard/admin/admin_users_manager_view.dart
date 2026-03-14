import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../data/models/app_user_model.dart';

class AdminUsersManagerView extends StatefulWidget {
  const AdminUsersManagerView({super.key});

  @override
  State<AdminUsersManagerView> createState() => _AdminUsersManagerViewState();
}

class _AdminUsersManagerViewState extends State<AdminUsersManagerView> {
  String _searchQuery = '';
  String _roleFilter = 'Tous'; // 'Tous', 'admin', 'instructor', 'student'
  bool _hasAccessFilter = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Gestion des Utilisateurs"),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Barre de recherche et filtres
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: const InputDecoration(
                      labelText: "Rechercher (Nom, Email)",
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (val) => setState(() => _searchQuery = val),
                  ),
                ),
                const SizedBox(width: 16),
                DropdownButton<String>(
                  value: _roleFilter,
                  items: ['Tous', 'admin', 'instructor', 'student']
                      .map((role) => DropdownMenuItem(value: role, child: Text(role.toUpperCase())))
                      .toList(),
                  onChanged: (val) => setState(() => _roleFilter = val!),
                ),
                const SizedBox(width: 16),
                const Text("Accès"),
                Switch(
                  value: _hasAccessFilter,
                  activeColor: const Color(0xFFFFC107),
                  onChanged: (val) {
                    setState(() => _hasAccessFilter = val);
                  },
                ),
              ],
            ),
          ),

          // Liste des utilisateurs
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('users').orderBy('createdAt', descending: true).snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text("Aucun utilisateur trouvé."));
                }

                // Filtrage local (Firestore ne permet pas facilement la recherche textuelle partielle + filtres multiples)
                final users = snapshot.data!.docs.map((doc) {
                  return AppUser.fromFirestore(doc as DocumentSnapshot<Map<String, dynamic>>);
                }).where((user) {
                  final matchesSearch = (user.name?.toLowerCase().contains(_searchQuery.toLowerCase()) ?? false) ||
                      user.email.toLowerCase().contains(_searchQuery.toLowerCase());
                  final matchesRole = _roleFilter == 'Tous' || user.role.name == _roleFilter;
                  final matchesAccess = !_hasAccessFilter || user.hasAccess;
                  return matchesSearch && matchesRole && matchesAccess;
                }).toList();

                return ListView.builder(
                  itemCount: users.length,
                  itemBuilder: (context, index) {
                    final user = users[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundImage: user.profilePic != null ? NetworkImage(user.profilePic!) : null,
                          child: user.profilePic == null ? const Icon(Icons.person) : null,
                        ),
                        title: Text(user.name ?? "Sans nom"),
                        subtitle: Text("${user.email}\nRôle: ${user.role.name.toUpperCase()}"),
                        isThreeLine: true,
                        trailing: IconButton(
                          icon: const Icon(Icons.edit),
                          onPressed: () => _showEditUserDialog(context, user),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showEditUserDialog(BuildContext context, AppUser user) {
    String selectedRole = user.role.name;
    bool hasAccess = user.hasAccess;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text("Modifier ${user.name}"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                value: selectedRole,
                decoration: const InputDecoration(labelText: "Rôle"),
                items: ['admin', 'instructor', 'student']
                    .map((role) => DropdownMenuItem(value: role, child: Text(role)))
                    .toList(),
                onChanged: (val) => setState(() => selectedRole = val!),
              ),
              const SizedBox(height: 16),
              SwitchListTile(
                title: const Text("Accès au Dashboard"),
                value: hasAccess,
                onChanged: (val) => setState(() => hasAccess = val),
              ),
              const SizedBox(height: 16),
              if (user.hasAccess)
                ListTile(
                  leading: const Icon(Icons.block, color: Colors.red),
                  title: const Text("Désactiver l'utilisateur", style: TextStyle(color: Colors.red)),
                  onTap: () {
                    setState(() {
                      hasAccess = false;
                    });
                    // On pourrait aussi ajouter une confirmation ici
                  },
                ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("Annuler")),
            ElevatedButton(
              onPressed: () async {
                await FirebaseFirestore.instance.collection('users').doc(user.uid).update({
                  'role': selectedRole,
                  'hasAccess': hasAccess,
                });
                if (context.mounted) Navigator.pop(context);
              },
              child: const Text("Enregistrer"),
            ),
          ],
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminProjectsManagerView extends StatefulWidget {
  const AdminProjectsManagerView({super.key});

  @override
  State<AdminProjectsManagerView> createState() => _AdminProjectsManagerViewState();
}

class _AdminProjectsManagerViewState extends State<AdminProjectsManagerView> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _categoryCtrl = TextEditingController();
  final _imageUrlCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  String? _editingId;

  Future<void> _saveProject() async {
    if (!_formKey.currentState!.validate()) return;
    try {
      final data = {
        'title': _titleCtrl.text,
        'category': _categoryCtrl.text,
        'image_url': _imageUrlCtrl.text,
        'description': _descCtrl.text,
        'year': DateTime.now().year,
      };

      if (_editingId != null) {
        await FirebaseFirestore.instance.collection('projects').doc(_editingId).update(data);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Projet mis à jour !"), backgroundColor: Colors.green));
        }
      } else {
        data['id'] = DateTime.now().millisecondsSinceEpoch;
        await FirebaseFirestore.instance.collection('projects').add(data);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Projet ajouté !"), backgroundColor: Colors.green));
        }
      }
      
      if (mounted) {
        _resetForm();
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Erreur: $e")));
    }
  }

  void _editProject(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    setState(() {
      _editingId = doc.id;
      _titleCtrl.text = data['title'] ?? '';
      _categoryCtrl.text = data['category'] ?? '';
      _imageUrlCtrl.text = data['image_url'] ?? '';
      _descCtrl.text = data['description'] ?? '';
    });
  }

  void _resetForm() {
    setState(() {
      _editingId = null;
      _titleCtrl.clear();
      _categoryCtrl.clear();
      _imageUrlCtrl.clear();
      _descCtrl.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Formulaire d'ajout
            Expanded(
              flex: 1,
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_editingId != null ? "Modifier le Projet" : "Ajouter un Projet au Portfolio", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 20),
                    TextFormField(controller: _titleCtrl, decoration: const InputDecoration(labelText: "Titre"), validator: (v) => v!.isEmpty ? "Requis" : null),
                    const SizedBox(height: 10),
                    TextFormField(controller: _categoryCtrl, decoration: const InputDecoration(labelText: "Catégorie (ex: BIM, Structure)"), validator: (v) => v!.isEmpty ? "Requis" : null),
                    const SizedBox(height: 10),
                    TextFormField(controller: _imageUrlCtrl, decoration: const InputDecoration(labelText: "URL Image"), validator: (v) => v!.isEmpty ? "Requis" : null),
                    const SizedBox(height: 10),
                    TextFormField(controller: _descCtrl, decoration: const InputDecoration(labelText: "Description"), maxLines: 3),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        ElevatedButton(
                          onPressed: _saveProject, 
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.black), 
                          child: Text(_editingId != null ? "METTRE À JOUR" : "AJOUTER LE PROJET")
                        ),
                        if (_editingId != null) ...[
                          const SizedBox(width: 10),
                          TextButton(onPressed: _resetForm, child: const Text("Annuler"))
                        ]
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 40),
            // Liste des projets existants
            Expanded(
              flex: 1,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Projets Existants", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 20),
                  Expanded(
                    child: StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance.collection('projects').snapshots(),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) return const CircularProgressIndicator();
                        return ListView.builder(
                          itemCount: snapshot.data!.docs.length,
                          itemBuilder: (context, index) {
                            final doc = snapshot.data!.docs[index];
                            final data = doc.data() as Map<String, dynamic>;
                            return ListTile(
                              title: Text(data['title'] ?? ''),
                              subtitle: Text(data['category'] ?? ''),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit, color: Colors.blue),
                                    onPressed: () => _editProject(doc),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete, color: Colors.red),
                                    onPressed: () => doc.reference.delete(),
                                  ),
                                ],
                              ),
                            );
                          },
                        );
                      },
                    ),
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
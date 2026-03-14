import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminPublicationsManagerView extends StatefulWidget {
  const AdminPublicationsManagerView({super.key});

  @override
  State<AdminPublicationsManagerView> createState() => _AdminPublicationsManagerViewState();
}

class _AdminPublicationsManagerViewState extends State<AdminPublicationsManagerView> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _categoryCtrl = TextEditingController();
  final _summaryCtrl = TextEditingController();
  final _imageUrlCtrl = TextEditingController();
  String? _editingId;
  String _selectedCategoryFilter = 'Toutes';

  Future<void> _savePublication() async {
    if (!_formKey.currentState!.validate()) return;
    try {
      final data = {
        'title': _titleCtrl.text,
        'category': _categoryCtrl.text,
        'summary': _summaryCtrl.text,
        'image_url': _imageUrlCtrl.text,
        'date': FieldValue.serverTimestamp(),
      };

      if (_editingId != null) {
        await FirebaseFirestore.instance.collection('publications').doc(_editingId).update(data);
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Publication mise à jour !"), backgroundColor: Colors.green));
      } else {
        await FirebaseFirestore.instance.collection('publications').add(data);
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Publication ajoutée !"), backgroundColor: Colors.green));
      }
      _resetForm();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Erreur: $e")));
    }
  }

  void _editPublication(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    setState(() {
      _editingId = doc.id;
      _titleCtrl.text = data['title'] ?? '';
      _categoryCtrl.text = data['category'] ?? '';
      _summaryCtrl.text = data['summary'] ?? '';
      _imageUrlCtrl.text = data['image_url'] ?? '';
    });
  }

  void _resetForm() {
    setState(() {
      _editingId = null;
      _titleCtrl.clear();
      _categoryCtrl.clear();
      _summaryCtrl.clear();
      _imageUrlCtrl.clear();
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
            // Formulaire
            Expanded(
              flex: 1,
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_editingId != null ? "Modifier la Publication" : "Ajouter une Publication", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 20),
                    TextFormField(controller: _titleCtrl, decoration: const InputDecoration(labelText: "Titre"), validator: (v) => v!.isEmpty ? "Requis" : null),
                    const SizedBox(height: 10),
                    TextFormField(controller: _categoryCtrl, decoration: const InputDecoration(labelText: "Catégorie (ex: Tech, News)"), validator: (v) => v!.isEmpty ? "Requis" : null),
                    const SizedBox(height: 10),
                    TextFormField(controller: _summaryCtrl, decoration: const InputDecoration(labelText: "Résumé / Contenu"), maxLines: 5, validator: (v) => v!.isEmpty ? "Requis" : null),
                    const SizedBox(height: 10),
                    TextFormField(controller: _imageUrlCtrl, decoration: const InputDecoration(labelText: "URL Image"), validator: (v) => v!.isEmpty ? "Requis" : null),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        ElevatedButton(
                          onPressed: _savePublication, 
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.black), 
                          child: Text(_editingId != null ? "METTRE À JOUR" : "PUBLIER")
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
            // Liste
            Expanded(
              flex: 1,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: const [
                      Text("Publications Existantes", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance.collection('publications').orderBy('date', descending: true).snapshots(),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) return const CircularProgressIndicator();
                        
                        final allDocs = snapshot.data!.docs;
                        final categories = {'Toutes', ...allDocs.map((d) => (d.data() as Map<String, dynamic>)['category'] as String? ?? 'Non classé')}.toList();
                        
                        final docs = _selectedCategoryFilter == 'Toutes' 
                            ? allDocs 
                            : allDocs.where((d) => ((d.data() as Map<String, dynamic>)['category'] ?? 'Non classé') == _selectedCategoryFilter).toList();

                        return Column(
                          children: [
                            Align(
                              alignment: Alignment.centerRight,
                              child: DropdownButton<String>(
                                value: categories.contains(_selectedCategoryFilter) ? _selectedCategoryFilter : 'Toutes',
                                items: categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                                onChanged: (v) => setState(() => _selectedCategoryFilter = v!),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Expanded(
                              child: ListView.builder(
                                itemCount: docs.length,
                                itemBuilder: (context, index) {
                                  final doc = docs[index];
                                  final data = doc.data() as Map<String, dynamic>;
                                  return ListTile(
                                    title: Text(data['title'] ?? ''),
                                    subtitle: Text("${data['category'] ?? 'Non classé'} - ${data['summary'] ?? ''}", maxLines: 2, overflow: TextOverflow.ellipsis),
                                    trailing: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: () => _editPublication(doc)),
                                        IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => doc.reference.delete()),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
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
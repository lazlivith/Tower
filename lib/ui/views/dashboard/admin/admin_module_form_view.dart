import 'package:flutter/material.dart';

class AdminModuleFormView extends StatefulWidget {
  final String? moduleId;
  final Map<String, dynamic>? initialData;
  const AdminModuleFormView({super.key, this.moduleId, this.initialData});

  @override
  State<AdminModuleFormView> createState() => _AdminModuleFormViewState();
}

class _AdminModuleFormViewState extends State<AdminModuleFormView> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _videoIdController = TextEditingController();
  final TextEditingController _pdfUrlController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.initialData != null) {
      _titleController.text = widget.initialData!['title'] ?? '';
      _descriptionController.text = widget.initialData!['description'] ?? '';
      _videoIdController.text = widget.initialData!['videoId'] ?? '';
      _pdfUrlController.text = widget.initialData!['pdfUrl'] ?? '';
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _videoIdController.dispose();
    _pdfUrlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.moduleId == null ? 'Créer un module' : 'Modifier le module'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Titre du module'),
                validator: (value) => value == null || value.isEmpty ? 'Le titre est requis' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'Description'),
                maxLines: 2,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _videoIdController,
                decoration: const InputDecoration(labelText: 'ID de la vidéo YouTube'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _pdfUrlController,
                decoration: const InputDecoration(labelText: 'URL du PDF (support de cours)'),
              ),
              const SizedBox(height: 32),
              ElevatedButton.icon(
                icon: const Icon(Icons.save),
                label: Text(widget.moduleId == null ? 'Créer' : 'Mettre à jour'),
                onPressed: _onSave,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _onSave() {
    if (_formKey.currentState?.validate() != true) return;
    // Ici, ajoute la logique pour créer ou mettre à jour le module dans Firestore
    // Exemple :
    // FirebaseFirestore.instance.collection('modules').add({...})
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(widget.moduleId == null ? 'Module créé !' : 'Module mis à jour !'), backgroundColor: Colors.green),
    );
    Navigator.pop(context);
  }
}

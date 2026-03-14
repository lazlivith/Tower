import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../data/services/auth_service.dart';
import '../../../../data/services/imgbb_service.dart';
import '../../../../data/models/app_user_model.dart';

class StudentSubmissionsView extends StatefulWidget {
  const StudentSubmissionsView({super.key});

  @override
  State<StudentSubmissionsView> createState() => _StudentSubmissionsViewState();
}

class _StudentSubmissionsViewState extends State<StudentSubmissionsView> {
  PlatformFile? _selectedFile;
  bool _isUploading = false;
  String? _selectedCourseId;
  String? _selectedCourseName;
  final ImgBBService _imgbbService = ImgBBService();


  Future<void> _pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      // ImgBB ne supporte que les images. Pour des PDF/DWG, il faudrait Firebase Storage.
      allowedExtensions: ['jpg', 'jpeg', 'png', 'bmp'], 
      withData: true, // Nécessaire pour récupérer les bytes sur le Web/Desktop pour ImgBB
    );

    if (result != null) {
      setState(() {
        _selectedFile = result.files.first;
      });
    }
  }

  Future<void> _uploadFile() async {
    if (_selectedFile == null || _selectedFile!.bytes == null || _selectedCourseId == null) return;

    setState(() => _isUploading = true);

    try {
      final authService = Provider.of<AuthService>(context, listen: false);
      final user = authService.appUser;

      if (user == null) throw Exception("Utilisateur non identifié");

      // 1. Upload vers ImgBB
      final String? fileUrl = await _imgbbService.uploadImage(
        _selectedFile!.bytes!,
        _selectedFile!.name,
      );

      if (fileUrl == null) throw Exception("Échec de l'upload vers ImgBB");

      // 2. Enregistrement dans Firestore
      await FirebaseFirestore.instance.collection('submissions').add({
        'studentId': user.uid,
        'studentName': user.name ?? user.email,
        'courseName': _selectedCourseName,
        'courseId': _selectedCourseId, // Important pour les règles de sécurité
        'fileName': _selectedFile!.name,
        'fileUrl': fileUrl,
        'submittedAt': FieldValue.serverTimestamp(),
        'status': 'En attente', // Statut initial
        'feedback': null,
        'rating': null,
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Fichier envoyé avec succès !'), backgroundColor: Colors.green));
        setState(() => _selectedFile = null);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur: $e'), backgroundColor: Colors.red));
      }
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildUploadSection(),
            const SizedBox(height: 40),
            _buildHistorySection(),
          ],
        ),
      ),
    );
  }

  Widget _buildUploadSection() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Déposer un nouveau travail", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          const Text("Sélectionner le cours", style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('courses').snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const LinearProgressIndicator();
              }
              
              final courses = snapshot.data!.docs;
              
              return DropdownButtonFormField<String>(
                value: _selectedCourseId,
                items: courses.map((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  return DropdownMenuItem<String>(
                    value: doc.id,
                    child: Text(data['title'] ?? 'Cours sans titre'),
                  );
                }).toList(),
                onChanged: (newValue) {
                  final selectedDoc = courses.firstWhere((doc) => doc.id == newValue);
                  setState(() {
                    _selectedCourseId = newValue;
                    _selectedCourseName = (selectedDoc.data() as Map<String, dynamic>)['title'];
                  });
                },
                decoration: const InputDecoration(border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12)),
                hint: const Text("Choisir un cours"),
              );
            }
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              OutlinedButton.icon(
                onPressed: _pickFile,
                icon: const Icon(Icons.attach_file),
                label: const Text("Choisir un fichier"),
                style: OutlinedButton.styleFrom(foregroundColor: Colors.black, side: BorderSide(color: Colors.grey.shade400)),
              ),
              const SizedBox(width: 16),
              if (_selectedFile != null)
                Expanded(child: Text(_selectedFile!.name, overflow: TextOverflow.ellipsis, style: const TextStyle(fontStyle: FontStyle.italic))),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: (_selectedFile != null && _selectedCourseId != null && !_isUploading) ? _uploadFile : null,
              icon: _isUploading
                  ? Container(width: 24, height: 24, padding: const EdgeInsets.all(2.0), child: const CircularProgressIndicator(color: Colors.white, strokeWidth: 3))
                  : const Icon(Icons.cloud_upload_outlined),
              label: Text(_isUploading ? "ENVOI EN COURS..." : "ENVOYER LE FICHIER"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 20),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                disabledBackgroundColor: Colors.grey.shade400,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistorySection() {
    final authService = Provider.of<AuthService>(context, listen: false);
    final user = authService.appUser;

    if (user == null) return const SizedBox();

    // 1. Base de la requête
    Query query = FirebaseFirestore.instance.collection('submissions');

    // 2. FILTRAGE DE SÉCURITÉ (Indispensable pour respecter les règles Firestore)
    if (user.role == UserRole.student) {
      // L'étudiant ne voit que ses propres dépôts
      query = query.where('studentId', isEqualTo: user.uid);
      // 3. TRI (Toujours après les filtres d'égalité)
      query = query.orderBy('submittedAt', descending: true);
    } else if (user.role == UserRole.instructor) {
      // L'instructeur voit les dépôts des cours qui lui sont assignés
      if (user.assignedCourses.isNotEmpty) {
        query = query.where('courseId', whereIn: user.assignedCourses);
        // Note: orderBy avec whereIn peut nécessiter un index composite spécifique ou être limité.
        query = query.orderBy('submittedAt', descending: true);
      } else {
        return const Center(child: Text("Aucun cours ne vous est assigné."));
      }
    }
    // Si Admin, on ne filtre pas (il voit tout), on applique juste le tri
    else if (user.role == UserRole.admin) {
       query = query.orderBy('submittedAt', descending: true);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Historique des dépôts", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        StreamBuilder<QuerySnapshot>(
          stream: query.snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return const Text("Aucun dépôt effectué pour le moment.");
            }

            return ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: snapshot.data!.docs.length,
              itemBuilder: (context, index) {
                final doc = snapshot.data!.docs[index];
                final data = doc.data() as Map<String, dynamic>;
                final status = data['status'] ?? 'En attente';
                final date = (data['submittedAt'] as Timestamp?)?.toDate() ?? DateTime.now();

                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  child: ListTile(
                    leading: const Icon(Icons.image_outlined, size: 40, color: Colors.black54),
                    title: Text(data['fileName'] ?? 'Fichier', style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('Pour: ${data['courseName']} - Le ${date.day}/${date.month}/${date.year}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Chip(
                          label: Text(status),
                          backgroundColor: status == 'Corrigé' ? Colors.green.shade100 : Colors.orange.shade100,
                          labelStyle: TextStyle(
                            color: status == 'Corrigé' ? Colors.green.shade800 : Colors.orange.shade800,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (status == 'Corrigé')
                          IconButton(
                            icon: const Icon(Icons.visibility, color: Colors.black54),
                            tooltip: "Voir la correction",
                            onPressed: () => _showFeedbackDetails(context, data),
                          ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }

  void _showFeedbackDetails(BuildContext context, Map<String, dynamic> data) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Retour sur votre projet"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Note: ${data['rating']?.toString() ?? 'N/A'}/10", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 16),
            const Text("Commentaire:", style: TextStyle(fontWeight: FontWeight.bold)),
            Text(data['feedback'] ?? "Aucun commentaire."),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Fermer")),
        ],
      ),
    );
  }
}
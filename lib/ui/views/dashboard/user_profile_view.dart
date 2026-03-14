import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';

import '../../../data/services/auth_service.dart';
import 'upload_logic.dart';

class UserProfileView extends StatefulWidget {
  const UserProfileView({super.key});

  @override
  State<UserProfileView> createState() => _UserProfileViewState();
}

class _UserProfileViewState extends State<UserProfileView> {
  final ProfileLogic _profileLogic = ProfileLogic();
  bool _isUploading = false;

  Future<void> _pickAndUploadImage() async {
    // 1. Sélectionner l'image avec FilePicker
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      withData: true, // Important pour que les bytes du fichier soient disponibles
    );

    if (result != null && result.files.single.bytes != null) {
      final file = result.files.single;
      setState(() => _isUploading = true);

      try {
        // 2. Appeler la logique d'upload
        await _profileLogic.updateProfilePicture(file.bytes!, file.name);

        // 3. Rafraîchir les données utilisateur dans l'app (voir explication ci-dessous)
        if (mounted) {
          await Provider.of<AuthService>(context, listen: false).refreshUser();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Photo de profil mise à jour !"), backgroundColor: Colors.green),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Erreur: ${e.toString()}"), backgroundColor: Colors.red),
          );
        }
      } finally {
        if (mounted) {
          setState(() => _isUploading = false);
        }
      }
    }
  }

  Future<void> _handleNameUpdate(String newName) async {
    // Évite une écriture inutile si le nom n'a pas changé
    final currentName = Provider.of<AuthService>(context, listen: false).appUser?.name;
    if (newName == currentName) return;

    setState(() => _isUploading = true);

    try {
      await _profileLogic.updateUserName(newName);

      if (mounted) {
        await Provider.of<AuthService>(context, listen: false).refreshUser();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Nom mis à jour avec succès !"), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Erreur: ${e.toString()}"), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isUploading = false);
      }
    }
  }

  Future<void> _sendPasswordReset() async {
    setState(() => _isUploading = true); // Réutilise l'état de chargement
    try {
      await Provider.of<AuthService>(context, listen: false).sendPasswordResetEmail();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Un email de réinitialisation vous a été envoyé."),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Erreur: ${e.toString()}"), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isUploading = false);
      }
    }
  }

  void _showEditNameDialog(BuildContext context, String currentName) {
    final nameController = TextEditingController(text: currentName);
    final formKey = GlobalKey<FormState>();

    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Modifier votre nom'),
          content: Form(
            key: formKey,
            child: TextFormField(
              controller: nameController,
              autofocus: true,
              decoration: const InputDecoration(labelText: 'Nom complet'),
              validator: (value) => (value == null || value.trim().isEmpty) ? 'Le nom ne peut pas être vide.' : null,
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Annuler'),
              onPressed: () => Navigator.of(dialogContext).pop(),
            ),
            ElevatedButton(
              child: const Text('Enregistrer'),
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.of(dialogContext).pop();
                  _handleNameUpdate(nameController.text.trim());
                }
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // On utilise un Consumer pour que le widget se reconstruise si les données de l'utilisateur changent
    return Consumer<AuthService>(
      builder: (context, authService, child) {
        final user = authService.appUser;
        if (user == null) {
          return const Scaffold(body: Center(child: Text("Utilisateur non trouvé.")));
        }

        final profilePicUrl = user.profilePic;
        ImageProvider? backgroundImage;
        if (profilePicUrl != null && profilePicUrl.isNotEmpty) {
          backgroundImage = NetworkImage(profilePicUrl);
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text("Mon Profil"),
            backgroundColor: Colors.black,
            foregroundColor: Colors.white,
          ),
          body: Center(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 600),
              padding: const EdgeInsets.all(32.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      CircleAvatar(
                        radius: 80,
                        backgroundColor: Colors.grey.shade300,
                        backgroundImage: backgroundImage,
                        child: backgroundImage == null ? Icon(Icons.person, size: 80, color: Colors.grey.shade600) : null,
                      ),
                      if (_isUploading)
                        const Positioned.fill(child: CircularProgressIndicator())
                      else
                        Material(
                          color: const Color(0xFFFFC107),
                          shape: const CircleBorder(),
                          child: InkWell(
                            onTap: _isUploading ? null : _pickAndUploadImage,
                            customBorder: const CircleBorder(),
                            child: const Padding(
                              padding: EdgeInsets.all(10.0),
                              child: Icon(Icons.edit, color: Colors.black, size: 24),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  ListTile(
                    leading: const Icon(Icons.person_outline),
                    title: Text(user.name ?? "Non renseigné", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black)),
                    trailing: IconButton(
                      icon: const Icon(Icons.edit_outlined),
                      tooltip: "Modifier le nom",
                      onPressed: _isUploading ? null : () => _showEditNameDialog(context, user.name ?? ''),
                    ),
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.email_outlined),
                    title: Text(user.email, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black)),
                  ),
                  const SizedBox(height: 40),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.lock_reset_outlined),
                    label: const Text("Changer mon mot de passe"),
                    onPressed: _isUploading ? null : _sendPasswordReset,
                    style: ElevatedButton.styleFrom(
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
import 'package:flutter/material.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // Ajout pour accès direct si besoin

class CreateSuperAdminView extends StatefulWidget {
  const CreateSuperAdminView({super.key});

  @override
  State<CreateSuperAdminView> createState() => _CreateSuperAdminViewState();
}

class _CreateSuperAdminViewState extends State<CreateSuperAdminView> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  Future<void> _createAdmin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      // TENTATIVE DE RÉPARATION DIRECTE (Si l'utilisateur Auth existe déjà)
      // Si vous avez déjà créé le compte manuellement, on peut essayer de créer juste le profil Firestore ici.
      // Note: Cela ne fonctionnera que si les règles de sécurité le permettent ou si vous êtes connecté avec ce compte.
      // Comme c'est une page d'initialisation, on suppose que vous utilisez la Cloud Function pour contourner les règles.
      
      // Si vous voulez utiliser la Cloud Function existante, elle doit être capable de gérer le cas "Auth existe déjà".
      // Votre code Cloud Function actuel renvoie une erreur si l'email existe.
      
      // Voici une approche alternative : appeler une fonction qui "répare" ou "promeut" un email existant.
      // Mais pour rester simple avec votre configuration actuelle, utilisons la Cloud Function.
      
      // Si vous avez modifié la Cloud Function comme suggéré précédemment pour gérer 'auth/email-already-exists',
      // alors l'appel ci-dessous fonctionnera.
      
      // Sinon, voici un appel direct pour forcer la création si vous êtes connecté (peu probable sur cette page).
      
      // Appel standard à la Cloud Function
      final HttpsCallable callable = FirebaseFunctions.instance.httpsCallable('createSuperAdmin');
      
      await callable.call(<String, dynamic>{
        'name': _nameController.text.trim(),
        'email': _emailController.text.trim(),
        'password': _passwordController.text.trim(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Super Admin créé avec succès ! Vous pouvez maintenant vous connecter."), backgroundColor: Colors.green),
        );
        // Rediriger vers la page de connexion après succès
        Navigator.pushNamed(context, '/dashboard');
      }
    } on FirebaseFunctionsException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Erreur Cloud (${e.code}): ${e.message}"), backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Une erreur inattendue est survenue: $e"), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 500),
          padding: const EdgeInsets.all(40.0),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20)],
          ),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text("Initialisation Super Admin", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                const Text("Cette page ne doit être utilisée qu'une seule fois.", style: TextStyle(color: Colors.orange)),
                const SizedBox(height: 30),
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: "Nom du Super Admin", border: OutlineInputBorder()),
                  validator: (v) => v!.isEmpty ? "Requis" : null,
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _emailController,
                  decoration: const InputDecoration(labelText: "Email", border: OutlineInputBorder()),
                  validator: (v) => v!.isEmpty ? "Requis" : null,
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: "Mot de passe", border: OutlineInputBorder()),
                  validator: (v) => (v?.length ?? 0) < 6 ? "6 caractères minimum" : null,
                ),
                const SizedBox(height: 30),
                ElevatedButton(
                  onPressed: _isLoading ? null : _createAdmin,
                  style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
                  child: _isLoading ? const CircularProgressIndicator() : const Text("CRÉER LE SUPER ADMIN"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class PromoteAdminView extends StatefulWidget {
  const PromoteAdminView({super.key});

  @override
  State<PromoteAdminView> createState() => _PromoteAdminViewState();
}

class _PromoteAdminViewState extends State<PromoteAdminView> {
  final _emailController = TextEditingController();
  bool _isLoading = false;

  Future<void> _promoteUser() async {
    if (_emailController.text.isEmpty) return;

    setState(() => _isLoading = true);

    try {
      // 1. Trouver l'utilisateur par son email
      final querySnapshot = await FirebaseFirestore.instance
          .collection('users')
          .where('email', isEqualTo: _emailController.text.trim())
          .limit(1)
          .get();

      if (querySnapshot.docs.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Aucun utilisateur trouvé avec cet email."), backgroundColor: Colors.orange),
          );
        }
        return;
      }

      final userDoc = querySnapshot.docs.first;

      // 2. Mettre à jour son rôle
      await userDoc.reference.update({
        'role': 'admin',
        'hasAccess': true, // Donner l'accès par défaut
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Utilisateur promu Administrateur avec succès !"), backgroundColor: Colors.green),
        );
        _emailController.clear();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Erreur : $e"), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Promouvoir un Admin")),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            const Text("Attention : Cette action donne tous les droits d'administration à l'utilisateur.", style: TextStyle(color: Colors.red)),
            const SizedBox(height: 20),
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(labelText: "Email de l'utilisateur", border: OutlineInputBorder()),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _isLoading ? null : _promoteUser,
              child: _isLoading ? const CircularProgressIndicator() : const Text("PROMOUVOIR EN ADMIN"),
            ),
          ],
        ),
      ),
    );
  }
}
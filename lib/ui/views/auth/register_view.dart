import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../data/dto/auth_dtos.dart';
import '../../../../data/services/auth_service.dart';

class RegisterView extends StatefulWidget {
  final VoidCallback onSwitchToLogin;
  const RegisterView({super.key, required this.onSwitchToLogin});

  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      final authService = Provider.of<AuthService>(context, listen: false);
      await authService.signUp(RegisterDto(
        name: _nameController.text,
        email: _emailController.text,
        password: _passwordController.text,
      ));
      // La navigation est gérée automatiquement par l'AuthWrapper après une inscription réussie.
    } catch (e) {
      // Si l'inscription échoue, on reste sur la page et on affiche l'erreur.
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        // On retire le préfixe "Exception: " pour un affichage plus propre
        SnackBar(content: Text(e.toString().replaceAll("Exception: ", "")), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          // Côté visuel (Image)
          Expanded(
            child: Container(
              color: Colors.black,
              child: Center(
                child: Image.asset('assets/Tower.jpg', width: 300),
              ),
            ),
          ),
          // Côté Formulaire
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 80.0),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Inscription E-learning", style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 40),
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(labelText: "Nom complet", border: OutlineInputBorder()),
                      validator: (value) => (value?.isEmpty ?? true) ? "Veuillez entrer votre nom" : null,
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: _emailController,
                      decoration: const InputDecoration(labelText: "Email", border: OutlineInputBorder()),
                      validator: (value) {
                        if (value == null || value.isEmpty) return "Veuillez entrer un email";
                        if (!RegExp(r'\S+@\S+\.\S+').hasMatch(value)) return "Veuillez entrer un email valide";
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                        controller: _passwordController,
                        obscureText: true,
                        decoration: const InputDecoration(labelText: "Mot de passe", border: OutlineInputBorder()),
                        validator: (value) {
                          if (value == null || value.isEmpty) return "Veuillez entrer un mot de passe";
                          if (value.length < 6) return "Le mot de passe doit contenir au moins 6 caractères";
                          return null;
                        }),
                    const SizedBox(height: 30),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFFC107), padding: const EdgeInsets.all(20)),
                        onPressed: _isLoading ? null : _submit,
                        child: _isLoading
                            ? const CircularProgressIndicator(color: Colors.black)
                            : const Text("S'INSCRIRE", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextButton(
                      onPressed: widget.onSwitchToLogin,
                      child: const Text("Déjà un compte ? Se connecter"),
                    )
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
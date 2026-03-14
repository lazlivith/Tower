import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../data/services/auth_service.dart';

class RestrictedAccessView extends StatelessWidget {
  const RestrictedAccessView({super.key});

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
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 20,
                offset: const Offset(0, 10),
              )
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.lock_outline, size: 60, color: Color(0xFFFFC107)),
              const SizedBox(height: 24),
              const Text(
                "Accès Restreint",
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              const Text(
                "Votre compte a bien été créé, mais vous n'avez pas encore accès au contenu de la formation. Veuillez finaliser votre inscription pour débloquer toutes les fonctionnalités.",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.black54, height: 1.5),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFFC107),
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
                  textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                onPressed: () async {
                  // Remplacez par votre lien de paiement réel (Stripe Payment Link, PayPal, etc.)
                  final Uri paymentUrl = Uri.parse("https://buy.stripe.com/votre_lien_ici");
                  
                  if (await canLaunchUrl(paymentUrl)) {
                    await launchUrl(paymentUrl, mode: LaunchMode.externalApplication);
                  } else {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Impossible d'ouvrir le lien de paiement.")));
                    }
                  }
                },
                child: const Text("FINALISER MON INSCRIPTION"),
              ),
              const SizedBox(height: 20),
              TextButton(
                onPressed: () => Provider.of<AuthService>(context, listen: false).signOut(),
                child: const Text("Se déconnecter"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'data/models/formation_model.dart';
import 'data/services/auth_service.dart';
import 'data/services/notification_service.dart';
import 'firebase_options.dart';
import 'providers/formation_provider.dart';
import 'providers/portfolio_provider.dart';
import 'ui/views/auth/auth_wrapper.dart';
import 'ui/views/public/about_view.dart';
import 'ui/views/public/contact_view.dart';
import 'ui/views/public/formation_detail_view.dart';
import 'ui/views/public/formation_view.dart';
import 'ui/views/public/home_view.dart';
import 'ui/views/public/portfolio_view.dart';
import 'ui/views/public/publications_view.dart';
import 'ui/views/public/services_view.dart';
import 'ui/views/public/projects_selection_view.dart'; // Import de la nouvelle vue

void main() async {
  // Assurer l'initialisation des bindings Flutter
  WidgetsFlutterBinding.ensureInitialized();
  // Initialiser Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Initialisation des notifications push
  // On utilise un try-catch pour ne pas bloquer l'app si les notifs échouent (ex: sur le web sans sw.js)
  try {
    // Sur le web, cela nécessite un fichier firebase-messaging-sw.js dans le dossier web/
    await NotificationService().initialize();
  } catch (e) {
    debugPrint("Erreur lors de l'initialisation des notifications : $e");
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Fournit le service d'authentification à toute l'application
        ChangeNotifierProvider(
          create: (_) => AuthService(FirebaseAuth.instance, FirebaseFirestore.instance),
        ),
        // Fournit les données pour la page du portfolio
        ChangeNotifierProvider(
          create: (_) => PortfolioProvider(),
        ),
        // Fournit les données pour la page des formations
        ChangeNotifierProvider(create: (_) => FormationProvider()),
      ],
      child: MaterialApp(
        title: 'Tower Structure',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primaryColor: const Color(0xFFFFC107),
          scaffoldBackgroundColor: Colors.white,
          colorScheme: ColorScheme.fromSwatch().copyWith(
            primary: const Color(0xFFFFC107),
            secondary: Colors.black,
          ),
        ),
        // La route initiale est la page d'accueil du site vitrine
        initialRoute: '/',
        // Définition des routes de l'application
        routes: {
          '/': (context) => const HomeView(),
          '/services': (context) => const ServicesView(),
          '/portfolio': (context) => const PortfolioView(),
          '/publications': (context) => const PublicationsView(),
          '/contact': (context) => const ContactView(),
          '/projets': (context) => const ProjectsSelectionView(), // Nouvelle route
          '/about': (context) => const AboutView(),
          '/formations': (context) => const FormationView(),
          // La route '/dashboard' est protégée par AuthWrapper
          // Il gère l'affichage de l'écran de connexion ou du tableau de bord
          '/dashboard': (context) => const AuthWrapper(),
        },
        onGenerateRoute: (settings) {
          // Gérer les routes dynamiques comme les détails de formation
          if (settings.name == '/formation_detail') {
            final args = settings.arguments as Map<String, dynamic>?;
            if (args != null && args.containsKey('formation')) {
              final formation = args['formation'] as Formation;
              return MaterialPageRoute(
                builder: (context) => FormationDetailView(formation: formation),
              );
            }
          }
          // Retourner null si la route n'est pas gérée ici
          return null;
        },
      ),
    );
  }
}
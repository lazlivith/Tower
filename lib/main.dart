import 'package:flutter/material.dart';
import 'ui/views/home_view.dart';
import 'ui/views/services_view.dart';
import 'ui/views/portfolio_view.dart';
import 'ui/views/contact_view.dart';
import 'ui/views/about_view.dart';
import 'ui/views/formation_view.dart';
import 'ui/views/formation_detail_view.dart';
import 'ui/views/project_detail_view.dart';
import 'ui/widgets/hero_menu.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TowerStructure',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0D47A1),
          secondary: const Color(0xFFFF6B00),
        ),
        scaffoldBackgroundColor: const Color(0xFFF5F5F5),
        useMaterial3: true,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const AppShell(child: HomeView(), route: '/'),
        '/services': (context) => const AppShell(child: ServicesView(), route: '/services'),
        '/portfolio': (context) => const AppShell(child: PortfolioScreen(), route: '/portfolio'),
        '/formations': (context) => const AppShell(child: FormationView(), route: '/formations'),
        '/about': (context) => const AppShell(child: AboutView(), route: '/about'),
        '/contact': (context) => const AppShell(child: ContactView(), route: '/contact'),
      },
      onGenerateRoute: (settings) {
        if (settings.name == '/formation_detail' && settings.arguments is Map) {
          final args = settings.arguments as Map;
          return MaterialPageRoute(
            builder: (context) => AppShell(
              child: FormationDetailView(formation: args['formation']),
              route: '/formations',
            ),
          );
        }
        if (settings.name == '/project_detail' && settings.arguments is Map) {
          final args = settings.arguments as Map;
          return MaterialPageRoute(
            builder: (context) => AppShell(
              child: ProjectDetailView(projet: args['projet']),
              route: '/portfolio',
            ),
          );
        }
        return null;
      },
    );
  }
}

class AppShell extends StatelessWidget {
  final Widget child;
  final String route;
  const AppShell({super.key, required this.child, required this.route});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: route == '/', // Transparent pour l'accueil uniquement
      appBar: HeroMenu(currentRoute: route),
      body: child,
    );
  }
}

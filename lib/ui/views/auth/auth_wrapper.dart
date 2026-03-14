import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../data/services/auth_service.dart';
import '../../../data/models/app_user_model.dart';
import '../dashboard/dashboard_main_view.dart'; // Assurez-vous que ce fichier existe
import 'login_view.dart';
import 'register_view.dart';
import 'restricted_access_view.dart';

/// Ce widget écoute l'état d'authentification et affiche soit
/// l'écran d'authentification, soit le tableau de bord principal.
class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    final appUser = authService.appUser;

    if (appUser == null) {
      // L'utilisateur n'est pas connecté, on affiche l'écran d'authentification.
      return const AuthenticateScreen();
    } else {
      // L'utilisateur est connecté. On vérifie son rôle et ses droits d'accès.
      final bool isAdmin = appUser.role == UserRole.admin;
      final bool hasAccess = appUser.hasAccess;

      if (isAdmin || hasAccess) {
        // Si c'est un admin ou si l'étudiant a payé, on affiche le dashboard.
        return DashboardMainView(userRole: appUser.role);
      } else {
        // Sinon, on affiche un message d'accès restreint.
        return const RestrictedAccessView();
      }
    }
  }
}

/// Ce widget gère l'affichage et le basculement entre les écrans
/// de connexion (LoginView) et d'inscription (RegisterView).
class AuthenticateScreen extends StatefulWidget {
  const AuthenticateScreen({super.key});

  @override
  State<AuthenticateScreen> createState() => _AuthenticateScreenState();
}

class _AuthenticateScreenState extends State<AuthenticateScreen> {
  // Par défaut, on affiche la page de connexion.
  bool _showLoginPage = true;

  /// Inverse l'état pour basculer entre les deux vues.
  void toggleView() {
    setState(() => _showLoginPage = !_showLoginPage);
  }

  @override
  Widget build(BuildContext context) {
    if (_showLoginPage) {
      return LoginView(onSwitchToRegister: toggleView);
    } else {
      return RegisterView(onSwitchToLogin: toggleView);
    }
  }
}
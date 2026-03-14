import 'dart:io';
import '../models/formation_model.dart';
import '../services/api_service.dart';

class FormationRepository {
  final ApiService _apiService;

  // Injection de dépendance pour faciliter les tests
  FormationRepository({ApiService? apiService})
      : _apiService = apiService ?? ApiService();

  /// Récupère la liste des formations avec gestion d'erreurs
  Future<List<Formation>> getFormations() async {
    try {
      return await _apiService.getFormations();
    } on SocketException {
      throw Exception("Aucune connexion internet. Impossible de charger les formations.");
    } catch (e) {
      // Ici, vous pouvez logger l'erreur vers un service comme Crashlytics/Sentry
      throw Exception("Erreur inattendue lors du chargement des formations : $e");
    }
  }
}
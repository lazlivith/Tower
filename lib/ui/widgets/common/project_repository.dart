import 'dart:io';
import '../../../data/models/projet_model.dart';
import '../../../data/services/api_service.dart';

class ProjectRepository {
  final ApiService _apiService;

  // Injection de dépendance optionnelle (utile pour les tests)
  ProjectRepository({ApiService? apiService}) 
      : _apiService = apiService ?? ApiService();

  Future<List<Projet>> getAllProjects() async {
    try {
      return await _apiService.getProjects();
    } on SocketException {
      throw Exception("Pas de connexion internet. Veuillez vérifier votre réseau.");
    } catch (e) {
      // On relance l'erreur avec un message générique si ce n'est pas une erreur réseau connue
      throw Exception("Erreur lors de la récupération des projets : $e");
    }
  }

  Future<Projet> getProjectDetails(int id) async {
    try {
      return await _apiService.getProjectById(id);
    } on SocketException {
      throw Exception("Pas de connexion internet.");
    } catch (e) {
      throw Exception("Impossible de charger le projet : $e");
    }
  }
}
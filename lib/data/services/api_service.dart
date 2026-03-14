import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/formation_model.dart';
import '../models/projet_model.dart';

class ApiService {
  // Remplacez par l'URL de base de votre backend Django
  // ex: "http://127.0.0.1:8000/api" ou "https://api.towerstructure.com/v1"
  static const String _baseUrl = "http://127.0.0.1:8000/api";

  /// Récupère la liste des formations depuis le backend.
  Future<List<Formation>> getFormations() async {
    try {
      final response = await http.get(Uri.parse('$_baseUrl/formations/'));

      if (response.statusCode == 200) {
        // La requête a réussi. On décode le JSON.
        // On utilise utf8.decode pour gérer correctement les accents.
        final List<dynamic> jsonData = json.decode(utf8.decode(response.bodyBytes));
        
        // On transforme la liste de JSON en liste d'objets Formation.
        return jsonData.map((json) => Formation.fromJson(json)).toList();
      } else {
        // Si le serveur retourne une erreur.
        throw Exception('Échec du chargement des formations. Code: ${response.statusCode}');
      }
    } catch (e) {
      // Si une erreur réseau ou autre se produit.
      throw Exception('Échec du chargement des formations: $e');
    }
  }

  /// Récupère la liste des projets (Portfolio) depuis le backend.

  Future<List<Projet>> getProjects() async {
    try {
      final response = await http.get(Uri.parse('$_baseUrl/projects/'));

      if (response.statusCode == 200) {
        final List<dynamic> jsonData = json.decode(utf8.decode(response.bodyBytes));
        return jsonData.map((json) => Projet.fromJson(json)).toList();
      } else {
        throw Exception('Échec du chargement des projets. Code: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Échec du chargement des projets: $e');
    }
  }

  /// Récupère un projet spécifique par son ID.
  Future<Projet> getProjectById(int id) async {
    try {
      final response = await http.get(Uri.parse('$_baseUrl/projects/$id/'));

      if (response.statusCode == 200) {
        final jsonData = json.decode(utf8.decode(response.bodyBytes));
        return Projet.fromJson(jsonData);
      } else {
        throw Exception('Échec du chargement du projet. Code: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Échec du chargement du projet: $e');
    }
  }

  /// Envoie un message de contact.
  Future<void> sendContactMessage({
    required String name,
    required String email,
    required String subject,
    required String message,
  }) async {
    // L'URL doit pointer vers votre endpoint de contact réel
    final url = Uri.parse('$_baseUrl/contact/');
    final headers = {'Content-Type': 'application/json; charset=UTF-8'};
    final body = json.encode({
      'name': name,
      'email': email,
      'subject': subject,
      'message': message,
    });

    final response = await http.post(
      url,
      headers: headers,
      body: body,
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Erreur lors de l\'envoi du message');
    }
  }

  // D'autres méthodes API (postContactForm, etc.) pourront être ajoutées ici.
}
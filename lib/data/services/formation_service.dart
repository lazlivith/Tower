import '../models/formation_model.dart';
import 'api_service.dart'; // Importer le nouveau service API

class FormationService {
  final ApiService _apiService = ApiService();

  /// Récupère les formations via un véritable appel API.
  /// Renommez getFormationsFake en getFormations dans les vues qui l'utilisent.
  Future<List<Formation>> getFormations() async {
    // La logique de simulation est remplacée par un appel au service API.
    // La gestion des erreurs (try-catch) est maintenant dans ApiService.
    return await _apiService.getFormations();
  }

  // L'ancienne méthode getFormationsFake() peut être supprimée ou conservée pour les tests.
  Future<List<Formation>> getFormationsFake() async {
    // Simule un délai réseau
    await Future.delayed(const Duration(seconds: 1));
    return [
      Formation(
        id: 1,
        titre: 'BIM pour ingénieurs',
        description: 'Introduction au BIM et ses applications en ingénierie.',
        imageUrl: 'https://images.unsplash.com/photo-1541829070764-84a7d30dee6b?auto=format&fit=crop&w=400&q=80',
        prix: 299,
        progression: 60,
        competences: ['BIM', 'Ingénierie'],
      ),
      Formation(
        id: 2,
        titre: 'Eurocodes avancés',
        description: 'Maîtrisez les Eurocodes pour vos projets de structure.',
        imageUrl: 'https://images.unsplash.com/photo-1464983953574-0892a716854b?auto=format&fit=crop&w=400&q=80',
        prix: 399,
        progression: 80,
        competences: ['Eurocodes', 'Structure'],
      ),
      // Ajoutez d’autres formations fictives si besoin
    ];
  }
}
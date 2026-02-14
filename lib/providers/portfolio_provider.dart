import '../data/models/projet_model.dart';

class PortfolioProvider {
  // Simule l'appel API asynchrone
  Future<List<Projet>> getProjets({String category = 'Tous'}) async {
    await Future.delayed(const Duration(seconds: 1)); // Simulation latence
    
    // Utilisation des collections (Chap 7.1)
    final allProjets = [
      Projet(
        id: 1,
        titre: "Résidence Tower A",
        description: "Construction d'un immeuble R+5 avec calcul de structure béton armé.",
        imageUrl: "https://via.placeholder.com/400x300",
        categorie: "Bâtiment",
      ),
      Projet(
        id: 2,
        titre: "Pont de la Paix",
        description: "Étude et réalisation d'un ouvrage d'art en zone urbaine.",
        imageUrl: "https://via.placeholder.com/400x300",
        categorie: "Génie Civil",
      ),
    ];

    if (category != 'Tous') {
      return allProjets.where((p) => p.categorie == category).toList();
    }
    return allProjets;
  }
}
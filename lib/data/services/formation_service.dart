import '../models/formation_model.dart';

class FormationService {
  // Simule l'appel API vers Django
  Future<List<Formation>> getFormationsFake() async {
    await Future.delayed(const Duration(seconds: 2)); // Simule le temps de charge
    return [
      Formation(
        id: 1,
        titre: "Maîtrise de Graitec OMD",
        description: "Apprenez le dimensionnement des structures béton armé.",
        imageUrl: "assets/images/graitec.jpg",
        prix: 150.0,
        competences: ["Calcul de structures", "Normes Eurocodes"],
        progression: 0.35,
        programme: [
          {"titre": "Module 1 : Introduction", "duree": "2h"},
          {"titre": "Module 2 : Modélisation des charges", "duree": "4h"},
          {"titre": "Module 3 : Analyse des résultats", "duree": "3h"},
        ],
      ),
      Formation(
        id: 2,
        titre: "Revit Structure Avancé",
        description: "Maîtrisez la modélisation BIM et la collaboration.",
        imageUrl: "assets/images/revit.jpg",
        prix: 200.0,
        competences: ["BIM", "Revit", "Collaboration"],
        progression: 0.0,
        programme: [
          {"titre": "Module 1 : Interface Revit", "duree": "1h"},
          {"titre": "Module 2 : Familles paramétriques", "duree": "5h"},
          {"titre": "Module 3 : Export IFC", "duree": "2h"},
        ],
      ),
      Formation(
        id: 3,
        titre: "Eurocodes 2 : Béton Armé",
        description: "Comprendre et appliquer les normes européennes pour le béton.",
        imageUrl: "assets/images/eurocode.jpg",
        prix: 120.0,
        competences: ["Eurocodes", "Béton", "Réglementation"],
        progression: 0.0,
        programme: [
          {"titre": "Module 1 : Principes de l'EC2", "duree": "3h"},
          {"titre": "Module 2 : ELU et ELS", "duree": "4h"},
          {"titre": "Module 3 : Ferraillage des poutres", "duree": "4h"},
        ],
      ),
    ];
  }
}
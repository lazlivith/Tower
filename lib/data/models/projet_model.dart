class Projet {
  final int id;
  final String titre;
  final String description;
  final String imageUrl;
  final String categorie; // ex: 'Bâtiment', 'Génie Civil'
  final bool estTermine;

  // Utilisation des Paramètres Nommés (Named Parameters - Chap 3.2.2)
  Projet({
    required this.id,
    required this.titre,
    required this.description,
    required this.imageUrl,
    required this.categorie,
    this.estTermine = true,
  });

  // Pour le futur dev Backend : Factory pour transformer le JSON
  factory Projet.fromJson(Map<String, dynamic> json) {
    return Projet(
      id: json['id'],
      titre: json['titre'],
      description: json['description'],
      imageUrl: json['image_url'],
      categorie: json['categorie'],
    );
  }
}
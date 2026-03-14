class Projet {
  final int id;
  final String titre;
  final String categorie; // ex: 'Bâtiment', 'Génie Civil'
  final String imageUrl;
  final String description;
  final String? client;
  final int? annee;
  final bool estTermine;

  Projet({
    required this.id,
    required this.titre,
    required this.categorie,
    required this.imageUrl,
    required this.description,
    this.client,
    this.annee,
    this.estTermine = true,
  });

  factory Projet.fromJson(Map<String, dynamic> json) {
    return Projet(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()) ?? 0,
      titre: json['titre'] ?? json['title'] ?? '',
      categorie: json['categorie'] ?? json['category'] ?? '',
      imageUrl: json['image_url'] ?? '',
      description: json['description'] ?? '',
      client: json['client'],
      annee: json['annee'] ?? json['year'],
      estTermine: json['estTermine'] ?? true,
    );
  }
}
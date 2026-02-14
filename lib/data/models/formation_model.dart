class Formation {
  final int id;
  final String titre;
  final String description;
  final String imageUrl;
  final double prix;
  final double progression; // 0.0 à 1.0
  final List<String> competences;
  final List<Map<String, String>> programme;

  Formation({
    required this.id,
    required this.titre,
    required this.description,
    required this.imageUrl,
    required this.prix,
    this.progression = 0.0,
    required this.competences,
    this.programme = const [],
  });

  // Cette fonction sera utilisée quand Django enverra le JSON
  factory Formation.fromJson(Map<String, dynamic> json) {
    return Formation(
      id: json['id'],
      titre: json['titre'],
      description: json['description'],
      imageUrl: json['image_url'],
      prix: double.parse(json['prix'].toString()),
      progression: json['progression'] ?? 0.0,
      competences: List<String>.from(json['competences']),
      programme: (json['programme'] as List<dynamic>?)
              ?.map((e) => Map<String, String>.from(e))
              .toList() ?? [],
    );
  }
}
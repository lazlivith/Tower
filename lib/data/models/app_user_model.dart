import 'package:cloud_firestore/cloud_firestore.dart';

enum UserRole { admin, student, instructor }

class AppUser {
  final String uid;
  final String email;
  final String? name;
  final String? profilePic;
  final UserRole role;
  final bool hasAccess; // Accès au dashboard après achat
  final List<String> assignedCourses; // Pour les encadreurs : liste des IDs ou Noms de cours

  AppUser({
    required this.uid,
    required this.email,
    this.name,
    this.profilePic,
    required this.role,
    this.hasAccess = false,
    this.assignedCourses = const [],
  });

  // Convertit un document Firestore en objet AppUser
  factory AppUser.fromFirestore(DocumentSnapshot<Map<String, dynamic>> snapshot) {
    final data = snapshot.data()!;
    
    UserRole parsedRole = UserRole.student;
    final roleStr = data['role'] as String? ?? 'student'; // Valeur par défaut
    if (roleStr == 'admin') parsedRole = UserRole.admin;
    if (roleStr == 'instructor') parsedRole = UserRole.instructor;

    return AppUser(
      uid: snapshot.id,
      email: data['email'] ?? '',
      name: data['name'] ?? 'Utilisateur',
      profilePic: data['profilePic'], // Peut rester null
      role: parsedRole,
      hasAccess: data['hasAccess'] ?? false,
      assignedCourses: List<String>.from(data['assignedCourses'] ?? []),
    );
  }

  // Convertit un objet AppUser en Map pour Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'email': email,
      'name': name,
      'profilePic': profilePic,
      'role': role.name, // 'admin' ou 'student'
      'hasAccess': hasAccess,
      'assignedCourses': assignedCourses,
    };
  }
}
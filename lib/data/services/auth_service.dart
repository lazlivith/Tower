import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart' as firebase;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../dto/auth_dtos.dart';
import '../models/app_user_model.dart';

class AuthService extends ChangeNotifier {
  final firebase.FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;

  AppUser? _appUser;
  AppUser? get appUser => _appUser;

  AuthService(this._firebaseAuth, this._firestore) {
    _firebaseAuth.authStateChanges().listen(_onAuthStateChanged);
  }

  /// Écoute les changements d'état de l'authentification Firebase
  Future<void> _onAuthStateChanged(firebase.User? firebaseUser) async {
    if (firebaseUser == null) {
      _appUser = null;
    } else {
      // L'utilisateur est connecté, on récupère ses infos depuis Firestore
      _appUser = await _getUserProfile(firebaseUser.uid);
    }
    notifyListeners();
  }

  /// Récupère le profil utilisateur (avec son rôle) depuis Firestore
  Future<AppUser?> _getUserProfile(String uid) async {
    try {
      // Utilisation d'un délai d'attente (timeout) pour éviter les hangs sur réseau instable
      final snapshot = await _firestore.collection('users').doc(uid).get().timeout(
        const Duration(seconds: 5),
      );
      if (snapshot.exists) {
        return AppUser.fromFirestore(snapshot);
      } else {
        debugPrint("ALERTE: Document Firestore inexistant pour l'UID: $uid");
      }
    } catch (e) {
      debugPrint("Erreur lors de la récupération du profil: $e");
    }
    return null;
  }

  /// Inscription d'un nouvel utilisateur
  Future<void> signUp(RegisterDto dto) async {
    try {
      // 1. Créer l'utilisateur dans Firebase Auth
      final userCredential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: dto.email,
        password: dto.password,
      );
      final firebaseUser = userCredential.user;
      if (firebaseUser == null) throw Exception("L'utilisateur Firebase n'a pas été créé.");

      // 2. Créer le document utilisateur dans Firestore de manière sécurisée
      // On utilise la logique demandée : merge: true et serverTimestamp
      await _firestore.collection('users').doc(firebaseUser.uid).set({
        'email': dto.email,
        'name': dto.name,
        'role': 'student', // Rôle par défaut forcé (sécurité)
        'hasAccess': false, // Accès bloqué par défaut
        'assignedCourses': [], // Liste vide par défaut
        'createdAt': FieldValue.serverTimestamp(),
        'profilePic': null,
      }, SetOptions(merge: true));
    } on firebase.FirebaseAuthException catch (e) {
      String message = "Une erreur est survenue.";
      if (e.code == 'email-already-in-use') {
        message = "Cet email est déjà utilisé par un autre compte.";
      } else if (e.code == 'weak-password') {
        message = "Le mot de passe est trop faible.";
      } else if (e.code == 'invalid-email') {
        message = "L'adresse email est invalide.";
      }
      throw Exception(message);
    }
  }

  /// Connexion d'un utilisateur existant
  Future<void> signIn(LoginDto dto) async {
    try {
      // NETTOYAGE CRITIQUE
      final cleanEmail = dto.email.trim();
      final cleanPassword = dto.password.trim();

      debugPrint("TENTATIVE: Email: '$cleanEmail' | Pass: '$cleanPassword'");

      final userCredential = await _firebaseAuth.signInWithEmailAndPassword(
        email: cleanEmail, 
        password: cleanPassword
      );
      
      // Si on arrive ici, Auth a réussi.
      debugPrint("AUTH SUCCESS: UID = ${userCredential.user?.uid}");
      
      // RECUPERATION DU ROLE VIA LES CLAIMS
      // On force le rafraîchissement du token pour obtenir les nouveaux claims
      final idTokenResult = await userCredential.user!.getIdTokenResult(true);
      final String? roleFromToken = idTokenResult.claims?['role'];

      debugPrint("DEBUG: Rôle détecté dans le Token: $roleFromToken");

      // Récupérer le profil utilisateur
      _appUser = await _getUserProfile(userCredential.user!.uid);
      
      // Si on a un rôle dans le token, on convertit et met à jour le profil
      if (roleFromToken != null && _appUser != null) {
        // Convertir le string en UserRole enum
        UserRole parsedRole = UserRole.student;
        if (roleFromToken == 'admin') parsedRole = UserRole.admin;
        if (roleFromToken == 'instructor') parsedRole = UserRole.instructor;
        
        _appUser = AppUser(
          uid: _appUser!.uid,
          email: _appUser!.email,
          name: _appUser!.name,
          role: parsedRole,
          hasAccess: _appUser!.hasAccess,
          assignedCourses: _appUser!.assignedCourses,
          profilePic: _appUser!.profilePic,
        );
      }
      
      notifyListeners();

    } on firebase.FirebaseAuthException catch (e) {
      debugPrint("DEBUG: Erreur Auth : ${e.code} - ${e.message}");
      String message = "Une erreur de connexion est survenue.";
      // Le code 'invalid-credential' est générique pour des raisons de sécurité.
      if (e.code == 'invalid-credential') {
        message = "L'email ou le mot de passe est incorrect.";
      } else if (e.code == 'user-disabled') {
        message = "Ce compte a été désactivé.";
      } else if (e.code == 'invalid-email') {
        message = "L'adresse email est invalide.";
      }
      throw Exception(message);
    }
  }

  /// Déconnexion
  Future<void> signOut() async {
    await _firebaseAuth.signOut();
  }

  /// Recharge les données de l'utilisateur depuis Firestore et notifie les écouteurs.
  Future<void> refreshUser() async {
    final firebaseUser = _firebaseAuth.currentUser;
    if (firebaseUser != null) {
      try {
        final userDoc = await _firestore.collection('users').doc(firebaseUser.uid).get();
        if (userDoc.exists) {
          _appUser = AppUser.fromFirestore(userDoc);
          notifyListeners();
        }
      } catch (e) {
        debugPrint("Erreur lors du rafraîchissement de l'utilisateur: $e");
      }
    }
  }

  /// Envoie un lien de réinitialisation à une adresse email donnée (pour l'écran de connexion).
  Future<void> sendPasswordResetLink(String email) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email);
    } on firebase.FirebaseAuthException catch (e) {
      // Le SDK client de Firebase ne révèle pas si un email existe pour des raisons de sécurité.
      // Il peut lever une exception pour un email mal formaté.
      if (e.code == 'invalid-email') {
        throw Exception("L'adresse email est mal formatée.");
      }
      throw Exception("Une erreur est survenue lors de l'envoi de l'email.");
    }
  }

  /// Envoie un email de réinitialisation de mot de passe à l'utilisateur actuel.
  Future<void> sendPasswordResetEmail() async {
    final firebaseUser = _firebaseAuth.currentUser;
    if (firebaseUser != null && firebaseUser.email != null) {
      try {
        await _firebaseAuth.sendPasswordResetEmail(email: firebaseUser.email!);
      } on firebase.FirebaseAuthException catch (e) {
        throw Exception(e.message);
      }
    } else {
      throw Exception("Aucun utilisateur connecté ou email non disponible.");
    }
  }
}

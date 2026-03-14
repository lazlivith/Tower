import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../../../../data/services/imgbb_service.dart';

class ProfileLogic {
  final ImgBBService _imgBBService = ImgBBService();

  /// Met à jour la photo de profil de l'utilisateur.
  ///
  /// Prend les bytes du fichier et son nom, l'upload sur ImgBB,
  /// puis met à jour le document utilisateur dans Firestore avec la nouvelle URL.
  Future<void> updateProfilePicture(Uint8List fileBytes, String fileName) async {
    // 1. Appel sécurisé au service ImgBB
    final String? uploadedUrl = await _imgBBService.uploadImage(fileBytes, fileName);

    // 2. Vérification
    if (uploadedUrl == null) {
      debugPrint("Erreur : L'image n'a pas pu être hébergée.");
      throw Exception("L'upload de l'image a échoué.");
    }

    // 3. Mise à jour Firestore (uniquement si l'utilisateur est connecté)
    final String? uid = FirebaseAuth.instance.currentUser?.uid;
    
    if (uid != null) {
      try {
        await FirebaseFirestore.instance.collection('users').doc(uid).update({
          'profilePic': uploadedUrl,
          'updatedAt': FieldValue.serverTimestamp(),
        });
        debugPrint("Profil mis à jour avec l'URL : $uploadedUrl");
      } catch (e) {
        debugPrint("Erreur Firestore : $e");
        throw Exception("La mise à jour du profil a échoué.");
      }
    }
  }

  /// Met à jour le nom de l'utilisateur dans Firestore.
  Future<void> updateUserName(String newName) async {
    final String? uid = FirebaseAuth.instance.currentUser?.uid;

    if (uid != null) {
      try {
        await FirebaseFirestore.instance.collection('users').doc(uid).update({
          'name': newName,
          'updatedAt': FieldValue.serverTimestamp(),
        });
        debugPrint("Nom d'utilisateur mis à jour.");
      } catch (e) {
        debugPrint("Erreur Firestore lors de la mise à jour du nom : $e");
        throw Exception("La mise à jour du nom a échoué.");
      }
    }
  }
}
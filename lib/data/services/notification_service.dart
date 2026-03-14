import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

class NotificationService {
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;

  Future<void> initialize() async {
    try {
      // 1. Demander la permission (critique pour iOS)
      NotificationSettings settings = await _firebaseMessaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      if (settings.authorizationStatus == AuthorizationStatus.authorized) {
        debugPrint('Permission de notification accordée');
        
        // 2. S'abonner au sujet global pour les nouvelles formations
        // Note: subscribeToTopic peut ne pas être supporté sur le web selon la version SDK
        if (!kIsWeb) {
          await _firebaseMessaging.subscribeToTopic('new_formations');
          debugPrint('Abonné au sujet "new_formations"');
        }
      } else {
        debugPrint('Permission de notification refusée');
      }

      // 3. Écouter les messages en premier plan (Optionnel : pour afficher une SnackBar par ex)
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        debugPrint('Message reçu: ${message.notification?.title}');
      });
    } catch (e) {
      debugPrint("Erreur NotificationService: $e");
    }
  }
}
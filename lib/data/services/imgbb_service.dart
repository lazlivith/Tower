import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ImgBBService {
  // TODO: Remplacez par votre véritable clé API ImgBB
  final String _apiKey = "VOTRE_CLÉ_API_IMGBB_ICI"; 

  Future<String?> uploadImage(Uint8List fileBytes, String fileName) async {
    if (_apiKey == "VOTRE_CLÉ_API_IMGBB_ICI") {
      debugPrint("Erreur: La clé API ImgBB n'est pas configurée.");
      return null;
    }
    try {
      final uri = Uri.parse('https://api.imgbb.com/1/upload?key=$_apiKey');
      final request = http.MultipartRequest('POST', uri);
      
      request.files.add(
        http.MultipartFile.fromBytes('image', fileBytes, filename: fileName),
      );

      final response = await request.send();
      if (response.statusCode == 200) {
        final responseData = await response.stream.bytesToString();
        final json = jsonDecode(responseData);
        return json['data']['url']; // Voici l'URL directe de l'image
      }
    } catch (e) {
      debugPrint("Erreur upload ImgBB: $e");
    }
    return null;
  }
}
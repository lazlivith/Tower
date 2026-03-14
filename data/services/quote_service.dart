import 'package:cloud_firestore/cloud_firestore.dart';

class QuoteService {
  final _quotesRef = FirebaseFirestore.instance.collection('quotes');

  Future<void> sendQuoteRequest({
    required String service,
    required String name,
    required String email,
    required String details,
  }) async {
    await _quotesRef.add({
      'service': service,
      'name': name,
      'email': email,
      'details': details,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }
}
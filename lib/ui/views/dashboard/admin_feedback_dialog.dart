import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

void showFeedbackDialog(BuildContext context, String submissionId) {
  final TextEditingController feedbackController = TextEditingController();
  double rating = 5.0; // Note par défaut sur 10

  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text("Correction du Projet"),
      content: StatefulBuilder(
        builder: (BuildContext context, StateSetter setState) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: feedbackController,
                maxLines: 4,
                decoration: const InputDecoration(
                  hintText: "Entrez vos remarques techniques...",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              Text("Note globale : ${rating.toStringAsFixed(0)}/10"),
              Slider(
                value: rating,
                min: 0,
                max: 10,
                divisions: 10,
                label: rating.toStringAsFixed(0),
                activeColor: const Color(0xFFFFC107),
                onChanged: (val) {
                  setState(() {
                    rating = val;
                  });
                },
              ),
            ],
          );
        },
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text("Annuler")),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: Colors.black),
          onPressed: () async {
            await FirebaseFirestore.instance
                .collection('submissions')
                .doc(submissionId)
                .update({
              'feedback': feedbackController.text,
              'rating': rating,
              'status': 'Corrigé',
              'correctedAt': FieldValue.serverTimestamp(),
            });
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Feedback envoyé avec succès !"), backgroundColor: Colors.green),
            );
          },
          child: const Text("ENVOYER LA CORRECTION"),
        ),
      ],
    ),
  );
}
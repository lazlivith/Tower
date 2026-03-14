import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class InstructorManagementView extends StatelessWidget {
  const InstructorManagementView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestion des Encadreurs'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: ElevatedButton.icon(
          icon: const Icon(Icons.add),
          label: const Text('Ajouter un encadreur'),
          onPressed: () {
            showDialog(
              context: context,
              builder: (context) => const CreateInstructorDialog(),
            );
          },
        ),
      ),
    );
  }
}

class CreateInstructorDialog extends StatefulWidget {
  const CreateInstructorDialog({super.key});

  @override
  State<CreateInstructorDialog> createState() => _CreateInstructorDialogState();
}

class _CreateInstructorDialogState extends State<CreateInstructorDialog> {
  final _emailController = TextEditingController();
  final List<String> _selectedCourseIds = [];

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("Ajouter un Encadreur Expert"),
      content: SizedBox(
        width: 500,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: "Email de l'encadreur",
                prefixIcon: Icon(Icons.email_outlined),
              ),
            ),
            const SizedBox(height: 20),
            const Text("Assigner des cours :", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            SizedBox(
              height: 200,
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance.collection('courses').snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const CircularProgressIndicator();
                  return ListView(
                    children: snapshot.data!.docs.map((doc) {
                      final data = doc.data() as Map<String, dynamic>;
                      final String courseId = doc.id;
                      final String title = data['title'] ?? 'Sans titre';
                      return CheckboxListTile(
                        title: Text(title),
                        activeColor: const Color(0xFFFFC107),
                        value: _selectedCourseIds.contains(courseId),
                        onChanged: (bool? selected) {
                          setState(() {
                            if (selected == true) {
                              _selectedCourseIds.add(courseId);
                            } else {
                              _selectedCourseIds.remove(courseId);
                            }
                          });
                        },
                      );
                    }).toList(),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text("Annuler")),
        ElevatedButton(
          onPressed: _saveInstructor,
          child: const Text("CRÉER LE COMPTE"),
        ),
      ],
    );
  }

  Future<void> _saveInstructor() async {
    if (_emailController.text.isEmpty || _selectedCourseIds.isEmpty) return;
    try {
      await FirebaseFirestore.instance.collection('users').add({
        'email': _emailController.text.trim(),
        'role': 'instructor',
        'assignedCourses': _selectedCourseIds,
        'createdAt': FieldValue.serverTimestamp(),
      });
      for (String courseId in _selectedCourseIds) {
        await FirebaseFirestore.instance.collection('courses').doc(courseId).update({
          'instructorEmail': _emailController.text.trim(),
        });
      }
      Navigator.pop(context);
    } catch (e) {
      debugPrint("Erreur lors de la création : $e");
    }
  }
}

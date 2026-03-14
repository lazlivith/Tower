import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminMeetingManagerView extends StatefulWidget {
  const AdminMeetingManagerView({super.key});

  @override
  State<AdminMeetingManagerView> createState() => _AdminMeetingManagerViewState();
}

class _AdminMeetingManagerViewState extends State<AdminMeetingManagerView> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _linkCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  DateTime _selectedDate = DateTime.now();

  Future<void> _addMeeting() async {
    if (!_formKey.currentState!.validate()) return;

    await FirebaseFirestore.instance.collection('meetings').add({
      'title': _titleCtrl.text,
      'link': _linkCtrl.text,
      'description': _descCtrl.text,
      'date': Timestamp.fromDate(_selectedDate),
      'createdAt': FieldValue.serverTimestamp(),
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Réunion ajoutée !"), backgroundColor: Colors.green));
      _titleCtrl.clear();
      _linkCtrl.clear();
      _descCtrl.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Formulaire
            Expanded(
              flex: 1,
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Planifier une séance en ligne", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 20),
                    TextFormField(controller: _titleCtrl, decoration: const InputDecoration(labelText: "Titre du cours"), validator: (v) => v!.isEmpty ? "Requis" : null),
                    const SizedBox(height: 10),
                    TextFormField(controller: _linkCtrl, decoration: const InputDecoration(labelText: "Lien de la réunion (Teams, Zoom...)"), validator: (v) => v!.isEmpty ? "Requis" : null),
                    const SizedBox(height: 10),
                    TextFormField(controller: _descCtrl, decoration: const InputDecoration(labelText: "Description"), maxLines: 3),
                    const SizedBox(height: 10),
                    ListTile(
                      title: Text("Date: ${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year} à ${_selectedDate.hour}h${_selectedDate.minute.toString().padLeft(2,'0')}"),
                      trailing: const Icon(Icons.calendar_today),
                      onTap: () async {
                        final pickedDate = await showDatePicker(context: context, initialDate: _selectedDate, firstDate: DateTime.now(), lastDate: DateTime(2100));
                        if (pickedDate != null && mounted) {
                           final pickedTime = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(_selectedDate));
                           if(pickedTime != null) {
                             setState(() => _selectedDate = DateTime(pickedDate.year, pickedDate.month, pickedDate.day, pickedTime.hour, pickedTime.minute));
                           }
                        }
                      },
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(onPressed: _addMeeting, style: ElevatedButton.styleFrom(backgroundColor: Colors.black), child: const Text("AJOUTER LA SÉANCE")),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 40),
            // Liste
            Expanded(
              flex: 1,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Séances Programmées", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 20),
                  Expanded(
                    child: StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance.collection('meetings').orderBy('date').snapshots(),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) return const CircularProgressIndicator();
                        return ListView.builder(
                          itemCount: snapshot.data!.docs.length,
                          itemBuilder: (context, index) {
                            final doc = snapshot.data!.docs[index];
                            final data = doc.data() as Map<String, dynamic>;
                            final date = (data['date'] as Timestamp).toDate();
                            return Card(
                              child: ListTile(
                                leading: const Icon(Icons.video_call, color: Colors.blue),
                                title: Text(data['title'] ?? ''),
                                subtitle: Text("${date.day}/${date.month}/${date.year} ${date.hour}h${date.minute} - ${data['link']}"),
                                trailing: IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => doc.reference.delete()),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
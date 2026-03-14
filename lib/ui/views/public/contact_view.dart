import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:tower_structure/ui/widgets/common/common_banner.dart'; // Assurez-vous que le chemin est correct
import 'package:tower_structure/data/services/api_service.dart';
import '../../widgets/common/nav_bar.dart'; // Import NavBar
import '../../widgets/common/mobile_drawer.dart';

class ContactView extends StatefulWidget {
  const ContactView({super.key});

  @override
  State<ContactView> createState() => _ContactViewState();
}

class _ContactViewState extends State<ContactView> {
  final _formKey = GlobalKey<FormState>();
  final _apiService = ApiService();

  // Contrôleurs pour récupérer les valeurs des champs
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _subjectController = TextEditingController();
  final _messageController = TextEditingController();

  bool _isLoading = false;

  // ... (dispose des contrôleurs à ajouter plus tard)

  @override
  Widget build(BuildContext context) {
    return Scaffold( // Ajout du Scaffold
      appBar: const NavBar(), // Ajout de la NavBar
      endDrawer: const MobileDrawer(),
      body: SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. BANNIÈRE PRINCIPALE
          const CommonBanner(
            title: "Contactez-nous",
            subtitle: "Parlons de votre prochain défi technique"
          ),

          // 2. BLOC INFO RAPIDE & CALL TO ACTION
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 60, vertical: 40),
            child: Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: const [
                        Text('Call: ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24)),
                        Text('(+33) 1 23 45 67 89', 
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24, color: Color(0xFFFFC107))),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text("We Can't Wait to Make Your Ideas a Reality", 
                      style: TextStyle(fontSize: 16, color: Colors.grey)),
                  ],
                ),
                const Spacer(),
                OutlinedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.description_outlined),
                  label: const Text('ONLINE ESTIMATE FORM'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.black,
                    side: const BorderSide(color: Colors.black, width: 2),
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
                  ),
                ),
              ],
            ),
          ),

          // 3. SECTION PRINCIPALE (FORMULAIRE + FAQ + INFO)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 60, vertical: 20),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Colonne Formulaire
                Expanded(
                  flex: 3,
                  child: Container(
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, 10))
                      ],
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSectionTitle('Get In Touch'),
                          const SizedBox(height: 32),
                          _buildTextField('Your Name', Icons.person_outlined, controller: _nameController),
                          const SizedBox(height: 20),
                          _buildTextField('Your Email', Icons.email_outlined, controller: _emailController, isEmail: true),
                          const SizedBox(height: 20),
                          _buildTextField('Subject', Icons.topic_outlined, controller: _subjectController),
                          const SizedBox(height: 20),
                          _buildTextField('Message', Icons.message_outlined, controller: _messageController, maxLines: 5),
                          const SizedBox(height: 32),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : _submitForm,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.black,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 22),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                disabledBackgroundColor: Colors.grey.shade400,
                              ),
                              child: _isLoading
                                  ? const SizedBox(
                                      height: 24,
                                      width: 24,
                                      child: CircularProgressIndicator(strokeWidth: 3, color: Colors.white),
                                    )
                                  : const Text('SEND MESSAGE', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 40),
                // Colonne FAQ & Contact Info
                Expanded(
                  flex: 2,
                  child: Column(
                    children: [
                      // Bloc Contact Info Jaune
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(32),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFC107),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Contact Info', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22)),
                            const SizedBox(height: 24),
                            _buildInfoItem('Our Office', '123, Avenue du BTP, 75000 Paris', Icons.location_on),
                            _buildInfoItem('Open Hours', 'Lun - Ven: 9h - 18h', Icons.access_time),
                            _buildInfoItem('Email', 'contact@towerstructure.com', Icons.email),
                            const SizedBox(height: 16),
                            Row(
                              children: const [
                                Icon(Icons.facebook, size: 24),
                                SizedBox(width: 16),
                                FaIcon(FontAwesomeIcons.twitter, size: 22),
                                SizedBox(width: 16),
                                FaIcon(FontAwesomeIcons.linkedin, size: 22),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 40),
                      // Bloc FAQ
                      Container(
                        padding: const EdgeInsets.all(32),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            _FaqSectionHeader(),
                            SizedBox(height: 24),
                            _FaqItem(
                              question: "Délai pour un devis ?",
                              answer: "En général, sous 48h ouvrées après réception de votre demande complète.",
                            ),
                            _FaqItem(
                              question: "Types de structures ?",
                              answer: "Béton, métal, bois, génie civil et diagnostics structurels.",
                            ),
                            _FaqItem(
                              question: "Suivi de chantier ?",
                              answer: "Oui, nous proposons un accompagnement complet de l'étude à la réception.",
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 60),

          // 4. CARTE GOOGLE MAPS
          Stack(
            alignment: Alignment.center,
            children: [
              Container(
                height: 450,
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Colors.grey,
                  image: DecorationImage(
                    image: NetworkImage('https://maps.googleapis.com/maps/api/staticmap?center=Paris,France&zoom=13&size=1200x450&key=YOUR_API_KEY'),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              // Overlay pour simuler un marqueur ou info sur la carte
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10)],
                ),
                child: const Text("Retrouvez-nous au siège", style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ],
      ),
      ),
    );
  }

  // Helpers de construction
  Widget _buildSectionTitle(String title) {
    return Row(
      children: [
        Container(width: 6, height: 24, color: const Color(0xFFFFC107)),
        const SizedBox(width: 12),
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 24)),
      ],
    );
  }

  void _submitForm() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      try {
        await _apiService.sendContactMessage(
          name: _nameController.text,
          email: _emailController.text,
          subject: _subjectController.text,
          message: _messageController.text,
        );
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Message envoyé avec succès !"), backgroundColor: Colors.green),
        );
        _formKey.currentState!.reset();
        _nameController.clear();
        _emailController.clear();
        _subjectController.clear();
        _messageController.clear();
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Erreur: ${e.toString()}"), backgroundColor: Colors.red),
        );
      } finally {
        setState(() => _isLoading = false);
      }
    }
  }

  Widget _buildTextField(String label, IconData icon, {required TextEditingController controller, int maxLines = 1, bool isEmail = false}) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Ce champ ne peut pas être vide.';
        }
        if (isEmail && !RegExp(r'\S+@\S+\.\S+').hasMatch(value)) {
          return 'Veuillez entrer une adresse email valide.';
        }
        return null;
      },
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 20),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFFFC107), width: 2),
        ),
      ),
    );
  }

  Widget _buildInfoItem(String title, String content, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Colors.black87),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                Text(content, style: const TextStyle(fontSize: 14, color: Colors.black87)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FaqSectionHeader extends StatelessWidget {
  const _FaqSectionHeader();
  @override
  Widget build(BuildContext context) {
    return Row(
      children: const [
        Icon(Icons.help_outline, color: Color(0xFFFFC107)),
        SizedBox(width: 12),
        Text('FAQ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
      ],
    );
  }
}

class _FaqItem extends StatelessWidget {
  final String question;
  final String answer;
  const _FaqItem({required this.question, required this.answer});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(question, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.black)),
          const SizedBox(height: 6),
          Text(answer, style: const TextStyle(fontSize: 14, color: Colors.black54, height: 1.4)),
          const Divider(height: 30),
        ],
      ),
    );
  }
}
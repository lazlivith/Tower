import 'package:flutter/material.dart';

class Footer extends StatelessWidget {
  const Footer({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      color: const Color(0xFF1A1A1A), // Fond sombre pour le footer
      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
      child: Column(
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 800) {
                // Version Mobile : Colonne
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildBrandSection(textTheme, colorScheme),
                    const SizedBox(height: 32),
                    _buildLinksSection(textTheme),
                    const SizedBox(height: 32),
                    _buildContactSection(textTheme),
                  ],
                );
              } else {
                // Version Desktop : Row
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(flex: 2, child: _buildBrandSection(textTheme, colorScheme)),
                    Expanded(child: _buildLinksSection(textTheme)),
                    Expanded(child: _buildContactSection(textTheme)),
                  ],
                );
              }
            },
          ),
          const SizedBox(height: 48),
          const Divider(color: Colors.white24),
          const SizedBox(height: 24),
          // Copyright et Réseaux Sociaux
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 24,
            runSpacing: 16,
            children: [
              Text(
                "© 2024 TowerStructure. Tous droits réservés.",
                style: textTheme.bodySmall?.copyWith(color: Colors.white54),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _SocialIcon(icon: Icons.facebook),
                  const SizedBox(width: 16),
                  _SocialIcon(icon: Icons.camera_alt), // Instagram placeholder
                  const SizedBox(width: 16),
                  _SocialIcon(icon: Icons.business), // LinkedIn placeholder
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBrandSection(TextTheme textTheme, ColorScheme colorScheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "TowerStructure",
          style: textTheme.headlineSmall?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          "Excellence en ingénierie structurelle et formation technique pour les professionnels du BTP.",
          style: textTheme.bodyMedium?.copyWith(color: Colors.white70, height: 1.5),
        ),
      ],
    );
  }

  Widget _buildLinksSection(TextTheme textTheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Liens Rapides", style: textTheme.titleMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        _FooterLink(text: "Accueil"),
        _FooterLink(text: "Nos Services"),
        _FooterLink(text: "Portfolio"),
        _FooterLink(text: "Formation"),
        _FooterLink(text: "Contact"),
      ],
    );
  }

  Widget _buildContactSection(TextTheme textTheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Contact", style: textTheme.titleMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        _FooterLink(text: "contact@towerstructure.com", icon: Icons.email),
        _FooterLink(text: "+33 1 23 45 67 89", icon: Icons.phone),
        _FooterLink(text: "123 Avenue du BTP, Paris", icon: Icons.location_on),
      ],
    );
  }
}

class _FooterLink extends StatelessWidget {
  final String text;
  final IconData? icon;

  const _FooterLink({required this.text, this.icon});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, size: 16, color: Colors.white70),
            const SizedBox(width: 8),
          ],
          Text(
            text,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white70),
          ),
        ],
      ),
    );
  }
}

class _SocialIcon extends StatelessWidget {
  final IconData icon;

  const _SocialIcon({required this.icon});

  @override
  Widget build(BuildContext context) {
    return Icon(icon, color: Colors.white70, size: 20);
  }
}
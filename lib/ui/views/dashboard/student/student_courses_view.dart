import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../../../../data/models/formation_model.dart';
// import '../../../../data/services/formation_service.dart'; // Sera géré par un Provider
import '../../../../providers/formation_provider.dart'; // À créer
import '../../../widgets/common/async_state_widget.dart';

class StudentCoursesView extends StatelessWidget {
  const StudentCoursesView({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => FormationProvider()..fetchFormations(), // Crée et charge les données
      child: const _StudentCoursesViewContent(),
    );
  }
}

class _StudentCoursesViewContent extends StatelessWidget {
  const _StudentCoursesViewContent();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: Consumer<FormationProvider>(
        builder: (context, provider, child) {
          return AsyncStateWidget(
            isLoading: provider.isLoading,
            error: provider.error,
            onRetry: provider.fetchFormations,
            child: Builder(
              builder: (context) {
                final formations = provider.formations;
                if (formations.isEmpty) {
                  return const Center(
                    child: Text("Aucun cours disponible pour le moment."),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(24.0),
                  itemCount: formations.length,
                  itemBuilder: (context, index) {
                    return _CourseCard(formation: formations[index]);
                  },
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _CourseCard extends StatelessWidget {
  final Formation formation;
  const _CourseCard({required this.formation});

  @override
  Widget build(BuildContext context) {
    final bool isCompleted = formation.progression >= 1.0;
    final bool hasStarted = formation.progression > 0.0 && !isCompleted;

    return Card(
      margin: const EdgeInsets.only(bottom: 24.0),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      clipBehavior: Clip.antiAlias,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image
          SizedBox(
            width: 200,
            height: 180,
            child: CachedNetworkImage(
              imageUrl: formation.imageUrl,
              fit: BoxFit.cover,
              errorWidget: (context, url, error) => const Icon(Icons.error),
            ),
          ),
          // Details
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    formation.titre,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    formation.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: Colors.grey[600], fontSize: 14),
                  ),
                  const SizedBox(height: 16),
                  // Progress Bar
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: formation.progression,
                            minHeight: 8,
                            backgroundColor: Colors.grey[300],
                            valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFFFC107)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        '${(formation.progression * 100).toInt()}%',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Align(
                    alignment: Alignment.centerRight,
                    child: ElevatedButton(
                      onPressed: () {
                        // TODO: Naviguer vers le lecteur vidéo du cours
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      child: Text(
                        hasStarted ? 'CONTINUER' : (isCompleted ? 'REVOIR' : 'COMMENCER'),
                      ),
                    ),
                  )
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
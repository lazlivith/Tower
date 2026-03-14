import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../widgets/common/common_banner.dart';
import '../../widgets/common/footer.dart';

class PublicationDetailView extends StatelessWidget {
  final Map<String, dynamic> data;

  const PublicationDetailView({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final date = (data['date'] as Timestamp?)?.toDate();
    final dateStr = date != null ? "${date.day}/${date.month}/${date.year}" : "";

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(data['titre'] ?? 'Article'),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CommonBanner(
              title: (data['categorie'] ?? 'Blog').toUpperCase(),
              subtitle: data['titre'] ?? '',
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 40.0),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  double width = constraints.maxWidth > 800 ? 800 : constraints.maxWidth;
                  return Center(
                    child: SizedBox(
                      width: width,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (data['imageUrl'] != null && data['imageUrl'].isNotEmpty)
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: CachedNetworkImage(
                                imageUrl: data['imageUrl'],
                                width: double.infinity,
                                height: 400,
                                fit: BoxFit.cover,
                                placeholder: (context, url) => Container(height: 400, color: Colors.grey[200]),
                                errorWidget: (context, url, error) => const SizedBox(),
                              ),
                            ),
                          const SizedBox(height: 24),
                          Row(
                            children: [
                              Icon(Icons.calendar_today, size: 16, color: Colors.grey[600]),
                              const SizedBox(width: 8),
                              Text(dateStr, style: TextStyle(color: Colors.grey[600])),
                              const SizedBox(width: 24),
                              Icon(Icons.folder, size: 16, color: Colors.grey[600]),
                              const SizedBox(width: 8),
                              Text(data['categorie'] ?? 'Général', style: TextStyle(color: Colors.grey[600])),
                            ],
                          ),
                          const SizedBox(height: 32),
                          Text(
                            data['resume'] ?? '',
                            style: const TextStyle(fontSize: 18, height: 1.8, color: Colors.black87),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const Footer(),
          ],
        ),
      ),
    );
  }
}
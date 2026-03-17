import 'package:flutter/material.dart';
import 'dart:typed_data';

class PosterScreen extends StatelessWidget {
  const PosterScreen({
    super.key,
    required this.image,
    this.recommendation,
  });

  final Uint8List image;
  final Map<String, dynamic>? recommendation;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        title: Text('TRAVEL POSTER'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(10.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.memory(
                image,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    const Icon(Icons.error),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Recommended Travel Plan',
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            if (recommendation != null) ...[
              Text('Title: ${recommendation!['title'] ?? 'N/A'}'),
              Text('Hotel: ${recommendation!['hotel'] ?? 'N/A'}'),
              const SizedBox(height: 6),
              Text('Suggested activities:', style: TextStyle(fontWeight: FontWeight.bold)),
              if (recommendation!['activities'] is List)
                ...((recommendation!['activities'] as List).map((activity) => Text('• $activity'))),
              const SizedBox(height: 6),
              Text('Tips:', style: TextStyle(fontWeight: FontWeight.bold)),
              Text(recommendation!['tips'] ?? 'No extra tips.'),
            ] else ...[
              Text('No recommendation available.', textAlign: TextAlign.center),
            ]
          ],
        ),
      ),
    );
  }
}
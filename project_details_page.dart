import 'package:flutter/material.dart';

class ProjectDetailsPage extends StatelessWidget {
  final String title;
  final String category;
  final String description;
  final String date;

  const ProjectDetailsPage({
    super.key,
    required this.title,
    required this.category,
    required this.description,
    required this.date,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(category, style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 8),
            Text(description, style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 16),
            Text("Дата проведения: $date",
                style: const TextStyle(fontWeight: FontWeight.bold)),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {},
                child: const Text('Откликнуться'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

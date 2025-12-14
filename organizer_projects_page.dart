import 'package:flutter/material.dart';
import 'create_project_page.dart';

class OrganizerProjectsPage extends StatelessWidget {
  const OrganizerProjectsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final projects = [
      {'title': 'Субботник в парке', 'volunteers': 12},
      {'title': 'Помощь приюту', 'volunteers': 8},
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Мои проекты'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CreateProjectPage()),
            ),
          )
        ],
      ),
      body: ListView.builder(
        itemCount: projects.length,
        itemBuilder: (context, i) {
          final p = projects[i];
          return Card(
            margin: const EdgeInsets.all(8),
            child: ListTile(
              title: Text(p['title']!),
              subtitle: Text('Волонтёров: ${p['volunteers']}'),
              trailing: IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () {},
              ),
            ),
          );
        },
      ),
    );
  }
}

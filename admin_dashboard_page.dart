import 'package:flutter/material.dart';

class AdminDashboardPage extends StatelessWidget {
  const AdminDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final users = [
      {'name': 'Алихан', 'role': 'Волонтёр'},
      {'name': 'Мадина', 'role': 'Организатор'},
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Панель администратора')),
      body: ListView.builder(
        itemCount: users.length,
        itemBuilder: (context, i) {
          final u = users[i];
          return Card(
            margin: const EdgeInsets.all(8),
            child: ListTile(
              title: Text(u['name']!),
              subtitle: Text('Роль: ${u['role']}'),
              trailing: PopupMenuButton<String>(
                onSelected: (v) {},
                itemBuilder: (context) => [
                  const PopupMenuItem(value: 'approve', child: Text('Одобрить')),
                  const PopupMenuItem(value: 'block', child: Text('Заблокировать')),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

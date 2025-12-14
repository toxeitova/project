import 'package:flutter/material.dart';

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final notifications = [
      'Вы откликнулись на проект “Помощь приюту”',
      'Проект “Субботник” завтра в 10:00',
      'Вам начислено 3 часа волонтёрства 🎉',
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Уведомления')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: notifications.length,
        separatorBuilder: (_, __) => const Divider(),
        itemBuilder: (context, i) => ListTile(
          leading: const Icon(Icons.notifications),
          title: Text(notifications[i]),
        ),
      ),
    );
  }
}

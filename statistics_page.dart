import 'package:flutter/material.dart';

class StatisticsPage extends StatelessWidget {
  const StatisticsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Статистика волонтёра')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text('Всего проектов: 8'),
            SizedBox(height: 8),
            Text('Часов волонтёрства: 24'),
            SizedBox(height: 8),
            Text('Активные проекты: 2'),
            Spacer(),
            Center(child: Icon(Icons.insights, size: 100, color: Colors.green)),
          ],
        ),
      ),
    );
  }
}

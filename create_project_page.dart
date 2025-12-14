import 'package:flutter/material.dart';

class CreateProjectPage extends StatelessWidget {
  const CreateProjectPage({super.key});

  @override
  Widget build(BuildContext context) {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();

    return Scaffold(
      appBar: AppBar(title: const Text('Создать проект')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(labelText: 'Название проекта'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: descCtrl,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Описание'),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField(
              items: const [
                DropdownMenuItem(value: 'Дети', child: Text('Дети')),
                DropdownMenuItem(value: 'Природа', child: Text('Природа')),
                DropdownMenuItem(value: 'Животные', child: Text('Животные')),
              ],
              onChanged: (_) {},
              decoration: const InputDecoration(labelText: 'Категория'),
            ),
            const Spacer(),
            ElevatedButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Проект создан ✅')),
                );
                Navigator.pop(context);
              },
              child: const Text('Создать'),
            )
          ],
        ),
      ),
    );
  }
}

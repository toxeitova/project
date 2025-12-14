import 'package:flutter/material.dart';
import 'organizer_store.dart';
import 'organizer_project_edit_page.dart';

class OrganizerProjectViewPage extends StatelessWidget {
  final String projectId;
  const OrganizerProjectViewPage({super.key, required this.projectId});

  @override
  Widget build(BuildContext context) {
    final store = OrganizerStore();
    return AnimatedBuilder(
      animation: store,
      builder: (_, __) {
        final p = store.byId(projectId);
        if (p == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Проект')),
            body: const Center(child: Text('Проект не найден')),
          );
        }
        final apps = store.appsFor(projectId);
        final pending = apps.where((a) => a.status == ApplicationStatus.pending).length;
        final approved = apps.where((a) => a.status == ApplicationStatus.approved).length;

        return Scaffold(
          appBar: AppBar(
            title: Text(p.title),
            actions: [
              IconButton(
                tooltip: 'Редактировать',
                icon: const Icon(Icons.edit),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => OrganizerProjectEditPage(project: p),
                    ),
                  );
                },
              ),
              IconButton(
                tooltip: 'Добавить тест-заявку',
                icon: const Icon(Icons.person_add_alt_1),
                onPressed: () => store.addFakeApplication(p.id, 'Новый волонтёр'),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _StatRow(
                items: [
                  _StatBox(label: 'Категория', value: p.category),
                  _StatBox(
                    label: 'Дата',
                    value:
                        '${p.date.day.toString().padLeft(2, '0')}.${p.date.month.toString().padLeft(2, '0')}.${p.date.year}',
                  ),
                  _StatBox(label: 'Мест', value: '${p.capacity}'),
                ],
              ),
              const SizedBox(height: 12),
              Text(p.description),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.place, color: Colors.green),
                  const SizedBox(width: 6),
                  Expanded(child: Text(p.location)),
                ],
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  Chip(
                    label: Text('Ожидают: $pending'),
                    backgroundColor: Colors.orange.withOpacity(0.12),
                    labelStyle: const TextStyle(color: Colors.orange),
                  ),
                  Chip(
                    label: Text('Одобрено: $approved'),
                    backgroundColor: Colors.green.withOpacity(0.12),
                    labelStyle: const TextStyle(color: Colors.green),
                  ),
                  Chip(
                    label: Text('Всего заявок: ${apps.length}'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text('Заявки', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              if (apps.isEmpty)
                const Text('Пока нет заявок по этому проекту')
              else
                ...apps.map((a) => Card(
                      child: ListTile(
                        title: Text(a.name),
                        subtitle: Text(a.note),
                        trailing: Wrap(
                          spacing: 8,
                          children: [
                            IconButton(
                              tooltip: 'Одобрить',
                              icon: const Icon(Icons.check_circle_outline, color: Colors.green),
                              onPressed: () => store.setStatus(a.id, ApplicationStatus.approved),
                            ),
                            IconButton(
                              tooltip: 'Отклонить',
                              icon: const Icon(Icons.cancel_outlined, color: Colors.redAccent),
                              onPressed: () => store.setStatus(a.id, ApplicationStatus.rejected),
                            ),
                          ],
                        ),
                      ),
                    )),
            ],
          ),
        );
      },
    );
  }
}

class _StatRow extends StatelessWidget {
  final List<_StatBox> items;
  const _StatRow({required this.items});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (_, c) {
      final isWide = c.maxWidth > 520;
      if (isWide) {
        return Row(
          children: items
              .map((e) => Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: e,
                    ),
                  ))
              .toList(),
        );
      }
      return Column(
        children: items
            .map((e) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: e,
                ))
            .toList(),
      );
    });
  }
}

class _StatBox extends StatelessWidget {
  final String label;
  final String value;
  const _StatBox({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.green.withOpacity(0.06),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

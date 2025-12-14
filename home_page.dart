import 'package:flutter/material.dart';
import '../volunteer_data.dart';

class HomePage extends StatefulWidget {
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final List<Project> allProjects = [
    Project(
      title: 'Помощь приюту',
      tags: ['Животные'],
      date: DateTime.now().add(const Duration(days: 3)),
      time: '10:00 – 13:00',
      location: 'Приют «Доброта»',
    ),
    Project(
      title: 'Уроки английского',
      tags: ['Образование'],
      date: DateTime.now().add(const Duration(days: 5)),
      time: '14:00 – 16:00',
      location: 'Центр развития №5',
    ),
    Project(
      title: 'Субботник в парке',
      tags: ['Природа'],
      date: DateTime.now().add(const Duration(days: 7)),
      time: '09:00 – 12:00',
      location: 'Парк имени Абая',
    ),
    Project(
      title: 'Инклюзивный театр',
      tags: ['Инклюзия'],
      date: DateTime.now().add(const Duration(days: 10)),
      time: '17:00 – 19:00',
      location: 'Дом культуры “Жастар”',
    ),
    Project(
      title: 'Чтение детям',
      tags: ['Дети'],
      date: DateTime.now().add(const Duration(days: 14)),
      time: '11:00 – 12:30',
      location: 'Библиотека №4',
    ),
    Project(
      title: 'Volunteers',
      tags: ['Природа'],
      date: DateTime.now().add(const Duration(days: 7)),
      time: '10:00 – 12:00',
      location: 'Встреча с волонтерами',
    ),
    Project(
      title: 'Dinner ',
      tags: ['Restaraunt'],
      date: DateTime.now().add(const Duration(days: 7)),
      time: '18:00 – 20:00',
      location: 'Meeting with family',
    ),

  ];

  Map<String, bool> selectedInterests = {
    'Дети': false,
    'Природа': false,
    'Инклюзия': false,
    'Животные': false,
    'Образование': false,
  };

  @override
  Widget build(BuildContext context) {
    final activeTags = selectedInterests.entries
        .where((e) => e.value)
        .map((e) => e.key)
        .toList();

    final filteredProjects = activeTags.isEmpty
        ? allProjects
        : allProjects
            .where((p) => p.tags.any((tag) => activeTags.contains(tag)))
            .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Волонтёрские проекты')),
      body: Column(
        children: [
          ExpansionTile(
            title: const Text('Фильтры по интересам'),
            children: selectedInterests.keys.map((key) {
              return CheckboxListTile(
                title: Text(key),
                value: selectedInterests[key],
                onChanged: (val) {
                  setState(() {
                    selectedInterests[key] = val ?? false;
                  });
                },
              );
            }).toList(),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: filteredProjects.length,
              itemBuilder: (context, index) {
                final project = filteredProjects[index];
                final dateStr =
                    '${project.date.day.toString().padLeft(2, '0')}.'
                    '${project.date.month.toString().padLeft(2, '0')}.'
                    '${project.date.year}';

                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Левая часть — текст
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                project.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                project.tags.join(', '),
                                style: const TextStyle(color: Colors.black54),
                              ),
                              const SizedBox(height: 6),

                              Wrap(
                                spacing: 10,
                                runSpacing: 4,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.calendar_today, size: 16),
                                      const SizedBox(width: 4),
                                      Text(dateStr),
                                    ],
                                  ),
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.access_time, size: 16),
                                      const SizedBox(width: 4),
                                      Text(project.time),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Wrap(
                                spacing: 6,
                                runSpacing: 4,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  const Icon(Icons.place, size: 16),
                                  Text(
                                    project.location,
                                    overflow: TextOverflow.ellipsis,
                                    softWrap: true,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(width: 12),

                        // Правая часть — кнопка
                        ConstrainedBox(
                          constraints: const BoxConstraints(minWidth: 110),
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 10,
                              ),
                              minimumSize: const Size(100, 40),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: () {
                              VolunteerData().respondToProject(project.title);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Вы откликнулись на "${project.title}"',
                                  ),
                                ),
                              );
                            },
                            child: const Text('Откликнуться'),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// ───────────────────────── Модель проекта ─────────────────────────
class Project {
  final String title;
  final List<String> tags;
  final DateTime date;
  final String time;
  final String location;

  Project({
    required this.title,
    required this.tags,
    required this.date,
    required this.time,
    required this.location,
  });
}

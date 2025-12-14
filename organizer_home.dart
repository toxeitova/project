// lib/pages/organizer_home.dart
import 'package:flutter/material.dart';
import 'organizer_store.dart';
import 'organizer_project_view_page.dart'; // детали проекта
import 'volunteer_profile_view.dart';      // профиль волонтёра

class OrganizerHomePage extends StatefulWidget {
  const OrganizerHomePage({super.key});

  @override
  State<OrganizerHomePage> createState() => _OrganizerHomePageState();
}

class _OrganizerHomePageState extends State<OrganizerHomePage> {
  int _selectedIndex = 0;

  final _pages = const [
    _OrganizerProjectsPage(),
    _CreateProjectPage(),
    _ApplicationsPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (i) => setState(() => _selectedIndex = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.folder_copy), label: 'Мои проекты'),
          BottomNavigationBarItem(icon: Icon(Icons.add_box_outlined), label: 'Создать'),
          BottomNavigationBarItem(icon: Icon(Icons.people_alt_outlined), label: 'Заявки'),
        ],
      ),
    );
  }
}

/// ───────────────────────── Мои проекты ─────────────────────────
class _OrganizerProjectsPage extends StatelessWidget {
  const _OrganizerProjectsPage();

  @override
  Widget build(BuildContext context) {
    final store = OrganizerStore();
    return AnimatedBuilder(
      animation: store,
      builder: (_, __) {
        final items = store.projects;
        return Scaffold(
          appBar: AppBar(title: const Text('Мои проекты')),
          body: items.isEmpty
              ? const Center(child: Text('У вас пока нет проектов'))
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemCount: items.length,
                  itemBuilder: (context, i) {
                    final p = items[i];
                    final appsCount = store.appsFor(p.id).length;
                    return Dismissible(
                      key: ValueKey(p.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        color: Colors.redAccent,
                        child: const Icon(Icons.delete, color: Colors.white),
                      ),
                      confirmDismiss: (_) async {
                        return await showDialog<bool>(
                              context: context,
                              builder: (_) => AlertDialog(
                                title: const Text('Удалить проект?'),
                                content: Text('«${p.title}» и связанные заявки будут удалены.'),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context, false),
                                    child: const Text('Отмена'),
                                  ),
                                  ElevatedButton(
                                    onPressed: () => Navigator.pop(context, true),
                                    child: const Text('Удалить'),
                                  ),
                                ],
                              ),
                            ) ??
                            false;
                      },
                      onDismissed: (_) => store.removeProject(p.id),
                      child: Card(
                        child: ListTile(
                          title: Text(p.title),
                          subtitle: Text(
                            '${p.category} • '
                            '${p.date.day.toString().padLeft(2, '0')}.'
                            '${p.date.month.toString().padLeft(2, '0')}.${p.date.year}\n'
                            '${p.location} • Заявок: $appsCount / Мест: ${p.capacity}',
                          ),
                          isThreeLine: true,
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => OrganizerProjectViewPage(projectId: p.id),
                              ),
                            );
                          },
                        ),
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}

/// ───────────────────────── Создать проект ─────────────────────────
class _CreateProjectPage extends StatefulWidget {
  const _CreateProjectPage();

  @override
  State<_CreateProjectPage> createState() => _CreateProjectPageState();
}

class _CreateProjectPageState extends State<_CreateProjectPage> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _desc = TextEditingController();
  final _loc  = TextEditingController();

  String _category = 'Дети';
  DateTime _date = DateTime.now().add(const Duration(days: 7));
  int _capacity = 10;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Создать проект')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _title,
              decoration: const InputDecoration(labelText: 'Название проекта'),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Введите название' : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _category,
              items: const [
                DropdownMenuItem(value: 'Дети', child: Text('Дети')),
                DropdownMenuItem(value: 'Природа', child: Text('Природа')),
                DropdownMenuItem(value: 'Животные', child: Text('Животные')),
                DropdownMenuItem(value: 'Инклюзия', child: Text('Инклюзия')),
                DropdownMenuItem(value: 'Образование', child: Text('Образование')),
              ],
              onChanged: (v) => setState(() => _category = v ?? _category),
              decoration: const InputDecoration(labelText: 'Категория'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _desc,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Описание'),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Введите описание' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _loc,
              decoration: const InputDecoration(labelText: 'Локация'),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Введите локацию' : null,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: InputDecorator(
                    decoration: const InputDecoration(labelText: 'Дата'),
                    child: Text(
                      '${_date.day.toString().padLeft(2, '0')}.'
                      '${_date.month.toString().padLeft(2, '0')}.${_date.year}',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: () async {
                    final now = DateTime.now();
                    final d = await showDatePicker(
                      context: context,
                      firstDate: now,
                      lastDate: DateTime(now.year + 2),
                      initialDate: _date,
                    );
                    if (d != null) setState(() => _date = d);
                  },
                  icon: const Icon(Icons.calendar_today),
                  label: const Text('Выбрать'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Text('Мест:'),
                Expanded(
                  child: Slider(
                    value: _capacity.toDouble(),
                    min: 5,
                    max: 50,
                    divisions: 9,
                    label: '$_capacity',
                    onChanged: (v) => setState(() => _capacity = v.toInt()),
                  ),
                ),
                Text('$_capacity'),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 48,
              child: ElevatedButton(
                onPressed: _save,
                child: const Text('Создать проект'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    OrganizerStore().addProject(
      OrgProject(
        id: 'p_${DateTime.now().millisecondsSinceEpoch}',
        title: _title.text.trim(),
        category: _category,
        description: _desc.text.trim(),
        date: _date,
        location: _loc.text.trim(),
        capacity: _capacity,
      ),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Проект создан ✅')),
    );
    _form.currentState!.reset();
    setState(() {
      _category = 'Дети';
      _date = DateTime.now().add(const Duration(days: 7));
      _capacity = 10;
      _title.clear();
      _desc.clear();
      _loc.clear();
    });
  }
}

/// ───────────────────────── Заявки ─────────────────────────
class _ApplicationsPage extends StatelessWidget {
  const _ApplicationsPage();

  Color _statusColor(ApplicationStatus s) {
    switch (s) {
      case ApplicationStatus.approved: return Colors.green;
      case ApplicationStatus.rejected: return Colors.redAccent;
      case ApplicationStatus.pending:  return Colors.orange;
    }
  }

  String _statusText(ApplicationStatus s) {
    switch (s) {
      case ApplicationStatus.approved: return 'Одобрено';
      case ApplicationStatus.rejected: return 'Отклонено';
      case ApplicationStatus.pending:  return 'В ожидании';
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = OrganizerStore();
    return AnimatedBuilder(
      animation: store,
      builder: (_, __) {
        final apps = store.applications;
        return Scaffold(
          appBar: AppBar(title: const Text('Заявки волонтёров')),
          body: apps.isEmpty
              ? const Center(child: Text('Пока нет заявок'))
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemCount: apps.length,
                  itemBuilder: (context, i) {
                    final a = apps[i];
                    final proj = store.projects.firstWhere(
                      (p) => p.id == a.projectId,
                      orElse: () => OrgProject(
                        id: 'x', title: 'Проект удалён', category: '-', description: '-',
                        date: DateTime.now(), location: '-', capacity: 0,
                      ),
                    );
                    final statusColor = _statusColor(a.status);

                    // 👉 по тапу открываем профиль волонтёра
                    return InkWell(
                      onTap: () {
                        final profile = store.profileOf(a.volunteerId);
                        if (profile == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Профиль не найден')),
                          );
                          return;
                        }
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => VolunteerProfileViewPage(profile: profile),
                          ),
                        );
                      },
                      borderRadius: BorderRadius.circular(16),
                      child: Card(
                        elevation: 0,
                        color: Theme.of(context).colorScheme.surface,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Левая колонка — текст
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${a.name} • ${proj.title}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context).textTheme.titleMedium,
                                    ),
                                    const SizedBox(height: 6),
                                    if (a.note.trim().isNotEmpty)
                                      Text(
                                        a.note,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(color: Colors.black54),
                                      ),
                                    const SizedBox(height: 10),
                                    Chip(
                                      label: Text(_statusText(a.status)),
                                      backgroundColor: statusColor.withOpacity(0.12),
                                      labelStyle: TextStyle(
                                        color: statusColor,
                                        fontWeight: FontWeight.w600,
                                      ),
                                      visualDensity: VisualDensity.compact,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              // Правая узкая колонка — действия
                              Column(
                                mainAxisSize: MainAxisSize.min,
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
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}

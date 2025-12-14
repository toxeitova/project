import 'package:flutter/material.dart';
import 'organizer_store.dart';

class OrganizerProjectEditPage extends StatefulWidget {
  final OrgProject project;
  const OrganizerProjectEditPage({super.key, required this.project});

  @override
  State<OrganizerProjectEditPage> createState() => _OrganizerProjectEditPageState();
}

class _OrganizerProjectEditPageState extends State<OrganizerProjectEditPage> {
  final _form = GlobalKey<FormState>();
  late TextEditingController _title;
  late TextEditingController _desc;
  late TextEditingController _loc;
  late String _category;
  late DateTime _date;
  late int _capacity;

  @override
  void initState() {
    super.initState();
    final p = widget.project;
    _title = TextEditingController(text: p.title);
    _desc  = TextEditingController(text: p.description);
    _loc   = TextEditingController(text: p.location);
    _category = p.category;
    _date     = p.date;
    _capacity = p.capacity;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Редактировать проект')),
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
                      initialDate: _date.isBefore(now) ? now : _date,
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
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _save,
                    child: const Text('Сохранить изменения'),
                  ),
                ),
                const SizedBox(width: 12),
                IconButton(
                  tooltip: 'Удалить проект',
                  icon: const Icon(Icons.delete, color: Colors.redAccent),
                  onPressed: () async {
                    final ok = await showDialog<bool>(
                          context: context,
                          builder: (_) => AlertDialog(
                            title: const Text('Удалить проект?'),
                            content: const Text('Действие необратимо. Связанные заявки тоже удалятся.'),
                            actions: [
                              TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Отмена')),
                              ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Удалить')),
                            ],
                          ),
                        ) ??
                        false;
                    if (!ok) return;
                    OrganizerStore().removeProject(widget.project.id);
                    if (mounted) Navigator.pop(context);
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final store = OrganizerStore();
    store.updateProject(
      widget.project.copyWith(
        title: _title.text.trim(),
        category: _category,
        description: _desc.text.trim(),
        date: _date,
        location: _loc.text.trim(),
        capacity: _capacity,
      ),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Изменения сохранены ✅')),
    );
    Navigator.pop(context);
  }
}

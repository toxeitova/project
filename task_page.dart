// lib/pages/tasks_page.dart
import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'task.dart';
import 'task_store.dart';

class TasksPage extends StatefulWidget {
  const TasksPage({super.key});
  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  final store = TaskStore();
  late Future<void> _loadFuture;

  @override
  void initState() {
    super.initState();
    _loadFuture = _safeLoad();
  }

  Future<void> _safeLoad() async {
    try {
      await store.load().timeout(const Duration(seconds: 3), onTimeout: () {});
    } catch (_) {
      // Не падаем — просто откроем пустой UI
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Мои задачи'),
        actions: [
          IconButton(
            tooltip: 'Удалить выполненные',
            icon: const Icon(Icons.delete_sweep),
            onPressed: () async {
              final done = store.items.where((t) => t.done).toList();
              if (done.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Нет выполненных задач')),
                );
                return;
              }
              final ok = await showDialog<bool>(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: const Text('Удалить выполненные?'),
                      content: Text('Будет удалено: ${done.length}'),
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
              if (!ok) return;

              for (final t in done) {
                await store.remove(t.id);
              }
              if (mounted) setState(() {});
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Удалено: ${done.length}')),
              );
            },
          ),
        ],
      ),
      body: FutureBuilder<void>(
        future: _loadFuture,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(
              child: SizedBox(
                width: 40,
                height: 40,
                child: CircularProgressIndicator(strokeWidth: 4),
              ),
            );
          }

          final items = store.items;

          return RefreshIndicator(
            onRefresh: () async {
              await _safeLoad();
              if (mounted) setState(() {});
            },
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: items.isEmpty
                  ? ListView(
                      children: const [
                        SizedBox(height: 120),
                        Center(
                          child: Text(
                            'Пока нет задач.\nНажмите «+», чтобы добавить первую.',
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: items.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, i) {
                        final t = items[i];
                        return Dismissible(
                          key: ValueKey(t.id),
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
                                    title: const Text('Удалить задачу?'),
                                    content: Text('«${t.title}» будет удалена.'),
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.pop(context, false),
                                        child: const Text('Отмена'),
                                      ),
                                      ElevatedButton(
                                        onPressed: () =>
                                            Navigator.pop(context, true),
                                        child: const Text('Удалить'),
                                      ),
                                    ],
                                  ),
                                ) ??
                                false;
                          },
                          onDismissed: (_) async {
                            final removed = t;
                            await store.remove(removed.id);
                            setState(() {});
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: const Text('Задача удалена'),
                                action: SnackBarAction(
                                  label: 'Отменить',
                                  onPressed: () async {
                                    // Вернём задачу обратно (позиция может отличаться — ок)
                                    await store.add(removed);
                                    if (mounted) setState(() {});
                                  },
                                ),
                              ),
                            );
                          },
                          child: InkWell(
                            onLongPress: () => _editDialog(t),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              decoration: BoxDecoration(
                                color: t.done
                                    ? Colors.green.withOpacity(0.08)
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.04),
                                    blurRadius: 8,
                                  ),
                                ],
                              ),
                              child: CheckboxListTile(
                                value: t.done,
                                onChanged: (_) async {
                                  await store.toggle(t.id);
                                  setState(() {});
                                },
                                title: Text(
                                  t.title,
                                  style: TextStyle(
                                    decoration: t.done
                                        ? TextDecoration.lineThrough
                                        : TextDecoration.none,
                                  ),
                                ),
                                subtitle: t.due == null
                                    ? null
                                    : Text(
                                        'до ${t.due!.day.toString().padLeft(2, '0')}.'
                                        '${t.due!.month.toString().padLeft(2, '0')}.'
                                        '${t.due!.year}',
                                      ),
                                secondary: const Icon(Icons.drag_indicator),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'tasksFab',
        onPressed: _addTaskSheet,
        child: const Icon(Icons.add),
      ),
    );
  }

  // ───────── создание ─────────
  Future<void> _addTaskSheet() async {
    final titleCtrl = TextEditingController();
    DateTime? due;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) {
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: 16 + MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Новая задача',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: titleCtrl,
                autofocus: true,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _saveNew(titleCtrl, due),
                decoration: InputDecoration(
                  labelText: 'Название',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: InputDecorator(
                      decoration: InputDecoration(
                        labelText: 'Срок (необязательно)',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        due == null
                            ? 'Не выбрано'
                            : '${due!.day.toString().padLeft(2, '0')}.'
                                '${due!.month.toString().padLeft(2, '0')}.'
                                '${due!.year}',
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
                        initialDate: due ?? now,
                      );
                      if (d != null) setState(() => due = d);
                    },
                    icon: const Icon(Icons.calendar_today),
                    label: const Text('Дата'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 48,
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => _saveNew(titleCtrl, due),
                  child: const Text('Добавить'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _saveNew(TextEditingController c, DateTime? due) async {
    final title = c.text.trim();
    if (title.isEmpty) return;
    final id =
        't_${DateTime.now().millisecondsSinceEpoch}_${Random().nextInt(9999)}';
    await store.add(Task(id: id, title: title, due: due));
    if (!mounted) return;
    Navigator.pop(context);
    setState(() {});
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Задача добавлена')));
  }

  // ───────── редактирование / удаление ─────────
  Future<void> _editDialog(Task task) async {
    final titleCtrl = TextEditingController(text: task.title);
    DateTime? due = task.due;

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Редактировать задачу'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(labelText: 'Название'),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    due == null
                        ? 'Срок не задан'
                        : 'Срок: ${due!.day}.${due!.month}.${due!.year}',
                  ),
                ),
                TextButton(
                  onPressed: () async {
                    final now = DateTime.now();
                    final d = await showDatePicker(
                      context: context,
                      firstDate: now,
                      lastDate: DateTime(now.year + 2),
                      initialDate: due ?? now,
                    );
                    if (d != null) setState(() => due = d);
                  },
                  child: const Text('Выбрать дату'),
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () async {
              await store.remove(task.id);
              if (mounted) {
                Navigator.pop(context);
                setState(() {});
              }
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Задача удалена')),
              );
            },
            child: const Text('Удалить', style: TextStyle(color: Colors.red)),
          ),
          ElevatedButton(
            onPressed: () async {
              final updated = Task(
                id: task.id,
                title: titleCtrl.text.trim(),
                done: task.done,
                due: due,
              );
              await store.update(updated);
              if (mounted) {
                Navigator.pop(context);
                setState(() {});
              }
            },
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );
  }
}

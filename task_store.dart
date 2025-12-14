import 'package:shared_preferences/shared_preferences.dart';
import 'task.dart';

class TaskStore {
  static final TaskStore _i = TaskStore._internal();
  TaskStore._internal();
  factory TaskStore() => _i;

  static const _k = 'tasks_v1';
  final List<Task> _items = [];
  List<Task> get items => List.unmodifiable(_items);

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_k) ?? [];
    _items
      ..clear()
      ..addAll(list.map(Task.fromJson));
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_k, _items.map((e) => e.toJson()).toList());
  }

  Future<void> add(Task t) async {
    _items.insert(0, t);
    await _persist();
  }

  Future<void> toggle(String id) async {
    final i = _items.indexWhere((e) => e.id == id);
    if (i != -1) {
      _items[i].done = !_items[i].done;
      await _persist();
    }
  }

  Future<void> remove(String id) async {
    _items.removeWhere((e) => e.id == id);
    await _persist();
  }

  Future<void> update(Task t) async {
    final i = _items.indexWhere((e) => e.id == t.id);
    if (i != -1) {
      _items[i] = t;
      await _persist();
    }
  }

  Future<void> clearAll() async {
    _items.clear();
    await _persist();
  }
}

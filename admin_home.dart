// lib/pages/admin_home.dart
import 'package:flutter/material.dart';

/// ===== ВНУТРЕННЕЕ "ХРАНИЛИЩЕ" АДМИНКИ (мок-данные) =====
class _AdminUser {
  final String id;
  String name;
  String email;
  String role; // 'Волонтёр' | 'Организатор' | 'Админ'
  bool active;
  int hours;
  int projects;

  _AdminUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.active = true,
    this.hours = 0,
    this.projects = 0,
  });
}

class _AdminStore extends ChangeNotifier {
  static final _AdminStore _i = _AdminStore._();
  factory _AdminStore() => _i;
  _AdminStore._();

  final List<_AdminUser> _users = [
    _AdminUser(
      id: 'u1',
      name: 'Аружан',
      email: 'aru@test.kz',
      role: 'Волонтёр',
      hours: 14,
      projects: 3,
    ),
    _AdminUser(
      id: 'u2',
      name: 'Ильяс',
      email: 'ilyas@test.kz',
      role: 'Организатор',
      hours: 120,
      projects: 9,
    ),
    _AdminUser(
      id: 'u3',
      name: 'София',
      email: 'sofia@test.kz',
      role: 'Волонтёр',
      hours: 22,
      projects: 5,
    ),
    _AdminUser(
      id: 'u4',
      name: 'Админ',
      email: 'admin@unite.kz',
      role: 'Админ',
    ),
  ];

  List<_AdminUser> get users => List.unmodifiable(_users);

  // Агрегированные метрики
  int get total => _users.length;
  int get volunteers => _users.where((u) => u.role == 'Волонтёр').length;
  int get organizers => _users.where((u) => u.role == 'Организатор').length;
  int get admins => _users.where((u) => u.role == 'Админ').length;
  int get active => _users.where((u) => u.active).length;
  int get blocked => _users.where((u) => !u.active).length;

  // CRUD/действия
  void setRole(String id, String role) {
    final u = _users.firstWhere((e) => e.id == id);
    u.role = role;
    notifyListeners();
  }

  void toggleActive(String id) {
    final u = _users.firstWhere((e) => e.id == id);
    u.active = !u.active;
    notifyListeners();
  }

  void remove(String id) {
    _users.removeWhere((u) => u.id == id);
    notifyListeners();
  }

  void add(_AdminUser u) {
    _users.add(u);
    notifyListeners();
  }

  List<_AdminUser> search(String q) {
    final s = q.trim().toLowerCase();
    if (s.isEmpty) return users;
    return _users
        .where((u) =>
            u.name.toLowerCase().contains(s) ||
            u.email.toLowerCase().contains(s) ||
            u.role.toLowerCase().contains(s))
        .toList();
  }
}

/// ===== ОСНОВНОЙ ЭКРАН АДМИНКИ =====
class AdminHomePage extends StatefulWidget {
  const AdminHomePage({super.key});

  @override
  State<AdminHomePage> createState() => _AdminHomePageState();
}

class _AdminHomePageState extends State<AdminHomePage> {
  int _selectedIndex = 0;

  final List<Widget> _pages = const [
    _AdminDashboardPage(),
    _UsersManagementPage(),
    _ReportsPage(),
  ];

  void _onItemTapped(int index) => setState(() => _selectedIndex = index);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.space_dashboard_outlined), label: 'Панель'),
          BottomNavigationBarItem(icon: Icon(Icons.people_alt_outlined), label: 'Пользователи'),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart_rounded), label: 'Отчёты'),
        ],
      ),
    );
  }
}

/// ===== Вкладка: Панель администратора =====
class _AdminDashboardPage extends StatelessWidget {
  const _AdminDashboardPage();

  @override
  Widget build(BuildContext context) {
    final store = _AdminStore();
    return AnimatedBuilder(
      animation: store,
      builder: (_, __) {
        return Scaffold(
          appBar: AppBar(title: const Text('Панель администратора')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _StatCard(title: 'Всего пользователей', value: '${store.total}'),
                  _StatCard(title: 'Волонтёры', value: '${store.volunteers}'),
                  _StatCard(title: 'Организаторы', value: '${store.organizers}'),
                  _StatCard(title: 'Админы', value: '${store.admins}'),
                ],
              ),
              const SizedBox(height: 16),
              Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Активность', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 12),
                      _progressRow(context, 'Активные', store.active, store.total),
                      const SizedBox(height: 8),
                      _progressRow(context, 'Заблокированные', store.blocked, store.total),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: ListTile(
                  title: const Text('Быстрые действия'),
                  subtitle: const Text('Экспорт пользователей, настройка ролей'),
                  trailing: FilledButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.download),
                    label: const Text('Экспорт CSV'),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _progressRow(BuildContext context, String label, int part, int total) {
    final ratio = total == 0 ? 0.0 : part / total;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$label — $part из $total'),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: ratio.clamp(0.0, 1.0),
            minHeight: 10,
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  const _StatCard({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 260,
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(color: Colors.black54)),
              const SizedBox(height: 6),
              Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
            ],
          ),
        ),
      ),
    );
  }
}

/// ===== Вкладка: Пользователи =====
class _UsersManagementPage extends StatefulWidget {
  const _UsersManagementPage();
  @override
  State<_UsersManagementPage> createState() => _UsersManagementPageState();
}

class _UsersManagementPageState extends State<_UsersManagementPage> {
  final store = _AdminStore();
  String _query = '';

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (_, __) {
        final data = store.search(_query);
        return Scaffold(
          appBar: AppBar(title: const Text('Управление пользователями')),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: TextField(
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search),
                    hintText: 'Поиск по имени или email',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    isDense: true,
                  ),
                  onChanged: (v) => setState(() => _query = v),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: data.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, i) {
                    final u = data[i];
                    return Card(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: ListTile(
                        leading: CircleAvatar(child: Text(u.name.isNotEmpty ? u.name.characters.first : '?')),
                        title: Text(u.name),
                        subtitle: Text('${u.email}\nРоль: ${u.role}'),
                        isThreeLine: true,
                        trailing: PopupMenuButton<String>(
                          onSelected: (value) {
                            switch (value) {
                              case 'role_vol':
                                store.setRole(u.id, 'Волонтёр');
                                break;
                              case 'role_org':
                                store.setRole(u.id, 'Организатор');
                                break;
                              case 'role_adm':
                                store.setRole(u.id, 'Админ');
                                break;
                              case 'toggle':
                                store.toggleActive(u.id);
                                break;
                              case 'delete':
                                store.remove(u.id);
                                break;
                            }
                          },
                          itemBuilder: (context) => [
                            const PopupMenuItem(value: 'role_vol', child: Text('Сделать волонтёром')),
                            const PopupMenuItem(value: 'role_org', child: Text('Сделать организатором')),
                            const PopupMenuItem(value: 'role_adm', child: Text('Сделать админом')),
                            const PopupMenuDivider(),
                            PopupMenuItem(
                              value: 'toggle',
                              child: Text(u.active ? 'Заблокировать' : 'Разблокировать'),
                            ),
                            const PopupMenuDivider(),
                            const PopupMenuItem(
                              value: 'delete',
                              child: Text('Удалить', style: TextStyle(color: Colors.red)),
                            ),
                          ],
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                u.active ? Icons.verified_user_outlined : Icons.block,
                                color: u.active ? Colors.green : Colors.redAccent,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                u.active ? 'Активен' : 'Блок',
                                style: TextStyle(
                                  color: u.active ? Colors.green : Colors.redAccent,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: _createUserDialog,
            child: const Icon(Icons.person_add_alt_1),
          ),
        );
      },
    );
  }

  Future<void> _createUserDialog() async {
    final name = TextEditingController();
    final email = TextEditingController();
    String role = 'Волонтёр';

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Новый пользователь'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: name, decoration: const InputDecoration(labelText: 'Имя')),
            const SizedBox(height: 8),
            TextField(controller: email, decoration: const InputDecoration(labelText: 'Email')),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: role,
              items: const [
                DropdownMenuItem(value: 'Волонтёр', child: Text('Волонтёр')),
                DropdownMenuItem(value: 'Организатор', child: Text('Организатор')),
                DropdownMenuItem(value: 'Админ', child: Text('Админ')),
              ],
              onChanged: (v) => role = v ?? role,
              decoration: const InputDecoration(labelText: 'Роль'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Отмена')),
          ElevatedButton(
            onPressed: () {
              if (name.text.trim().isEmpty || email.text.trim().isEmpty) return;
              _AdminStore().add(_AdminUser(
                id: DateTime.now().millisecondsSinceEpoch.toString(),
                name: name.text.trim(),
                email: email.text.trim(),
                role: role,
              ));
              Navigator.pop(context);
            },
            child: const Text('Создать'),
          ),
        ],
      ),
    );
  }
}

/// ===== Вкладка: Отчёты и статистика =====
class _ReportsPage extends StatelessWidget {
  const _ReportsPage();

  @override
  Widget build(BuildContext context) {
    final s = _AdminStore();
    final data = [
      _Bar('Волонтёры', s.volunteers),
      _Bar('Организаторы', s.organizers),
      _Bar('Админы', s.admins),
      _Bar('Блок', s.blocked),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Отчёты и статистика')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Распределение пользователей',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 12),
                  _SimpleBarChart(data: data),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: ListTile(
              title: const Text('Экспорт отчёта'),
              subtitle: const Text('Скачать CSV с агрегированной статистикой'),
              trailing: FilledButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.file_download_outlined),
                label: const Text('Скачать'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Bar {
  final String label;
  final int value;
  _Bar(this.label, this.value);
}

class _SimpleBarChart extends StatelessWidget {
  final List<_Bar> data;
  const _SimpleBarChart({required this.data});

  @override
  Widget build(BuildContext context) {
    final maxVal = (data.map((e) => e.value).fold<int>(0, (a, b) => a > b ? a : b)).clamp(1, 999999);
    return Column(
      children: data.map((b) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: [
              SizedBox(width: 110, child: Text(b.label)),
              Expanded(
                child: LayoutBuilder(
                  builder: (_, c) {
                    final w = c.maxWidth * (b.value / maxVal);
                    return Stack(
                      children: [
                        Container(height: 14, decoration: BoxDecoration(color: Colors.black12, borderRadius: BorderRadius.circular(8))),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          height: 14,
                          width: w,
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primary.withOpacity(0.75),
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(width: 36, child: Text('${b.value}', textAlign: TextAlign.end)),
            ],
          ),
        );
      }).toList(),
    );
  }
}

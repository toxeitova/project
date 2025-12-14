import 'package:flutter/foundation.dart';

/// ───────── Модели ─────────

class OrgProject {
  final String id;
  final String title;
  final String category;
  final String description;
  final DateTime date;
  final String location;
  final int capacity;

  OrgProject({
    required this.id,
    required this.title,
    required this.category,
    required this.description,
    required this.date,
    required this.location,
    required this.capacity,
  });

  /// Нужен для страницы редактирования
  OrgProject copyWith({
    String? id,
    String? title,
    String? category,
    String? description,
    DateTime? date,
    String? location,
    int? capacity,
  }) {
    return OrgProject(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      description: description ?? this.description,
      date: date ?? this.date,
      location: location ?? this.location,
      capacity: capacity ?? this.capacity,
    );
  }
}

enum ApplicationStatus { pending, approved, rejected }

class VolunteerApplication {
  final String id;
  final String projectId;

  /// 🔹 ID волонтёра — чтобы открывать его профиль
  final String volunteerId;

  final String name; // оставляем имя для списка
  final String note;
  ApplicationStatus status;

  VolunteerApplication({
    required this.id,
    required this.projectId,
    required this.volunteerId,
    required this.name,
    required this.note,
    this.status = ApplicationStatus.pending,
  });
}

/// Профиль волонтёра (под поля, которых ожидали страницы)
class VolunteerProfile {
  final String id;
  final String name;

  /// Сколько участвовал (часы)
  final int totalHours;

  /// Сколько завершил проектов
  final int projectsDone;

  /// Навыки/интересы
  final List<String> skills;

  /// Коротко о себе
  final String about;

  /// Контакты
  final String email;
  final String phone;

  VolunteerProfile({
    required this.id,
    required this.name,
    required this.totalHours,
    required this.projectsDone,
    required this.skills,
    required this.about,
    required this.email,
    required this.phone,
  });
}

/// ───────── Store ─────────

class OrganizerStore extends ChangeNotifier {
  // Singleton
  static final OrganizerStore _instance = OrganizerStore._internal();
  factory OrganizerStore() => _instance;
  OrganizerStore._internal() {
    _seed(); // демо-данные
  }

  final List<OrgProject> _projects = [];
  final List<VolunteerApplication> _applications = [];
  final List<VolunteerProfile> _profiles = [];

  List<OrgProject> get projects => List.unmodifiable(_projects);
  List<VolunteerApplication> get applications => List.unmodifiable(_applications);

  /// Получить проект по id
  OrgProject? byId(String id) =>
      _projects.cast<OrgProject?>().firstWhere((p) => p?.id == id, orElse: () => null);

  /// Обновить проект
  void updateProject(OrgProject updated) {
    final i = _projects.indexWhere((p) => p.id == updated.id);
    if (i != -1) {
      _projects[i] = updated;
      notifyListeners();
    }
  }

  /// Добавить проект
  void addProject(OrgProject p) {
    _projects.add(p);
    notifyListeners();
  }

  /// Удалить проект (и связанные заявки)
  void removeProject(String projectId) {
    _applications.removeWhere((a) => a.projectId == projectId);
    _projects.removeWhere((p) => p.id == projectId);
    notifyListeners();
  }

  /// Заявки по проекту
  List<VolunteerApplication> appsFor(String projectId) =>
      _applications.where((a) => a.projectId == projectId).toList();

  /// Профиль волонтёра по id
  VolunteerProfile? profileOf(String volunteerId) =>
      _profiles.cast<VolunteerProfile?>().firstWhere(
        (p) => p?.id == volunteerId,
        orElse: () => null,
      );

  /// Поменять статус заявки
  void setStatus(String appId, ApplicationStatus status) {
    final idx = _applications.indexWhere((a) => a.id == appId);
    if (idx != -1) {
      _applications[idx].status = status;
      notifyListeners();
    }
  }

  /// Быстро накинуть фейковую заявку к проекту
  void addFakeApplication(String projectId, String name) {
    // Берем первого профиля для примера (или создаём временный)
    final profile = _profiles.isNotEmpty
        ? _profiles.first
        : VolunteerProfile(
            id: 'v_temp',
            name: name,
            totalHours: 0,
            projectsDone: 0,
            skills: const [],
            about: 'Новый волонтёр',
            email: 'volunteer@example.com',
            phone: '+7 700 000 00 00',
          );
    if (_profiles.isEmpty) _profiles.add(profile);

    _applications.add(
      VolunteerApplication(
        id: 'a_${DateTime.now().millisecondsSinceEpoch}',
        projectId: projectId,
        volunteerId: profile.id,
        name: name,
        note: 'Готов помочь',
      ),
    );
    notifyListeners();
  }

  /// ───────── демо-данные ─────────
  void _seed() {
    if (_projects.isNotEmpty || _profiles.isNotEmpty || _applications.isNotEmpty) return;

    // Профили
    _profiles.addAll([
      VolunteerProfile(
        id: 'v_aruzhan',
        name: 'Аружан',
        totalHours: 120,
        projectsDone: 14,
        skills: ['Дети', 'Инклюзия', 'Организация'],
        about: 'Активный волонтёр, люблю мероприятия на свежем воздухе.',
        email: 'aruzhan@example.com',
        phone: '+7 701 111 11 11',
      ),
      VolunteerProfile(
        id: 'v_ilyas',
        name: 'Ильяс',
        totalHours: 45,
        projectsDone: 6,
        skills: ['Природа', 'Субботники'],
        about: 'Есть опыт координации групп на субботниках.',
        email: 'ilyas@example.com',
        phone: '+7 702 222 22 22',
      ),
      VolunteerProfile(
        id: 'v_sofia',
        name: 'София',
        totalHours: 210,
        projectsDone: 23,
        skills: ['Животные', 'Приюты'],
        about: 'Люблю собак, часто помогаю приютам.',
        email: 'sofia@example.com',
        phone: '+7 703 333 33 33',
      ),
    ]);

    // Проекты
    _projects.addAll([
      OrgProject(
        id: 'p_park',
        title: 'Субботник в парке',
        category: 'Природа',
        description: 'Уборка в городском парке, инвентарь предоставим.',
        date: DateTime.now().add(const Duration(days: 5)),
        location: 'Парк им. Абая',
        capacity: 20,
      ),
      OrgProject(
        id: 'p_shelter',
        title: 'Помощь приюту',
        category: 'Животные',
        description: 'Корм, выгул, базовая помощь персоналу.',
        date: DateTime.now().add(const Duration(days: 12)),
        location: 'Приют «Доброта»',
        capacity: 12,
      ),
    ]);

    // Заявки
    _applications.addAll([
      VolunteerApplication(
        id: 'a1',
        projectId: 'p_park',
        volunteerId: 'v_aruzhan',
        name: 'Аружан',
        note: 'Приду с подругой',
      ),
      VolunteerApplication(
        id: 'a2',
        projectId: 'p_park',
        volunteerId: 'v_ilyas',
        name: 'Ильяс',
        note: 'Есть опыт',
      ),
      VolunteerApplication(
        id: 'a3',
        projectId: 'p_shelter',
        volunteerId: 'v_sofia',
        name: 'София',
        note: 'Люблю собак',
      ),
    ]);
  }
}

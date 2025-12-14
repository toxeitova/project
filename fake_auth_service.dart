import 'user_role.dart';

class FakeAuthService {
  static final Map<String, Map<String, dynamic>> _users = {};

  static Future<void> register(String email, String password, UserRole role) async {
    if (_users.containsKey(email)) {
      throw Exception('Пользователь уже существует');
    }
    _users[email] = {'password': password, 'role': role};
  }

  static Future<UserRole> login(String email, String password) async {
    final user = _users[email];
    if (user == null || user['password'] != password) {
      throw Exception('Неверный логин или пароль');
    }
    return user['role'] as UserRole;
  }

  // ➜ Публичный доступ к роли по email
  static UserRole? getRoleSync(String email) {
    final user = _users[email];
    return user?['role'] as UserRole?;
  }
}



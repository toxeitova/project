import 'package:flutter/material.dart';
import 'user_role.dart';
import 'fake_auth_service.dart';
import 'role_gate.dart';

class RegisterPage extends StatefulWidget {
  final VoidCallback onLoginClicked;
  const RegisterPage({required this.onLoginClicked, super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  UserRole _role = UserRole.volunteer;

  void _register() async {
    try {
      await FakeAuthService.register(_email.text, _password.text, _role);
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => RoleGate(email: _email.text),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start, // ← чтобы стрелка была слева
                children: [
                  // 🔙 кнопка "Назад"
                  Align(
                    alignment: Alignment.topLeft,
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back),
                      onPressed: widget.onLoginClicked, // возвращает на логин
                    ),
                  ),
                  const SizedBox(height: 16),

                  const Center(
                    child: Icon(Icons.app_registration,
                        size: 72, color: Colors.green),
                  ),
                  const SizedBox(height: 16),

                  const Center(
                    child: Text(
                      'Регистрация',
                      style: TextStyle(
                          fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 24),

                  DropdownButtonFormField<UserRole>(
                    value: _role,
                    items: UserRole.values
                        .map((r) =>
                            DropdownMenuItem(value: r, child: Text(r.label)))
                        .toList(),
                    onChanged: (v) =>
                        setState(() => _role = v ?? UserRole.volunteer),
                    decoration: InputDecoration(
                      labelText: 'Роль',
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  const SizedBox(height: 12),

                  TextField(
                    controller: _email,
                    decoration: InputDecoration(
                      labelText: 'Email',
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  const SizedBox(height: 12),

                  TextField(
                    controller: _password,
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: 'Пароль',
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  const SizedBox(height: 24),

                  ElevatedButton(
                    onPressed: _register,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Зарегистрироваться'),
                  ),
                  Center(
                    child: TextButton(
                      onPressed: widget.onLoginClicked,
                      child: const Text('Уже есть аккаунт? Войти'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

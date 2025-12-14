import 'package:flutter/material.dart';
import 'fake_auth_service.dart';
import 'role_gate.dart';

class LoginPage extends StatefulWidget {
  final VoidCallback onRegisterClicked;
  const LoginPage({required this.onRegisterClicked, super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _email = TextEditingController();
  final _password = TextEditingController();

 void _login() async {
  try {
   
    await FakeAuthService.login(_email.text, _password.text);

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => RoleGate(email: _email.text)),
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
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.volunteer_activism, size: 72, color: Colors.green),
                const SizedBox(height: 16),
                const Text('Добро пожаловать!',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 32),
                TextField(
                  controller: _email,
                  decoration: InputDecoration(
                    labelText: 'Email',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _password,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: 'Пароль',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _login,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Войти'),
                ),
                TextButton(
                  onPressed: widget.onRegisterClicked,
                  child: const Text('Нет аккаунта? Зарегистрироваться'),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}

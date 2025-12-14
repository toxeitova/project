import 'package:flutter/material.dart';
import 'fake_auth_service.dart';
import 'user_role.dart';
import '../main.dart'; 
import 'organizer_home.dart';
import 'admin_home.dart';

class RoleGate extends StatelessWidget {
  final String email;
  const RoleGate({required this.email, super.key});

  @override
  Widget build(BuildContext context) {
  
    final role = FakeAuthService.getRoleSync(email) ?? UserRole.volunteer;


    switch (role) {
      case UserRole.organizer:
        return const OrganizerHomePage(); 
      case UserRole.admin:
        return const AdminHomePage();   
      case UserRole.volunteer:
      default:
        return MainNavigation();          
    }
  }
}

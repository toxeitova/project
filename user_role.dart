enum UserRole { volunteer, organizer, admin }

extension UserRoleLabel on UserRole {
  String get label {
    switch (this) {
      case UserRole.volunteer:
        return 'Волонтёр';
      case UserRole.organizer:
        return 'Организатор';
      case UserRole.admin:
        return 'Админ';
    }
  }
}

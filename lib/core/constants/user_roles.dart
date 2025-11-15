class UserRole {
  static const String student = 'student';
  static const String parent = 'parent';
  static const String teacher = 'teacher';
  static const String admin = 'admin';
  static const String publishAdmin = 'publish_admin';
  static const String manager = 'manager';
  static const String executive = 'executive';

  static List<String> getAllRoles() {
    return [student, parent, teacher, admin, publishAdmin, manager, executive];
  }

  static bool isValidRole(String role) {
    return getAllRoles().contains(role);
  }
}


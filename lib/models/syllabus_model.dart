class SyllabusModel {
  final String id;
  final String name;
  final String displayName;
  final String icon;
  final String subtitle;
  final String route;

  SyllabusModel({
    required this.id,
    required this.name,
    required this.displayName,
    required this.icon,
    required this.subtitle,
    required this.route,
  });

  static List<SyllabusModel> get allSyllabi => [
        SyllabusModel(
          id: 'state',
          name: 'state',
          displayName: 'State Syllabus',
          icon: '🏛️',
          subtitle: 'Complete State curriculum for Social Science',
          route: '/student/medium-selection',
        ),
        SyllabusModel(
          id: 'cbse',
          name: 'cbse',
          displayName: 'CBSE Syllabus',
          icon: '📘',
          subtitle: 'Complete CBSE curriculum for Social Science',
          route: '/student/cbse-syllabus',
        ),
        SyllabusModel(
          id: 'psc',
          name: 'psc',
          displayName: 'PSC Preparation',
          icon: '🧠',
          subtitle: 'Complete PSC preparation material for Social Science',
          route: '/student/psc-syllabus',
        ),
      ];
}

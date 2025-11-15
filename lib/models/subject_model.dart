class SubjectModel {
  final String id;
  final String name;
  final String gradeLevelId;
  final String? icon;
  final String? description;
  final List<String> syllabusTypes; // ['CBSE', 'State', 'PSC']
  final int? notesCount;
  final int? resourcesCount;
  final DateTime? lastUpdated;

  SubjectModel({
    required this.id,
    required this.name,
    required this.gradeLevelId,
    this.icon,
    this.description,
    this.syllabusTypes = const ['CBSE', 'State'],
    this.notesCount,
    this.resourcesCount,
    this.lastUpdated,
  });

  static List<SubjectModel> getSubjectsForGrade(String gradeLevelId) {
    final subjects = [
      SubjectModel(
        id: '${gradeLevelId}_math',
        name: 'Mathematics',
        gradeLevelId: gradeLevelId,
        icon: '📐',
        description: 'Mathematics and Problem Solving',
        syllabusTypes: ['CBSE', 'State', 'PSC'],
        notesCount: 12,
        resourcesCount: 8,
      ),
      SubjectModel(
        id: '${gradeLevelId}_science',
        name: 'Science',
        gradeLevelId: gradeLevelId,
        icon: '🔬',
        description: 'Physics, Chemistry, and Biology',
        syllabusTypes: ['CBSE', 'State', 'PSC'],
        notesCount: 15,
        resourcesCount: 10,
      ),
      SubjectModel(
        id: '${gradeLevelId}_social',
        name: 'Social Science',
        gradeLevelId: gradeLevelId,
        icon: '🌍',
        description: 'History, Geography, and Civics',
        syllabusTypes: ['CBSE', 'State', 'PSC'],
        notesCount: 10,
        resourcesCount: 7,
      ),
      SubjectModel(
        id: '${gradeLevelId}_english',
        name: 'English',
        gradeLevelId: gradeLevelId,
        icon: '📚',
        description: 'English Language and Literature',
        syllabusTypes: ['CBSE', 'State'],
        notesCount: 8,
        resourcesCount: 5,
      ),
    ];
    return subjects;
  }
}


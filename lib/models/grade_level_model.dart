class GradeLevelModel {
  final String id;
  final String name;
  final String displayName;
  final int order;
  final String? icon;
  final String? description;

  GradeLevelModel({
    required this.id,
    required this.name,
    required this.displayName,
    required this.order,
    this.icon,
    this.description,
  });

  static List<GradeLevelModel> get allGradeLevels => [
        GradeLevelModel(
          id: 'grade_6',
          name: '6th_standard',
          displayName: '6th Standard',
          order: 6,
          icon: '6',
          description: 'Sixth Standard - Foundation Level',
        ),
        GradeLevelModel(
          id: 'grade_7',
          name: '7th_standard',
          displayName: '7th Standard',
          order: 7,
          icon: '7',
          description: 'Seventh Standard - Intermediate Level',
        ),
        GradeLevelModel(
          id: 'grade_8',
          name: '8th_standard',
          displayName: '8th Standard',
          order: 8,
          icon: '8',
          description: 'Eighth Standard - Advanced Foundation',
        ),
        GradeLevelModel(
          id: 'grade_9',
          name: '9th_standard',
          displayName: '9th Standard',
          order: 9,
          icon: '9',
          description: 'Ninth Standard - Pre-Board Level',
        ),
        GradeLevelModel(
          id: 'grade_10',
          name: '10th_standard',
          displayName: '10th Standard',
          order: 10,
          icon: '10',
          description: 'Tenth Standard - Board Preparation',
        ),
        GradeLevelModel(
          id: 'higher_secondary',
          name: 'higher_secondary',
          displayName: 'Higher Secondary',
          order: 11,
          icon: 'HS',
          description: 'Higher Secondary - 11th & 12th Standards',
        ),
      ];
}


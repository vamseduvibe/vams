class SubjectResourceModel {
  final String id;
  final String subjectId;
  final String type; // 'notes', 'syllabus', 'psc_material'
  final String title;
  final String? description;
  final String? fileUrl;
  final String? syllabusType; // 'CBSE', 'State', 'PSC'
  final DateTime createdAt;
  final DateTime? updatedAt;

  SubjectResourceModel({
    required this.id,
    required this.subjectId,
    required this.type,
    required this.title,
    this.description,
    this.fileUrl,
    this.syllabusType,
    required this.createdAt,
    this.updatedAt,
  });
}


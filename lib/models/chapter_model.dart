class ChapterModel {
  final String id;
  final String title;
  final int chapterNumber;
  final int pageCount;
  final String? pdfUrl;
  final String? description;
  final int estimatedMinutes;

  ChapterModel({
    required this.id,
    required this.title,
    required this.chapterNumber,
    required this.pageCount,
    this.pdfUrl,
    this.description,
    this.estimatedMinutes = 30,
  });

  // Generate chapter titles based on chapter number
  static String getDefaultChapterTitle(int chapterNumber) {
    final titles = [
      'Number System',
      'Algebra',
      'Geometry',
      'Trigonometry',
      'Statistics',
      'Probability',
      'Calculus',
      'Linear Equations',
      'Quadratic Equations',
      'Polynomials',
      'Functions',
      'Matrices',
    ];
    if (chapterNumber <= titles.length) {
      return titles[chapterNumber - 1];
    }
    return 'Chapter $chapterNumber';
  }

  // Create chapters from lesson IDs
  static List<ChapterModel> fromLessonIds(List<String> lessonIds) {
    return lessonIds.asMap().entries.map((entry) {
      final index = entry.key;
      final lessonId = entry.value;
      return ChapterModel(
        id: lessonId,
        title: getDefaultChapterTitle(index + 1),
        chapterNumber: index + 1,
        pageCount: 15 + (index * 5), // Variable page count
        pdfUrl: 'https://example.com/chapter_${index + 1}.pdf',
        estimatedMinutes: 30 + (index * 10),
      );
    }).toList();
  }
}


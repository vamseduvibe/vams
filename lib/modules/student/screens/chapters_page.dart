import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/colors.dart';
import '../../../core/widgets/premium_card.dart';

class ChaptersPage extends StatelessWidget {
  final String standardName;
  final String subjectName;

  const ChaptersPage({
    super.key,
    required this.standardName,
    required this.subjectName,
  });

  // Placeholder chapter data - can be replaced with actual data from backend
  List<Map<String, String>> _getChapters() {
    return [
      {
        'title': 'Chapter 1: Introduction',
        'subtitle': 'Tap to view lessons',
      },
      {
        'title': 'Chapter 2: Numbers and Patterns',
        'subtitle': 'Tap to view lessons',
      },
      {
        'title': 'Chapter 3: Geometry Basics',
        'subtitle': 'Tap to view lessons',
      },
      {
        'title': 'Chapter 4: Fractions and Decimals',
        'subtitle': 'Tap to view lessons',
      },
      {
        'title': 'Chapter 5: Algebra Fundamentals',
        'subtitle': 'Tap to view lessons',
      },
      {
        'title': 'Chapter 6: Data Handling',
        'subtitle': 'Tap to view lessons',
      },
      {
        'title': 'Chapter 7: Measurement',
        'subtitle': 'Tap to view lessons',
      },
      {
        'title': 'Chapter 8: Advanced Topics',
        'subtitle': 'Tap to view lessons',
      },
    ];
  }

  @override
  Widget build(BuildContext context) {
    final chapters = _getChapters();

    return Scaffold(
      backgroundColor: Colors.white, // #FFFFFF
      appBar: AppBar(
        title: Text(
          'Chapters',
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header info
              Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$standardName - $subjectName',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${chapters.length} Chapters Available',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              // Chapters List
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: chapters.length,
                itemBuilder: (context, index) {
                  final chapter = chapters[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: _buildChapterCard(context, chapter, index + 1),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChapterCard(
    BuildContext context,
    Map<String, String> chapter,
    int chapterNumber,
  ) {
    return PremiumCard(
      padding: const EdgeInsets.all(20),
      child: InkWell(
        onTap: () {
          // TODO: Navigate to chapter detail/lessons page
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Opening ${chapter['title']}...'),
              duration: const Duration(seconds: 1),
            ),
          );
        },
        borderRadius: BorderRadius.circular(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Pink accent icon/divider
                Container(
                  width: 4,
                  height: 50,
                  decoration: BoxDecoration(
                    color: const Color(0xFFC2185B), // Pink accent
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 16),
                // Chapter content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        chapter['title']!,
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black, // #000000
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        chapter['subtitle']!,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                // Arrow icon
                Icon(
                  Icons.arrow_forward_ios,
                  size: 18,
                  color: const Color(0xFFC2185B), // Pink accent
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}


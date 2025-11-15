import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/colors.dart';
import '../../../core/widgets/premium_card.dart';
import '../../../models/grade_level_model.dart';
import '../../../core/constants/route_constants.dart';
import '../widgets/navigation_drawer.dart';

class StateSyllabusScreen extends StatefulWidget {
  final String? medium; // 'english' or 'malayalam'

  const StateSyllabusScreen({super.key, this.medium});

  @override
  State<StateSyllabusScreen> createState() => _StateSyllabusScreenState();
}

class _StateSyllabusScreenState extends State<StateSyllabusScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  void _handleDrawerItem(String item) {
    Navigator.of(context).pop(); // Close drawer
    // Handle navigation based on item
    switch (item) {
      case 'home':
        Navigator.of(context).popUntil((route) => route.isFirst);
        break;
      case 'courses':
        Navigator.of(context).pushNamed(RouteConstants.studentCourses);
        break;
      // Add other cases as needed
    }
  }

  // Get classes from 6th to 10th Standard (matching the image)
  List<Map<String, dynamic>> _getStandardClasses() {
    return List.generate(5, (index) {
      final standard = index + 6; // Start from 6th Standard
      return {
        'id': 'standard_$standard',
        'name': '${standard}th Standard',
        'displayName': '${standard}th Standard',
        'order': standard,
        'description': _getStandardDescription(standard),
      };
    });
  }

  String _getStandardDescription(int standard) {
    switch (standard) {
      case 6:
        return 'Sixth Standard - Foundation Level';
      case 7:
        return 'Seventh Standard - Intermediate Level';
      case 8:
        return 'Eighth Standard - Advanced Foundation';
      case 9:
        return 'Ninth Standard - Pre-Board Level';
      case 10:
        return 'Tenth Standard - Board Preparation';
      default:
        return 'Standard Level';
    }
  }

  @override
  Widget build(BuildContext context) {
    final classes = _getStandardClasses();

    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () => _scaffoldKey.currentState?.openDrawer(),
        ),
        title: const Text('Home Page'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              Navigator.of(context).pushNamed(RouteConstants.studentCourses);
            },
          ),
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () {
              // Navigate to profile
            },
          ),
        ],
      ),
      drawer: AppNavigationDrawer(onItemSelected: _handleDrawerItem),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Page Title
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Text(
                  'Available Courses',
                  style: GoogleFonts.poppins(
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              // Class Cards List
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: classes
                      .map((classData) => Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: _buildClassCard(context, classData),
                          ))
                      .toList(),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildClassCard(BuildContext context, Map<String, dynamic> classData) {
    return PremiumCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Class Icon - Light pink rounded square with graduation cap
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.school,
                  color: AppColors.primary,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              // Class Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      classData['displayName'] as String,
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      classData['description'] as String,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // View Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                // Create a GradeLevelModel-like object for navigation
                final gradeLevel = GradeLevelModel(
                  id: classData['id'] as String,
                  name: classData['name'] as String,
                  displayName: classData['displayName'] as String,
                  order: classData['order'] as int,
                  description: classData['description'] as String,
                );
                Navigator.of(context).pushNamed(
                  RouteConstants.subjects,
                  arguments: gradeLevel,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                'View ${classData['displayName']}',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

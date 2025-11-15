import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/colors.dart';
import '../../../core/widgets/premium_card.dart';
import '../../../models/grade_level_model.dart';
import '../../../core/constants/route_constants.dart';
import '../widgets/navigation_drawer.dart';

class CbseSyllabusScreen extends StatefulWidget {
  const CbseSyllabusScreen({super.key});

  @override
  State<CbseSyllabusScreen> createState() => _CbseSyllabusScreenState();
}

class _CbseSyllabusScreenState extends State<CbseSyllabusScreen> {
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

  @override
  Widget build(BuildContext context) {
    // Filter grade levels (exclude Higher Secondary for now, or include all)
    final gradeLevels = GradeLevelModel.allGradeLevels;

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
              // Grade Level Cards List
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: gradeLevels
                      .map((gradeLevel) => Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: _buildGradeLevelCard(context, gradeLevel),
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

  Widget _buildGradeLevelCard(
      BuildContext context, GradeLevelModel gradeLevel) {
    return PremiumCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Grade Icon - Light pink rounded square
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
              // Grade Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      gradeLevel.displayName,
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    if (gradeLevel.description != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        gradeLevel.description!,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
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
                'View ${gradeLevel.displayName}',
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

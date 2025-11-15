import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/colors.dart';
import '../../../core/widgets/premium_card.dart';
import '../../../core/constants/route_constants.dart';
import '../widgets/navigation_drawer.dart';

class MediumSelectionScreen extends StatefulWidget {
  const MediumSelectionScreen({super.key});

  @override
  State<MediumSelectionScreen> createState() => _MediumSelectionScreenState();
}

class _MediumSelectionScreenState extends State<MediumSelectionScreen> {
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

  // Get available mediums
  List<Map<String, dynamic>> _getMediums() {
    return [
      {
        'id': 'english',
        'name': 'English',
        'displayName': 'English Medium',
        'icon': '🇬🇧',
        'description': 'Complete State curriculum in English',
      },
      {
        'id': 'malayalam',
        'name': 'Malayalam',
        'displayName': 'Malayalam Medium',
        'icon': '🇮🇳',
        'description': 'Complete State curriculum in Malayalam',
      },
    ];
  }

  @override
  Widget build(BuildContext context) {
    final mediums = _getMediums();

    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () => _scaffoldKey.currentState?.openDrawer(),
        ),
        title: const Text('Select Medium'),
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
                  'Choose Your Medium',
                  style: GoogleFonts.poppins(
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              // Subtitle
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Text(
                  'Select your preferred language medium to continue',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              // Medium Cards List
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: mediums
                      .map((medium) => Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: _buildMediumCard(context, medium),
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

  Widget _buildMediumCard(BuildContext context, Map<String, dynamic> medium) {
    return PremiumCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Medium Icon - Light pink rounded square with flag
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    medium['icon'] as String,
                    style: const TextStyle(fontSize: 32),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              // Medium Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      medium['displayName'] as String,
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      medium['description'] as String,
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
          // Continue Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                // Navigate to StateSyllabusScreen with selected medium
                Navigator.of(context).pushNamed(
                  RouteConstants.stateSyllabus,
                  arguments: medium['id'] as String,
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
                'Continue with ${medium['name']}',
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







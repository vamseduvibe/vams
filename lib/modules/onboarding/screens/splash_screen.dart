import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/colors.dart';
import '../../../core/constants/route_constants.dart';
import '../../../core/services/auth_service.dart';
import '../../../routes/app_router.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateToNext();
  }

  Future<void> _navigateToNext() async {
    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    try {
      // Try to check if user is logged in (only works if Firebase is initialized)
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        // User is logged in, get role and navigate
        try {
          final authService = AuthService();
          final userData = await authService.getUserData(user.uid);
          if (userData != null && mounted) {
            AppRouter.navigateToRoleDashboard(context, userData.role);
            return;
          } else {
            // Try SharedPreferences fallback
            try {
              final prefs = await SharedPreferences.getInstance();
              final role = prefs.getString('user_role_${user.uid}');
              if (role != null && mounted) {
                debugPrint('Found role in SharedPreferences: $role');
                AppRouter.navigateToRoleDashboard(context, role);
                return;
              }
            } catch (e) {
              debugPrint('Error checking SharedPreferences: $e');
            }
          }
        } catch (e) {
          debugPrint('Error loading user data: $e');
        }
      }
    } catch (e) {
      // Firebase not initialized - just go to login screen
      debugPrint('Firebase not initialized, navigating to login: $e');
    }

    // User is not logged in or Firebase not initialized, go to onboarding first
    if (mounted) {
      Navigator.of(context).pushReplacementNamed(RouteConstants.onboarding);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo
            Image.asset(
              AppConstants.logoPath,
              width: 180,
              height: 180,
              errorBuilder: (context, error, stackTrace) {
                // Fallback if logo doesn't exist yet
                return Container(
                  width: 180,
                  height: 180,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(
                    Icons.school,
                    size: 100,
                    color: AppColors.primary,
                  ),
                );
              },
            ),
            const SizedBox(height: 24),
            // App Name
            Text(
              AppConstants.appName,
              style: GoogleFonts.poppins(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Learn. Grow. Succeed.',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w400,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/colors.dart';
import '../../../core/constants/route_constants.dart';
import '../../../core/widgets/gradient_button.dart';
import '../../../core/widgets/text_styles.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.backgroundGradient,
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Skip button
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Align(
                  alignment: Alignment.topRight,
                  child: TextButton(
                    onPressed: () {
                      Navigator.of(context)
                          .pushReplacementNamed(RouteConstants.login);
                    },
                    child: Text(
                      'Skip',
                      style: AppTextStyles.labelLarge(context).copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
              ),

              // Main content
              Expanded(
                child: Stack(
                  children: [
                    // Decorative elements
                    Positioned(
                      top: 50,
                      left: 20,
                      child: Icon(
                        Icons.auto_awesome,
                        size: 30,
                        color: Colors.white.withOpacity(0.3),
                      ),
                    ),
                    Positioned(
                      top: 100,
                      right: 30,
                      child: Icon(
                        Icons.star,
                        size: 25,
                        color: AppColors.primary.withOpacity(0.3),
                      ),
                    ),
                    Positioned(
                      bottom: 200,
                      left: 30,
                      child: Icon(
                        Icons.auto_awesome,
                        size: 20,
                        color: Colors.white.withOpacity(0.2),
                      ),
                    ),
                    Positioned(
                      bottom: 150,
                      right: 20,
                      child: Icon(
                        Icons.book,
                        size: 35,
                        color: Colors.white.withOpacity(0.2),
                      ),
                    ),

                    // Main content
                    Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Illustration/Logo area with premium styling
                          Container(
                            width: 280,
                            height: 280,
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(40),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primary.withOpacity(0.15),
                                  blurRadius: 30,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(40),
                              child: Padding(
                                padding: const EdgeInsets.all(20),
                                child: Image.asset(
                                  AppConstants.logoPath,
                                  fit: BoxFit.contain,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Icon(
                                      Icons.school,
                                      size: 140,
                                      color: AppColors.primary,
                                    );
                                  },
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 50),

                          // Title
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 32),
                            child: Text(
                              'Welcome to\n${AppConstants.appName}',
                              style: AppTextStyles.headline1(context).copyWith(
                                color: AppColors.textPrimary,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),

                          const SizedBox(height: 20),

                          // Subtitle
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 32),
                            child: Text(
                              'Best LMS Platform to Learn Everything\nFrom One Place',
                              style: AppTextStyles.subtitle1(context),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Get Started Button
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: GradientButton(
                  text: 'Get Started',
                  onPressed: () {
                    Navigator.of(context)
                        .pushReplacementNamed(RouteConstants.login);
                  },
                  width: double.infinity,
                  height: 56,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

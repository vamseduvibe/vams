import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/colors.dart';
import '../../../core/widgets/premium_card.dart';
import '../../../core/widgets/gradient_button.dart';
import '../../../core/services/auth_service.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = AuthService();
    final user = authService.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Profile Header
            PremiumCard(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: AppColors.primaryLight,
                    child: user?.photoURL != null
                        ? ClipOval(
                            child: Image.network(
                              user!.photoURL!,
                              width: 100,
                              height: 100,
                              fit: BoxFit.cover,
                            ),
                          )
                        : Text(
                            user?.displayName?.substring(0, 1).toUpperCase() ??
                                'U',
                            style: GoogleFonts.poppins(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    user?.displayName ?? 'User Name',
                    style: GoogleFonts.poppins(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user?.email ?? 'user@example.com',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  GradientButton(
                    text: 'Edit Profile',
                    onPressed: () {
                      // Navigate to edit profile
                    },
                    width: double.infinity,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Account Information
            Text(
              'Account Information',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),

            PremiumCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  _buildProfileItem(
                    icon: Icons.person,
                    title: 'Full Name',
                    value: user?.displayName ?? 'Not set',
                    onTap: () {
                      // Edit name
                    },
                  ),
                  const Divider(height: 1),
                  _buildProfileItem(
                    icon: Icons.email,
                    title: 'Email',
                    value: user?.email ?? 'Not set',
                    onTap: () {
                      // Edit email
                    },
                  ),
                  const Divider(height: 1),
                  _buildProfileItem(
                    icon: Icons.phone,
                    title: 'Phone Number',
                    value: user?.phoneNumber ?? 'Not set',
                    onTap: () {
                      // Edit phone
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Settings
            Text(
              'Settings',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),

            PremiumCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  _buildProfileItem(
                    icon: Icons.settings,
                    title: 'App Settings',
                    value: '',
                    onTap: () {
                      // Navigate to settings
                    },
                  ),
                  const Divider(height: 1),
                  _buildProfileItem(
                    icon: Icons.notifications,
                    title: 'Notifications',
                    value: '',
                    onTap: () {
                      // Navigate to notifications
                    },
                  ),
                  const Divider(height: 1),
                  _buildProfileItem(
                    icon: Icons.lock,
                    title: 'Change Password',
                    value: '',
                    onTap: () {
                      // Navigate to change password
                    },
                  ),
                  const Divider(height: 1),
                  _buildProfileItem(
                    icon: Icons.help_outline,
                    title: 'Help & Support',
                    value: '',
                    onTap: () {
                      // Navigate to help
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Logout Button
            OutlinedButton(
              onPressed: () {
                _showLogoutDialog(context);
              },
              style: OutlinedButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                side: const BorderSide(color: Colors.red),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Text(
                'Logout',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.red,
                ),
              ),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileItem({
    required IconData icon,
    required String title,
    required String value,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(
        title,
        style: GoogleFonts.poppins(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: AppColors.textPrimary,
        ),
      ),
      subtitle: value.isNotEmpty
          ? Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            )
          : null,
      trailing: const Icon(
        Icons.arrow_forward_ios,
        size: 16,
        color: AppColors.textSecondary,
      ),
      onTap: onTap,
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Logout',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        content: Text(
          'Are you sure you want to logout?',
          style: GoogleFonts.poppins(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('Cancel', style: GoogleFonts.poppins()),
          ),
          GradientButton(
            text: 'Logout',
            onPressed: () async {
              await AuthService().logout();
              if (context.mounted) {
                Navigator.of(context).pop();
                Navigator.of(context).pushReplacementNamed('/');
              }
            },
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          ),
        ],
      ),
    );
  }
}

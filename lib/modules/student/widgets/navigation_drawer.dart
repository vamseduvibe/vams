import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/colors.dart';
import '../../../core/constants/user_roles.dart';
import '../../../providers/auth_provider.dart';

class AppNavigationDrawer extends StatelessWidget {
  final Function(String) onItemSelected;

  const AppNavigationDrawer({
    super.key,
    required this.onItemSelected,
  });

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.currentUser;

    // Get user display name, fallback to email or "Student"
    String displayName = user?.displayName ??
        (user?.email != null ? user!.email.split('@')[0] : 'Student');

    // Get user email
    String userEmail = user?.email ?? 'user@example.com';

    return Drawer(
      child: Column(
        children: [
          // Header with user profile
          Container(
            width: double.infinity,
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 20,
              bottom: 20,
              left: 20,
              right: 20,
            ),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.primary,
                  AppColors.primary.withOpacity(0.8),
                ],
              ),
            ),
            child: Column(
              children: [
                // Profile picture
                CircleAvatar(
                  radius: 40,
                  backgroundColor: Colors.white,
                  backgroundImage: user?.profileImageUrl != null
                      ? NetworkImage(user!.profileImageUrl!)
                      : null,
                  child: user?.profileImageUrl == null
                      ? Icon(
                          Icons.person,
                          size: 40,
                          color: AppColors.primary,
                        )
                      : null,
                ),
                const SizedBox(height: 16),
                // Welcome message with user name
                Text(
                  'Welcome, $displayName 👋',
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                // User email
                Text(
                  userEmail,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: Colors.white.withOpacity(0.9),
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),

          // Menu items
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _buildMenuItem(
                  context,
                  icon: Icons.home,
                  title: 'Home',
                  onTap: () => onItemSelected('home'),
                ),
                _buildMenuItem(
                  context,
                  icon: Icons.book,
                  title: 'My Courses',
                  onTap: () => onItemSelected('courses'),
                ),
                _buildMenuItem(
                  context,
                  icon: Icons.person,
                  title: 'Student Profile',
                  onTap: () => onItemSelected('profile'),
                ),
                _buildMenuItem(
                  context,
                  icon: Icons.analytics,
                  title: 'Progress',
                  onTap: () => onItemSelected('progress'),
                ),
                if (user?.role == UserRole.student)
                  _buildMenuItem(
                    context,
                    icon: Icons.family_restroom,
                    title: 'Parent View',
                    onTap: () => onItemSelected('parent'),
                  ),
                const Divider(),
                _buildMenuItem(
                  context,
                  icon: Icons.settings,
                  title: 'Settings',
                  onTap: () => onItemSelected('settings'),
                ),
                _buildMenuItem(
                  context,
                  icon: Icons.help_outline,
                  title: 'Help & Support',
                  onTap: () => onItemSelected('help'),
                ),
                _buildMenuItem(
                  context,
                  icon: Icons.logout,
                  title: 'Logout',
                  onTap: () {
                    authProvider.logout();
                    Navigator.of(context).pop();
                  },
                  textColor: AppColors.error,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? textColor,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: textColor ?? AppColors.textPrimary,
      ),
      title: Text(
        title,
        style: GoogleFonts.poppins(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: textColor ?? AppColors.textPrimary,
        ),
      ),
      onTap: onTap,
    );
  }
}

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/colors.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/constants/route_constants.dart';
import '../../../core/constants/user_roles.dart';
import '../../../routes/app_router.dart';
import '../../../models/user_model.dart';

class LoginForm extends StatefulWidget {
  const LoginForm({super.key});

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;
  bool _isPhoneLogin = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final authService = AuthService();
      final result = _isPhoneLogin
          ? await authService.loginWithPhone(
              phoneNumber: _emailController.text.trim(),
              password: _passwordController.text,
            )
          : await authService.loginWithEmail(
              email: _emailController.text.trim(),
              password: _passwordController.text,
            );

      if (!mounted) return;

      if (result['success'] == true) {
        // Get user data and navigate
        try {
          final user = result['user'];
          if (user != null && user.uid != null) {
            // Try to get user data (with SharedPreferences fallback)
            UserModel? userData;
            try {
              userData = await authService.getUserData(user.uid);
              print('getUserData result: ${userData?.role ?? "null"}');
            } catch (e) {
              print('Error calling getUserData: $e');
            }

            // If getUserData didn't return data, try SharedPreferences directly
            if (userData == null) {
              print(
                  '⚠️ User data is null, checking SharedPreferences directly...');
              print('   Looking for UID: ${user.uid}');
              try {
                final prefs = await SharedPreferences.getInstance();
                final roleKey = 'user_role_${user.uid}';
                final role = prefs.getString(roleKey);
                final email = prefs.getString('user_email_${user.uid}');
                final displayName =
                    prefs.getString('user_displayName_${user.uid}');

                print('   SharedPreferences check:');
                print('   - Role key: $roleKey');
                print('   - Role value: $role');
                print('   - Email: $email');
                print('   - DisplayName: $displayName');

                // List all keys containing this UID for debugging
                final allKeys = prefs.getKeys();
                final matchingKeys =
                    allKeys.where((k) => k.contains(user.uid)).toList();
                print('   - All keys with UID: $matchingKeys');

                // Also try to find role by email if UID lookup fails
                if (role == null || role.isEmpty) {
                  print('   Trying to find role by email...');
                  final emailKeys =
                      allKeys.where((k) => k.contains('user_email_')).toList();
                  for (final key in emailKeys) {
                    final storedEmail = prefs.getString(key);
                    if (storedEmail == user.email) {
                      // Found matching email, extract UID from key
                      final storedUid = key.replaceFirst('user_email_', '');
                      final storedRole =
                          prefs.getString('user_role_$storedUid');
                      if (storedRole != null && storedRole.isNotEmpty) {
                        print(
                            '   ✅ Found role by email: $storedRole (UID: $storedUid)');
                        // Update with current UID
                        await prefs.setString(
                            'user_role_${user.uid}', storedRole);
                        await prefs.setString(
                            'user_email_${user.uid}', user.email ?? '');
                        userData = UserModel(
                          uid: user.uid,
                          email: user.email ?? '',
                          displayName:
                              displayName ?? user.displayName ?? 'User',
                          role: storedRole,
                          createdAt: DateTime.now(),
                          isDemo: false,
                        );
                        break;
                      }
                    }
                  }
                }

                if (role != null && role.isNotEmpty && userData == null) {
                  // Create a minimal UserModel from SharedPreferences
                  userData = UserModel(
                    uid: user.uid,
                    email: email ?? user.email ?? '',
                    displayName: displayName ?? user.displayName ?? 'User',
                    role: role,
                    createdAt: DateTime.now(),
                    isDemo: false,
                  );
                  print(
                      '✅ Created UserModel from SharedPreferences with role: $role');
                } else if (userData == null) {
                  print('❌ Role is null or empty in SharedPreferences');
                }
              } catch (e) {
                print('❌ Error checking SharedPreferences directly: $e');
              }
            }

            // Navigate based on role
            if (userData != null && userData.role.isNotEmpty && mounted) {
              print('✅ Navigating to dashboard for role: ${userData.role}');
              AppRouter.navigateToRoleDashboard(context, userData.role);
            } else {
              // No role found anywhere, show error and allow manual role selection
              print('❌ No role found for user ${user.uid}');
              if (mounted) {
                _showRoleSelectionDialog(context, user.uid, user.email ?? '');
              }
            }
          } else {
            // User object is null
            print('❌ User object is null after login');
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content:
                      const Text('Login successful but user data is missing.'),
                  backgroundColor: AppColors.warning,
                ),
              );
            }
          }
        } catch (navError) {
          print('Error during navigation: $navError');
          // Even if navigation fails, try to navigate to student dashboard
          if (mounted) {
            try {
              AppRouter.navigateToRoleDashboard(context, UserRole.student);
            } catch (e) {
              print('Failed to navigate: $e');
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                      'Login successful but navigation failed. Please restart the app.'),
                  backgroundColor: AppColors.warning,
                ),
              );
            }
          }
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Login failed'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('An error occurred: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Toggle between Email and Phone
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: TextButton.icon(
                  onPressed: () {
                    setState(() {
                      _isPhoneLogin = false;
                    });
                  },
                  icon: Icon(
                    Icons.email,
                    color: _isPhoneLogin
                        ? AppColors.textSecondary
                        : AppColors.primary,
                    size: 20,
                  ),
                  label: Text(
                    'Email',
                    style: TextStyle(
                      color: _isPhoneLogin
                          ? AppColors.textSecondary
                          : AppColors.primary,
                      fontWeight:
                          _isPhoneLogin ? FontWeight.normal : FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
              Flexible(
                child: TextButton.icon(
                  onPressed: () {
                    setState(() {
                      _isPhoneLogin = true;
                    });
                  },
                  icon: Icon(
                    Icons.phone,
                    color: _isPhoneLogin
                        ? AppColors.primary
                        : AppColors.textSecondary,
                    size: 20,
                  ),
                  label: Text(
                    'Phone',
                    style: TextStyle(
                      color: _isPhoneLogin
                          ? AppColors.primary
                          : AppColors.textSecondary,
                      fontWeight:
                          _isPhoneLogin ? FontWeight.w600 : FontWeight.normal,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          // Email/Phone Field
          TextFormField(
            key: const ValueKey('login_email'),
            controller: _emailController,
            keyboardType: _isPhoneLogin
                ? TextInputType.phone
                : TextInputType.emailAddress,
            autofillHints: _isPhoneLogin
                ? const [AutofillHints.telephoneNumber]
                : const [AutofillHints.email],
            decoration: InputDecoration(
              labelText: _isPhoneLogin ? 'Phone Number' : 'Email',
              prefixIcon: Icon(_isPhoneLogin ? Icons.phone : Icons.email),
              hintText: _isPhoneLogin
                  ? 'Enter your phone number'
                  : 'Enter your email',
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return _isPhoneLogin
                    ? 'Please enter phone number'
                    : 'Please enter email';
              }
              if (!_isPhoneLogin && !value.contains('@')) {
                return 'Please enter a valid email';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          // Password Field
          TextFormField(
            key: const ValueKey('login_password'),
            controller: _passwordController,
            obscureText: _obscurePassword,
            autofillHints: const [AutofillHints.password],
            decoration: InputDecoration(
              labelText: 'Password',
              prefixIcon: const Icon(Icons.lock),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscurePassword ? Icons.visibility : Icons.visibility_off,
                ),
                onPressed: () {
                  setState(() {
                    _obscurePassword = !_obscurePassword;
                  });
                },
              ),
              hintText: 'Enter your password',
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter password';
              }
              if (value.length < 6) {
                return 'Password must be at least 6 characters';
              }
              return null;
            },
          ),
          const SizedBox(height: 8),
          // Forgot Password
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () {
                Navigator.of(context).pushNamed(RouteConstants.forgotPassword);
              },
              child: const Text('Forgot Password?'),
            ),
          ),
          const SizedBox(height: 24),
          // Login Button
          ElevatedButton(
            onPressed: _isLoading ? null : _handleLogin,
            child: _isLoading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white),
                  )
                : const Text('Login'),
          ),
        ],
      ),
    );
  }

  // Show dialog to select role if role is missing
  Future<void> _showRoleSelectionDialog(
      BuildContext context, String uid, String email) async {
    String? selectedRole = UserRole.student; // Default to student

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(
          'Select Your Role',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        content: StatefulBuilder(
          builder: (context, setState) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'No role found for your account. Please select your role:',
                  style: GoogleFonts.poppins(),
                ),
                const SizedBox(height: 16),
                ...UserRole.getAllRoles().map((role) {
                  return RadioListTile<String>(
                    title: Text(
                      role.toUpperCase(),
                      style: GoogleFonts.poppins(),
                    ),
                    value: role,
                    groupValue: selectedRole,
                    onChanged: (value) {
                      setState(() {
                        selectedRole = value;
                      });
                    },
                  );
                }).toList(),
              ],
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              // Logout if user cancels
              AuthService().logout();
            },
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: selectedRole == null
                ? null
                : () async {
                    if (selectedRole != null) {
                      // Save role to SharedPreferences
                      try {
                        final prefs = await SharedPreferences.getInstance();
                        await prefs.setString('user_role_$uid', selectedRole!);
                        await prefs.setString('user_email_$uid', email);
                        print(
                            '✅ Saved role to SharedPreferences: $selectedRole');

                        Navigator.of(context).pop();
                        // Navigate to the selected role's dashboard
                        if (context.mounted) {
                          AppRouter.navigateToRoleDashboard(
                              context, selectedRole!);
                        }
                      } catch (e) {
                        print('Error saving role: $e');
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Error saving role: $e'),
                              backgroundColor: AppColors.error,
                            ),
                          );
                        }
                      }
                    }
                  },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
            ),
            child: const Text('Continue'),
          ),
        ],
      ),
    );
  }
}

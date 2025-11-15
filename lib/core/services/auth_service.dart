import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/user_model.dart';
import '../constants/app_constants.dart';
import '../constants/user_roles.dart';
import 'device_service.dart';
import 'dart:math';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final DeviceService _deviceService = DeviceService();

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Auth state stream
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Login with email and password
  Future<Map<String, dynamic>> loginWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      if (credential.user != null) {
        // Check if user document exists, if not create it
        // Make this non-blocking to avoid Firestore permission errors
        DocumentSnapshot? userDoc;
        try {
          userDoc = await _firestore
              .collection(AppConstants.usersCollection)
              .doc(credential.user!.uid)
              .get();
        } catch (e) {
          print('Warning: Could not read user document: $e');
          // Continue anyway - user document will be created below
          userDoc = null;
        }

        String? userRole;
        if (userDoc == null || !userDoc.exists) {
          // User document doesn't exist (from non-blocking registration)
          // Try to get role from SharedPreferences first
          try {
            final prefs = await SharedPreferences.getInstance();
            userRole = prefs.getString('user_role_${credential.user!.uid}');
            print('Found role in SharedPreferences during login: $userRole');
          } catch (e) {
            print('Warning: Could not read SharedPreferences: $e');
          }

          // Create a basic user document now
          try {
            await _firestore
                .collection(AppConstants.usersCollection)
                .doc(credential.user!.uid)
                .set({
              'email': credential.user!.email ?? '',
              'displayName': credential.user!.displayName ?? 'User',
              'role':
                  userRole ?? UserRole.student, // Use stored role or default
              'isDemo': false,
              'createdAt': FieldValue.serverTimestamp(),
              'lastLoginAt': FieldValue.serverTimestamp(),
            }, SetOptions(merge: false));
            print(
                'Created missing user document during login with role: ${userRole ?? UserRole.student}');

            // Save role to SharedPreferences if we found it or set default
            if (userRole == null) {
              userRole = UserRole.student;
            }
            try {
              final prefs = await SharedPreferences.getInstance();
              await prefs.setString(
                  'user_role_${credential.user!.uid}', userRole);
              await prefs.setString('user_email_${credential.user!.uid}',
                  credential.user!.email ?? '');
              print(
                  '✅ Saved role to SharedPreferences during login: $userRole');
            } catch (e) {
              print('Warning: Could not save role to SharedPreferences: $e');
            }
          } catch (e) {
            print('Warning: Could not create user document: $e');
            // Continue anyway - user can still login
          }
        } else {
          // Document exists - get role from Firestore and save to SharedPreferences
          try {
            final userData = userDoc.data() as Map<String, dynamic>?;
            userRole = userData?['role'] as String?;
            print('Found role in Firestore during login: $userRole');

            // Save to SharedPreferences for faster future lookups
            if (userRole != null) {
              try {
                final prefs = await SharedPreferences.getInstance();
                await prefs.setString(
                    'user_role_${credential.user!.uid}', userRole);
                await prefs.setString('user_email_${credential.user!.uid}',
                    credential.user!.email ?? '');
                print(
                    '✅ Saved role from Firestore to SharedPreferences: $userRole');
              } catch (e) {
                print('Warning: Could not save role to SharedPreferences: $e');
              }
            }
          } catch (e) {
            print('Warning: Could not read role from Firestore: $e');
          }

          // Update last login if document exists
          try {
            await _firestore
                .collection(AppConstants.usersCollection)
                .doc(credential.user!.uid)
                .update({
              'lastLoginAt': FieldValue.serverTimestamp(),
            });
          } catch (e) {
            print('Warning: Could not update lastLoginAt: $e');
            // Continue anyway - not critical
          }
        }

        // Check device registration (non-blocking)
        try {
          final deviceAllowed = await _deviceService.checkAndRegisterDevice(
            credential.user!.uid,
          );

          if (!deviceAllowed) {
            await _auth.signOut();
            return {
              'success': false,
              'message':
                  'You can only be logged in on one device at a time. Please log out from your previous device first.',
            };
          }
        } catch (e) {
          print('Warning: Device check failed: $e');
          // Continue anyway - allow login
        }

        return {
          'success': true,
          'user': credential.user,
        };
      }

      return {
        'success': false,
        'message': 'Login failed. Please try again.',
      };
    } on FirebaseAuthException catch (e) {
      String message = 'An error occurred';
      switch (e.code) {
        case 'user-not-found':
          message = 'No user found with this email.';
          break;
        case 'wrong-password':
          message = 'Incorrect password.';
          break;
        case 'invalid-email':
          message = 'Invalid email address.';
          break;
        case 'user-disabled':
          message = 'This account has been disabled.';
          break;
        default:
          message = e.message ?? 'Authentication failed.';
      }
      return {
        'success': false,
        'message': message,
      };
    } on FirebaseException catch (e) {
      // Handle Firestore errors
      String message = 'Login failed';
      if (e.code == 'permission-denied') {
        message = 'Permission denied. Please check Firestore security rules.';
      } else if (e.code == 'unavailable') {
        message = 'Service unavailable. Please check your internet connection.';
      } else {
        message = e.message ?? 'Login failed. Please try again.';
      }
      print('FirebaseException during login: $e');
      return {
        'success': false,
        'message': message,
      };
    } catch (e, stackTrace) {
      print('Unexpected error during login: $e');
      print('Stack trace: $stackTrace');
      return {
        'success': false,
        'message': 'An unexpected error occurred: ${e.toString()}',
      };
    }
  }

  // Login with phone and password (email is phone number)
  Future<Map<String, dynamic>> loginWithPhone({
    required String phoneNumber,
    required String password,
  }) async {
    // For phone login, we use phone number as email
    // In production, you might want a separate phone authentication flow
    return loginWithEmail(email: phoneNumber, password: password);
  }

  // Register new user
  Future<Map<String, dynamic>> register({
    required String email,
    String? phoneNumber,
    required String password,
    required String displayName,
    required String role,
    String? referralCode,
  }) async {
    try {
      // Create Firebase Auth user
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      if (credential.user == null) {
        return {
          'success': false,
          'message': 'Registration failed. Please try again.',
        };
      }

      // Update display name
      await credential.user!.updateDisplayName(displayName);

      // Handle referral code if provided
      String? executiveId;
      String? managerId;
      if (referralCode != null && referralCode.isNotEmpty) {
        final referralResult = await _processReferralCode(
          referralCode,
          credential.user!.uid,
        );
        executiveId = referralResult['executiveId'];
        managerId = referralResult['managerId'];
      }

      // Generate referral code for executives/managers
      String? generatedReferralCode;
      if (role == UserRole.executive || role == UserRole.manager) {
        generatedReferralCode = _generateReferralCode();
      }

      // Create user document in Firestore
      final userData = {
        'email': email.trim(),
        'phoneNumber': phoneNumber,
        'displayName': displayName,
        'role': role,
        'isDemo': false,
        'createdAt': FieldValue.serverTimestamp(),
        'lastLoginAt': FieldValue.serverTimestamp(),
        if (executiveId != null) 'managerId': managerId,
        if (generatedReferralCode != null)
          'referralCode': generatedReferralCode,
        if (role == UserRole.student && phoneNumber != null)
          'studentId': credential.user!.uid,
      };

      // Store role in SharedPreferences as fallback (in case Firestore fails)
      try {
        final prefs = await SharedPreferences.getInstance();
        final uid = credential.user!.uid;
        await prefs.setString('user_role_$uid', role);
        await prefs.setString('user_email_$uid', email.trim());
        await prefs.setString('user_displayName_$uid', displayName);
        print('✅ Stored user role in SharedPreferences: role=$role, uid=$uid');
        print(
            '   Keys stored: user_role_$uid, user_email_$uid, user_displayName_$uid');
        // Verify it was stored
        final verifyRole = prefs.getString('user_role_$uid');
        print('   Verification: Retrieved role = $verifyRole');
      } catch (e) {
        print('❌ Warning: Could not store role in SharedPreferences: $e');
      }

      // Create user document in Firestore
      // Use set() with merge: false to explicitly create (not update)
      // NOTE: Made non-blocking so registration can succeed even if Firestore write fails
      // User document can be created later or manually fixed
      try {
        print('Creating user document in Firestore...');
        print('User UID: ${credential.user!.uid}');
        print('User data: $userData');
        print('Collection: ${AppConstants.usersCollection}');

        // Verify user is authenticated
        if (_auth.currentUser == null) {
          print('WARNING: User is not authenticated after registration');
        } else {
          // Create the document - set() will create if it doesn't exist
          await _firestore
              .collection(AppConstants.usersCollection)
              .doc(credential.user!.uid)
              .set(userData, SetOptions(merge: false));
          print('User document created successfully!');
        }
      } catch (firestoreError) {
        // Log error but don't fail registration - user can still login
        // Firestore document can be created later or rules can be fixed
        // Role is stored in SharedPreferences as fallback
        print(
            'WARNING: Firestore error creating user document: $firestoreError');
        print(
            'Registration will continue - user can login, but Firestore document may be missing');
        print(
            'Fix Firestore rules to allow document creation, then user can update their profile');
        print('Using SharedPreferences fallback for role');
      }

      // Register device (non-blocking for web)
      try {
        await _deviceService.checkAndRegisterDevice(credential.user!.uid);
      } catch (e) {
        // Device registration failure shouldn't block registration
        print('Device registration warning: $e');
      }

      // Save referral usage if applicable
      if (referralCode != null && executiveId != null) {
        await _firestore.collection(AppConstants.referralsCollection).add({
          'code': referralCode,
          'executiveId': executiveId,
          'userId': credential.user!.uid,
          'usedAt': FieldValue.serverTimestamp(),
        });
      }

      return {
        'success': true,
        'user': credential.user,
      };
    } on FirebaseAuthException catch (e) {
      String message = 'Registration failed';
      switch (e.code) {
        case 'weak-password':
          message = 'Password is too weak.';
          break;
        case 'email-already-in-use':
          message = 'An account already exists with this email.';
          break;
        case 'invalid-email':
          message = 'Invalid email address.';
          break;
        default:
          message = e.message ?? 'Registration failed.';
      }
      return {
        'success': false,
        'message': message,
      };
    } on FirebaseException catch (e) {
      // Handle Firestore errors
      String errorMessage = 'Registration failed';
      if (e.code == 'permission-denied') {
        errorMessage =
            'Permission denied. Please check Firestore security rules.';
      } else if (e.code == 'unavailable') {
        errorMessage =
            'Service unavailable. Please check your internet connection.';
      } else {
        errorMessage = e.message ?? 'Registration failed. Please try again.';
      }
      return {
        'success': false,
        'message': errorMessage,
      };
    } catch (e) {
      // Provide more detailed error message
      String errorMessage = 'Registration failed';
      if (e.toString().contains('permission-denied')) {
        errorMessage =
            'Permission denied. Please check Firestore security rules.';
      } else if (e.toString().contains('network')) {
        errorMessage = 'Network error. Please check your internet connection.';
      } else if (e.toString().isNotEmpty) {
        errorMessage = 'Error: ${e.toString()}';
      }

      return {
        'success': false,
        'message': errorMessage,
      };
    }
  }

  // Process referral code
  Future<Map<String, String?>> _processReferralCode(
    String code,
    String userId,
  ) async {
    try {
      final userQuery = await _firestore
          .collection(AppConstants.usersCollection)
          .where('referralCode', isEqualTo: code)
          .limit(1)
          .get();

      if (userQuery.docs.isEmpty) {
        return {'executiveId': null, 'managerId': null};
      }

      final executiveDoc = userQuery.docs.first;
      final executiveData = executiveDoc.data();
      final executiveRole = executiveData['role'] as String?;

      if (executiveRole == UserRole.executive) {
        return {
          'executiveId': executiveDoc.id,
          'managerId': executiveData['managerId'] as String?,
        };
      }

      return {'executiveId': null, 'managerId': null};
    } catch (e) {
      return {'executiveId': null, 'managerId': null};
    }
  }

  // Generate unique referral code
  String _generateReferralCode() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final random = Random();
    return String.fromCharCodes(Iterable.generate(
      8,
      (_) => chars.codeUnitAt(random.nextInt(chars.length)),
    ));
  }

  // Logout
  Future<void> logout() async {
    try {
      final user = _auth.currentUser;
      if (user != null) {
        await _deviceService.logoutDevice(user.uid);
      }
      await _auth.signOut();
    } catch (e) {
      print('Error logging out: $e');
    }
  }

  // Get user data from Firestore with SharedPreferences fallback
  Future<UserModel?> getUserData(String uid) async {
    try {
      final doc = await _firestore
          .collection(AppConstants.usersCollection)
          .doc(uid)
          .get();

      if (doc.exists) {
        return UserModel.fromMap(doc.data()!, uid);
      }

      // If Firestore document doesn't exist, try SharedPreferences fallback
      print(
          'Firestore document not found, trying SharedPreferences fallback...');
      return await _getUserDataFromSharedPreferences(uid);
    } catch (e) {
      print('Error getting user data from Firestore: $e');
      // Try SharedPreferences fallback
      print('Trying SharedPreferences fallback...');
      return await _getUserDataFromSharedPreferences(uid);
    }
  }

  // Get user data from SharedPreferences (fallback when Firestore fails)
  Future<UserModel?> _getUserDataFromSharedPreferences(String uid) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final role = prefs.getString('user_role_$uid');
      final email = prefs.getString('user_email_$uid');
      final displayName = prefs.getString('user_displayName_$uid');

      print('🔍 SharedPreferences lookup for UID: $uid');
      print('   - Role: $role');
      print('   - Email: $email');
      print('   - DisplayName: $displayName');

      // Only require role - email and displayName are optional
      if (role != null && role.isNotEmpty) {
        print('✅ Found role in SharedPreferences: $role');
        // Create a minimal UserModel from SharedPreferences data
        // Use Firebase Auth user data as fallback for email/displayName
        final currentUser = _auth.currentUser;
        return UserModel(
          uid: uid,
          email: email ?? currentUser?.email ?? 'user@example.com',
          displayName: displayName ?? currentUser?.displayName ?? 'User',
          role: role,
          createdAt: DateTime.now(),
          isDemo: false,
        );
      } else {
        print('❌ No role found in SharedPreferences for UID: $uid');
        // Debug: List all keys to see what's stored
        final allKeys = prefs.getKeys();
        print(
            '   Available SharedPreferences keys: ${allKeys.where((k) => k.contains(uid)).toList()}');
      }
      return null;
    } catch (e) {
      print('❌ Error getting user data from SharedPreferences: $e');
      return null;
    }
  }

  // Forgot password
  Future<Map<String, dynamic>> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      return {
        'success': true,
        'message': 'Password reset email sent. Please check your inbox.',
      };
    } on FirebaseAuthException catch (e) {
      return {
        'success': false,
        'message': e.message ?? 'Failed to send password reset email.',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'An error occurred. Please try again.',
      };
    }
  }
}

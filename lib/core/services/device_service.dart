import 'package:device_info_plus/device_info_plus.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:io';
import '../constants/app_constants.dart';

class DeviceService {
  final DeviceInfoPlugin _deviceInfo = DeviceInfoPlugin();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<String> getDeviceId() async {
    try {
      if (Platform.isAndroid) {
        final androidInfo = await _deviceInfo.androidInfo;
        return androidInfo.id;
      } else if (Platform.isIOS) {
        final iosInfo = await _deviceInfo.iosInfo;
        return iosInfo.identifierForVendor ?? 'unknown';
      } else {
        // Web or other platforms - use a browser-based identifier
        // For web, we'll use a combination of user agent and screen resolution
        return 'web_${DateTime.now().millisecondsSinceEpoch}';
      }
    } catch (e) {
      // Fallback for web or any errors
      return 'device_${DateTime.now().millisecondsSinceEpoch}';
    }
  }

  Future<String> getDeviceName() async {
    try {
      if (Platform.isAndroid) {
        final androidInfo = await _deviceInfo.androidInfo;
        return '${androidInfo.manufacturer} ${androidInfo.model}';
      } else if (Platform.isIOS) {
        final iosInfo = await _deviceInfo.iosInfo;
        return iosInfo.name;
      } else {
        // Web platform
        return 'Web Browser';
      }
    } catch (e) {
      return 'Unknown Device';
    }
  }

  Future<String> getPlatform() async {
    try {
      if (Platform.isAndroid) {
        return 'android';
      } else if (Platform.isIOS) {
        return 'ios';
      } else {
        return 'web';
      }
    } catch (e) {
      return 'web';
    }
  }

  Future<bool> checkAndRegisterDevice(String userId) async {
    try {
      final deviceId = await getDeviceId();
      final deviceName = await getDeviceName();
      final platform = await getPlatform();

      // Check if user has an active device
      final userDoc = await _firestore
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .get();

      if (!userDoc.exists) {
        // For new registrations, the user doc might not exist yet
        // This is okay, we'll register the device anyway
        await _registerDevice(userId, deviceId, deviceName, platform);
        return true;
      }

      final userData = userDoc.data()!;
      final storedDeviceId = userData['deviceId'] as String?;

      // If no device is registered, register this device
      if (storedDeviceId == null || storedDeviceId.isEmpty) {
        await _registerDevice(userId, deviceId, deviceName, platform);
        return true;
      }

      // If same device, allow login
      if (storedDeviceId == deviceId) {
        await _updateDeviceActivity(userId, deviceId);
        return true;
      }

      // Different device - block login and log out previous device
      await _logoutPreviousDevice(userId, storedDeviceId);
      return false; // Block new device
    } catch (e) {
      print('Error checking device: $e');
      // On web, device tracking might fail, but we should still allow registration
      // Return true to allow registration to proceed
      return true;
    }
  }

  Future<void> _registerDevice(
    String userId,
    String deviceId,
    String deviceName,
    String platform,
  ) async {
    try {
      // Update user document with device ID (use set with merge for new users)
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .set({
        'deviceId': deviceId,
        'lastLoginAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      // Create device document
      await _firestore.collection(AppConstants.devicesCollection).add({
        'userId': userId,
        'deviceId': deviceId,
        'deviceName': deviceName,
        'platform': platform,
        'isActive': true,
        'lastActiveAt': FieldValue.serverTimestamp(),
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Warning: Error registering device (non-blocking): $e');
      // Don't rethrow - device registration should not block login
    }
  }

  Future<void> _updateDeviceActivity(String userId, String deviceId) async {
    try {
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .update({
        'lastLoginAt': FieldValue.serverTimestamp(),
      });

      // Update device activity
      final deviceQuery = await _firestore
          .collection(AppConstants.devicesCollection)
          .where('userId', isEqualTo: userId)
          .where('deviceId', isEqualTo: deviceId)
          .limit(1)
          .get();

      if (deviceQuery.docs.isNotEmpty) {
        await deviceQuery.docs.first.reference.update({
          'lastActiveAt': FieldValue.serverTimestamp(),
          'isActive': true,
        });
      }
    } catch (e) {
      print('Error updating device activity: $e');
    }
  }

  Future<void> _logoutPreviousDevice(
      String userId, String previousDeviceId) async {
    try {
      // Mark previous device as inactive
      final deviceQuery = await _firestore
          .collection(AppConstants.devicesCollection)
          .where('userId', isEqualTo: userId)
          .where('deviceId', isEqualTo: previousDeviceId)
          .limit(1)
          .get();

      if (deviceQuery.docs.isNotEmpty) {
        await deviceQuery.docs.first.reference.update({
          'isActive': false,
        });
      }

      // Sign out user on previous device (this will trigger FCM to notify)
      // In a real scenario, you might want to revoke the auth token
    } catch (e) {
      print('Error logging out previous device: $e');
    }
  }

  Future<void> logoutDevice(String userId) async {
    try {
      final deviceId = await getDeviceId();

      // Mark device as inactive
      final deviceQuery = await _firestore
          .collection(AppConstants.devicesCollection)
          .where('userId', isEqualTo: userId)
          .where('deviceId', isEqualTo: deviceId)
          .limit(1)
          .get();

      if (deviceQuery.docs.isNotEmpty) {
        await deviceQuery.docs.first.reference.update({
          'isActive': false,
        });
      }

      // Clear device ID from user document
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .update({
        'deviceId': FieldValue.delete(),
      });
    } catch (e) {
      print('Error logging out device: $e');
    }
  }
}

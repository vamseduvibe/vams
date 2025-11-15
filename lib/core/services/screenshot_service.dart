import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';

/// Service to handle screenshot blocking for content protection
/// Note: Screenshot blocking requires native implementation
/// For web, this is not possible. For mobile, use native plugins or custom implementation.
class ScreenshotService {
  static const MethodChannel _channel = MethodChannel('screenshot_block');

  /// Enable screenshot blocking
  /// Returns true if successful, false otherwise
  static Future<bool> enableScreenshotBlock() async {
    if (kIsWeb) {
      // Screenshot blocking is not possible on web
      return false;
    }

    try {
      final result = await _channel.invokeMethod<bool>('enableScreenshotBlock');
      return result ?? false;
    } catch (e) {
      print('Error enabling screenshot block: $e');
      // If native implementation is not available, return false
      return false;
    }
  }

  /// Disable screenshot blocking
  static Future<bool> disableScreenshotBlock() async {
    if (kIsWeb) {
      return false;
    }

    try {
      final result =
          await _channel.invokeMethod<bool>('disableScreenshotBlock');
      return result ?? false;
    } catch (e) {
      print('Error disabling screenshot block: $e');
      return false;
    }
  }

  /// Check if screenshot blocking is available
  static Future<bool> isScreenshotBlockAvailable() async {
    if (kIsWeb) {
      return false;
    }

    try {
      final result = await _channel.invokeMethod<bool>('isAvailable');
      return result ?? false;
    } catch (e) {
      return false;
    }
  }
}



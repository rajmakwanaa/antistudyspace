import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';

/// Service to interact with the Native Android Accessibility service
/// to block configured apps during a strict focus session.
class AppBlockerService {
  AppBlockerService._();

  static const MethodChannel _channel = MethodChannel('com.example.antistudyspace/app_blocker');

  /// Start blocking the given list of package names.
  static Future<bool> startBlocking(List<String> packagesToBlock) async {
    try {
      final result = await _channel.invokeMethod<bool>('startBlocking', {
        'packages': packagesToBlock,
      });
      return result ?? false;
    } on PlatformException catch (e) {
      debugPrint('Failed to start blocking: ${e.message}');
      return false;
    }
  }

  /// Stop the active app blocking session.
  static Future<bool> stopBlocking() async {
    try {
      final result = await _channel.invokeMethod<bool>('stopBlocking');
      return result ?? false;
    } on PlatformException catch (e) {
      debugPrint('Failed to stop blocking: ${e.message}');
      return false;
    }
  }

  /// Check if the native accessibility service is enabled.
  static Future<bool> isServiceEnabled() async {
    try {
      final result = await _channel.invokeMethod<bool>('isServiceEnabled');
      return result ?? false;
    } on PlatformException catch (e) {
      debugPrint('Failed to check service status: ${e.message}');
      return false;
    }
  }

  /// Open Android Accessibility Settings to allow user to enable the service.
  static Future<void> openAccessibilitySettings() async {
    try {
      await _channel.invokeMethod('openAccessibilitySettings');
    } on PlatformException catch (e) {
      debugPrint('Failed to open settings: ${e.message}');
    }
  }
}

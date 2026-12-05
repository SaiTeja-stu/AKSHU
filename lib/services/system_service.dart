import 'package:flutter/services.dart';

class SystemService {
  static const MethodChannel _systemChannel = MethodChannel('com.akshu.assistant/system');
  static const MethodChannel _launcherChannel = MethodChannel('com.akshu.assistant/app_launcher');
  static const MethodChannel _assistChannel = MethodChannel('com.akshu.assistant/assist');

  static Future<bool> startWakeService() async => true;
  static Future<bool> stopWakeService() async => true;
  static Future<bool> isWakeServiceRunning() async => false;
  static Future<bool> pauseWakeAudio() async => true;
  static Future<bool> resumeWakeAudio() async => true;

  static Future<bool> hasOverlayPermission() async {
    try {
      final res = await _systemChannel.invokeMethod<bool>('hasOverlayPermission');
      return res ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> requestOverlayPermission() async {
    try {
      final res = await _systemChannel.invokeMethod<bool>('requestOverlayPermission');
      return res ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> hasRecordAudioPermission() async {
    try {
      final res = await _systemChannel.invokeMethod<bool>('hasRecordAudioPermission');
      return res ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> requestRecordAudioPermission() async {
    try {
      final res = await _systemChannel.invokeMethod<bool>('requestRecordAudioPermission');
      return res ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> openDefaultAssistantSettings() async {
    try {
      final res = await _systemChannel.invokeMethod<bool>('openDefaultAssistantSettings');
      return res ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Launch any app on the phone by name or package with ZERO battery drain
  static Future<bool> launchApp(String appName) async {
    try {
      final res = await _launcherChannel.invokeMethod<bool>('launchApp', {'query': appName});
      return res ?? false;
    } catch (e) {
      print('Launch app error: $e');
      return false;
    }
  }

  /// Execute system actions like Camera, Dial, Search, YouTube Search, UPI
  static Future<bool> executeAction(String action, String query) async {
    try {
      final res = await _launcherChannel.invokeMethod<bool>('openAction', {
        'action': action,
        'query': query,
      });
      return res ?? false;
    } catch (e) {
      print('Execute action error: $e');
      return false;
    }
  }

  /// Open any HTTPS URL in the device browser or native app (e.g. Internshala, Naukri, Unstop)
  static Future<bool> openUrl(String url) async {
    return executeAction('url', url);
  }

  /// Launch UPI payment intent (e.g., GPay, PhonePe, Paytm, BHIM) with pre-filled amount
  static Future<bool> openUpiPayment({
    double? amount,
    String? payeeName,
    String? upiId,
  }) async {
    try {
      final pn = Uri.encodeComponent(payeeName ?? 'Payment');
      String uri = 'upi://pay?pn=$pn&cu=INR';
      if (amount != null && amount > 0) {
        uri += '&am=${amount.toStringAsFixed(2)}';
      }
      if (upiId != null && upiId.isNotEmpty) {
        uri += '&pa=${Uri.encodeComponent(upiId)}';
      }

      final launched = await executeAction('upi', uri);
      if (!launched) {
        // Fallback to opening Google Pay or PhonePe app directly
        return await launchApp('gpay') || await launchApp('phonepe') || await launchApp('paytm');
      }
      return launched;
    } catch (e) {
      print('UPI Payment error: $e');
      return false;
    }
  }
}

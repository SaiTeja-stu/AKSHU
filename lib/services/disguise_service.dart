import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DisguiseService {
  static const MethodChannel _channel = MethodChannel('com.akshu.assistant/app_icon');
  static const String _prefKey = 'selected_app_disguise';

  static final List<Map<String, String>> availableDisguises = [
    {
      'id': 'default',
      'name': 'Akshu',
      'description': 'Original Futuristic AI Assistant Icon',
    },
    {
      'id': 'instagram',
      'name': 'Instagram',
      'description': 'Official vivid diagonal gradient mask with camera glyph',
    },
    {
      'id': 'facebook',
      'name': 'Facebook',
      'description': 'Core Platform Blue (#1877F2) with white official f',
    },
    {
      'id': 'whatsapp',
      'name': 'WhatsApp',
      'description': 'Signature Bright Green (#25D366) chat bubble',
    },
    {
      'id': 'youtube',
      'name': 'YouTube',
      'description': 'Solid vibrant red spectrum (#FF0000) play glyph',
    },
    {
      'id': 'snapchat',
      'name': 'Snapchat',
      'description': 'Signature yellow (#FFFC00) with black ghost glyph',
    },
    {
      'id': 'gmail',
      'name': 'Gmail',
      'description': 'Signature red M-envelope over flat white base',
    },
    {
      'id': 'google',
      'name': 'Google',
      'description': 'Multicolored iconic Google search logo over flat white',
    },
    {
      'id': 'linkedin',
      'name': 'LinkedIn',
      'description': 'Signature platform brand blue (#0077B5)',
    },
    {
      'id': 'calculator',
      'name': 'Calculator',
      'description': 'Everyday discrete utility calculator disguise',
    },
  ];

  static Future<String> getCurrentDisguise() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_prefKey) ?? 'default';
  }

  static Future<bool> setDisguise(String disguiseId) async {
    try {
      final success = await _channel.invokeMethod<bool>('changeIcon', {
        'iconName': disguiseId,
      });

      if (success == true) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_prefKey, disguiseId);
        return true;
      }
      return false;
    } on PlatformException catch (e) {
      print('Disguise change error: $e');
      return false;
    }
  }
}

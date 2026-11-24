
import 'package:flutter/foundation.dart';

class ApiConfig {
  static String? _customBaseUrl;

  /// Current Wi-Fi IPv4 address from Windows ipconfig
  static const String lanHostIp = '10.56.165.88';

  /// Set a custom API base URL if required
  static void setCustomBaseUrl(String? url) {
    _customBaseUrl = url;
  }

  /// Get API base URL according to the running platform
  static String get baseUrl {
    // Use custom URL if provided
    if (_customBaseUrl != null && _customBaseUrl!.trim().isNotEmpty) {
      return _customBaseUrl!.trim();
    }

    // Physical Android and iOS devices
    if (!kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS)) {
      return 'http://$lanHostIp:8000/api/v1';
    }

    // Web, Windows, Linux and macOS
    return 'http://127.0.0.1:8000/api/v1';
  }
}

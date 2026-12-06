// import 'dart:io' show Platform;
// import 'package:flutter/foundation.dart' show kIsWeb;

// class ApiConfig {
//   /// غيّر هذا العنوان إلى IP جهازك على الشبكة المحلية عند التشغيل على هاتف حقيقي
//   /// مثال: 'http://192.168.1.15:8000'
//   static String get serverOrigin {
//     if (kIsWeb) return 'http://127.0.0.1:8000';
//     if (Platform.isAndroid) return 'http://10.109.60.170:8000';
//     return 'http://127.0.0.1:8000';
//   }

//   static String get apiBaseUrl => '$serverOrigin/api/v1';

//   static String get broadcastingAuthUrl => '$serverOrigin/api/broadcasting/auth';

//   static String get reverbWsUrl {
//     final host = kIsWeb ? '127.0.0.1' : (Platform.isAndroid ? '10.109.60.170' : '127.0.0.1');
//     return 'ws://$host:8080/app/saree-reverb-key?protocol=7&client=flutter&version=1.0';
//   }

//   static String? resolveStorageUrl(String? rawUrl) {
//     if (rawUrl == null || rawUrl.isEmpty) return null;
//     return rawUrl
//         .replaceFirst('http://127.0.0.1:8000', serverOrigin)
//         .replaceFirst('http://localhost:8000', serverOrigin)
//         .replaceFirst('http://localhost', serverOrigin);
//   }
// }

import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;

class ApiConfig {
  static const String _envServerOrigin = String.fromEnvironment('SERVER_ORIGIN');
  static const String _envReverbWsUrl = String.fromEnvironment('REVERB_WS_URL');

  static String get serverOrigin {
    if (_envServerOrigin.isNotEmpty) return _envServerOrigin;
    if (kIsWeb) return 'http://127.0.0.1:8000';
    if (Platform.isAndroid) return 'http://192.168.98.10:8000';
    return 'http://127.0.0.1:8000';
  }

  static String get apiBaseUrl => '$serverOrigin/api/v1';

  static String get broadcastingAuthUrl => '$serverOrigin/api/broadcasting/auth';

  static String get reverbWsUrl {
    if (_envReverbWsUrl.isNotEmpty) return _envReverbWsUrl;
    final host = kIsWeb ? '127.0.0.1' : (Platform.isAndroid ? '192.168.98.10' : '127.0.0.1');
    return 'ws://$host:8080/app/saree-reverb-key?protocol=7&client=flutter&version=1.0';
  }

  static String? resolveStorageUrl(String? rawUrl) {
    if (rawUrl == null || rawUrl.isEmpty) return null;
    return rawUrl
        .replaceFirst('http://127.0.0.1:8000', serverOrigin)
        .replaceFirst('http://localhost:8000', serverOrigin)
        .replaceFirst('http://localhost', serverOrigin);
  }
}
import 'package:flutter/foundation.dart' show kIsWeb, defaultTargetPlatform, TargetPlatform;

String get baseUrl {
  if (kIsWeb) return 'http://localhost:8091';
  if (defaultTargetPlatform == TargetPlatform.android) {
    return 'http://10.0.2.2:8091'; // émulateur Android
  }
  return 'http://localhost:8091';
}
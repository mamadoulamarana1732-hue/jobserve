import 'package:flutter/foundation.dart';

String get baseUrl {
  if (kIsWeb) return 'http://localhost:8091';
  return 'http://localhost:8091'; // Android via adb reverse
}
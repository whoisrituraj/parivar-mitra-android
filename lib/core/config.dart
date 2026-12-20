import 'dart:io' show Platform;

class AppConfig {
  // Override only for staging, for example:
  // flutter run --dart-define=PARIVAR_API_URL=https://staging.example.com/api/v2
  static const String apiBaseUrl = String.fromEnvironment(
    'PARIVAR_API_URL',
    defaultValue: 'https://parivarmitra.com/api/v2',
  );
  static const String appVersion = '1.2.2';
  static String get platform => Platform.isIOS ? 'ios' : Platform.isAndroid ? 'android' : 'other';
}

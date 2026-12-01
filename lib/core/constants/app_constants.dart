class AppConstants {
  AppConstants._();

  static const String appName = 'Calley';
  static const String appTagline = 'AUTOMATIC CALL DIALER';
  static const String appVersion = '1.01.52';

  static const String webPanelUrl = 'https://app.getcalley.com';
  static const String tutorialVideoUrl = 'https://www.youtube.com/watch?v=bP4U-L4EHcg';
  static const String whatsappSupportUrl = 'https://wa.me/919999999999';
  static const String supportPhoneNumber = '+919999999999';

  // SharedPreferences Keys
  static const String prefLanguageCode = 'selected_language_code';
  static const String prefLanguageName = 'selected_language_name';
  static const String prefUserId = 'user_id';
  static const String prefUserName = 'user_name';
  static const String prefUserEmail = 'user_email';
  static const String prefUserPhone = 'user_phone';
  static const String prefAuthToken = 'auth_token';
}

class LanguageOption {
  final String code;
  final String name;
  final String nativeGreeting;

  const LanguageOption({
    required this.code,
    required this.name,
    required this.nativeGreeting,
  });

  static const List<LanguageOption> supportedLanguages = [
    LanguageOption(code: 'en', name: 'English', nativeGreeting: 'Hi'),
    LanguageOption(code: 'hi', name: 'Hindi', nativeGreeting: 'नमस्ते'),
    LanguageOption(code: 'bn', name: 'Bengali', nativeGreeting: 'বাংলা'),
    LanguageOption(code: 'kn', name: 'Kannada', nativeGreeting: 'ಕನ್ನಡ'),
    LanguageOption(code: 'pa', name: 'Punjabi', nativeGreeting: 'ਸਤ ਸ੍ਰੀ ਅਕਾਲ'),
    LanguageOption(code: 'ta', name: 'Tamil', nativeGreeting: 'வணக்கம்'),
    LanguageOption(code: 'te', name: 'Telugu', nativeGreeting: 'హలో'),
    LanguageOption(code: 'fr', name: 'French', nativeGreeting: 'Bonjour'),
    LanguageOption(code: 'es', name: 'Spanish', nativeGreeting: 'Hola'),
  ];
}

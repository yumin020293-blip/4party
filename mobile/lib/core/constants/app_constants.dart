class AppConstants {
  // API Configuration
  static const String baseUrl = 'http://localhost:3000/api';
  static const Duration apiTimeout = Duration(seconds: 30);
  
  // Firebase Configuration
  static const String firebaseProjectId = 'fourparty-app';
  
  // App Information
  static const String appName = '사파뤼';
  static const String appVersion = '1.0.0';
  
  // UI Constants
  static const double defaultPadding = 16.0;
  static const double defaultRadius = 12.0;
  static const double defaultElevation = 2.0;
  
  // Party Constants
  static const int minParticipants = 2;
  static const int maxParticipants = 4;
  static const Duration partyExpirationHours = Duration(hours: 24);
  
  // Course Options
  static const List<String> courseOptions = [
    '기흥역 → 명지대',
    '명지대 → 기흥역',
  ];
  
  // Meeting Locations
  static const List<String> meetingLocations = [
    '기흥역 1번 출구',
    '기흥역 2번 출구',
    '명지대 정문',
    '명지대 후문',
  ];
  
  // Party Status
  static const String statusRecruiting = 'recruiting';
  static const String statusConfirmed = 'confirmed';
  static const String statusDeparted = 'departed';
  static const String statusCancelled = 'cancelled';
  static const String statusExpired = 'expired';
  
  // SharedPreferences Keys
  static const String keyAuthToken = 'auth_token';
  static const String keyUserInfo = 'user_info';
  static const String keyOnboardingCompleted = 'onboarding_completed';
  static const String keyFcmToken = 'fcm_token';
}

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
  static const Duration departureBufferMinutes = Duration(minutes: 5);
  
  // App Guide Constants
  static const String appGuideTitle = '사파뤼 사용 가이드';
  static const List<String> appGuideRules = [
    '출발 5분 전까지 탑승 장소에 도착해주세요',
    '식별 정보(옷차림, 세부 장소)를 숙지해주세요',
    '카카오톡 오픈채팅방에 참가해주세요',
    '최소 탑승 인원이 채워지지 않으면 파티가 취소될 수 있습니다',
    '택시비 정산은 목적지 도착 후 오픈채팅방에서 진행해주세요',
    '파티원들과 예의를 지켜주세요',
  ];
  
  // Course Options
  static const List<String> courseOptions = [
    'A코스: 명진당 앞',
    'B코스: 학관 → 3공',
  ];
  
  // Meeting Locations
  static const List<String> meetingLocations = [
    '명진당 앞',
    '학관 앞',
    '3공 앞',
    '기흥역 1번 출구',
    '기흥역 2번 출구',
    '기흥역 3번 출구',
    '기흥역 4번 출구',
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

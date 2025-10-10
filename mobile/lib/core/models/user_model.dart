class User {
  final String id;
  final String phoneNumber;
  final String nickname;
  final String? profileImage;
  final bool isVerified;
  final bool isOnboardingCompleted;
  final String? fcmToken;
  final DateTime? createdAt;
  final DateTime? lastLoginAt;

  User({
    required this.id,
    required this.phoneNumber,
    required this.nickname,
    this.profileImage,
    required this.isVerified,
    required this.isOnboardingCompleted,
    this.fcmToken,
    this.createdAt,
    this.lastLoginAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? '',
      phoneNumber: json['phoneNumber'] ?? '',
      nickname: json['nickname'] ?? '',
      profileImage: json['profileImage'],
      isVerified: json['isVerified'] ?? false,
      isOnboardingCompleted: json['isOnboardingCompleted'] ?? false,
      fcmToken: json['fcmToken'],
      createdAt: json['createdAt'] != null 
          ? DateTime.parse(json['createdAt']) 
          : null,
      lastLoginAt: json['lastLoginAt'] != null 
          ? DateTime.parse(json['lastLoginAt']) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'phoneNumber': phoneNumber,
      'nickname': nickname,
      'profileImage': profileImage,
      'isVerified': isVerified,
      'isOnboardingCompleted': isOnboardingCompleted,
      'fcmToken': fcmToken,
      'createdAt': createdAt?.toIso8601String(),
      'lastLoginAt': lastLoginAt?.toIso8601String(),
    };
  }

  User copyWith({
    String? id,
    String? phoneNumber,
    String? nickname,
    String? profileImage,
    bool? isVerified,
    bool? isOnboardingCompleted,
    String? fcmToken,
    DateTime? createdAt,
    DateTime? lastLoginAt,
  }) {
    return User(
      id: id ?? this.id,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      nickname: nickname ?? this.nickname,
      profileImage: profileImage ?? this.profileImage,
      isVerified: isVerified ?? this.isVerified,
      isOnboardingCompleted: isOnboardingCompleted ?? this.isOnboardingCompleted,
      fcmToken: fcmToken ?? this.fcmToken,
      createdAt: createdAt ?? this.createdAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
    );
  }
}

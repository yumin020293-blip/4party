class Party {
  final String id;
  final String creatorId;
  final DateTime departureTime;
  final int minParticipants;
  final int maxParticipants;
  final List<String> currentParticipants;
  final String course;
  final String meetingLocation;
  final String identificationInfo;
  final String kakaoChatUrl;
  final String identificationCode;
  final String status;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Party({
    required this.id,
    required this.creatorId,
    required this.departureTime,
    required this.minParticipants,
    required this.maxParticipants,
    required this.currentParticipants,
    required this.course,
    required this.meetingLocation,
    required this.identificationInfo,
    required this.kakaoChatUrl,
    required this.identificationCode,
    required this.status,
    this.createdAt,
    this.updatedAt,
  });

  factory Party.fromJson(Map<String, dynamic> json) {
    return Party(
      id: json['id'] ?? '',
      creatorId: json['creatorId'] ?? '',
      departureTime: DateTime.parse(json['departureTime']),
      minParticipants: json['minParticipants'] ?? 0,
      maxParticipants: json['maxParticipants'] ?? 0,
      currentParticipants: List<String>.from(json['currentParticipants'] ?? []),
      course: json['course'] ?? '',
      meetingLocation: json['meetingLocation'] ?? '',
      identificationInfo: json['identificationInfo'] ?? '',
      kakaoChatUrl: json['kakaoChatUrl'] ?? '',
      identificationCode: json['identificationCode'] ?? '',
      status: json['status'] ?? '',
      createdAt: json['createdAt'] != null 
          ? DateTime.parse(json['createdAt']) 
          : null,
      updatedAt: json['updatedAt'] != null 
          ? DateTime.parse(json['updatedAt']) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'creatorId': creatorId,
      'departureTime': departureTime.toIso8601String(),
      'minParticipants': minParticipants,
      'maxParticipants': maxParticipants,
      'currentParticipants': currentParticipants,
      'course': course,
      'meetingLocation': meetingLocation,
      'identificationInfo': identificationInfo,
      'kakaoChatUrl': kakaoChatUrl,
      'identificationCode': identificationCode,
      'status': status,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  bool get isRecruiting => status == 'recruiting';
  bool get isConfirmed => status == 'confirmed';
  bool get isDeparted => status == 'departed';
  bool get isCancelled => status == 'cancelled';
  bool get isExpired => status == 'expired';

  int get currentParticipantCount => currentParticipants.length;
  bool get isFull => currentParticipantCount >= maxParticipants;
  bool get hasMinimumParticipants => currentParticipantCount >= minParticipants;

  String get statusDisplayName {
    switch (status) {
      case 'recruiting':
        return '모집 중';
      case 'confirmed':
        return '확정됨';
      case 'departed':
        return '출발함';
      case 'cancelled':
        return '취소됨';
      case 'expired':
        return '만료됨';
      default:
        return '알 수 없음';
    }
  }

  Party copyWith({
    String? id,
    String? creatorId,
    DateTime? departureTime,
    int? minParticipants,
    int? maxParticipants,
    List<String>? currentParticipants,
    String? course,
    String? meetingLocation,
    String? identificationInfo,
    String? kakaoChatUrl,
    String? identificationCode,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Party(
      id: id ?? this.id,
      creatorId: creatorId ?? this.creatorId,
      departureTime: departureTime ?? this.departureTime,
      minParticipants: minParticipants ?? this.minParticipants,
      maxParticipants: maxParticipants ?? this.maxParticipants,
      currentParticipants: currentParticipants ?? this.currentParticipants,
      course: course ?? this.course,
      meetingLocation: meetingLocation ?? this.meetingLocation,
      identificationInfo: identificationInfo ?? this.identificationInfo,
      kakaoChatUrl: kakaoChatUrl ?? this.kakaoChatUrl,
      identificationCode: identificationCode ?? this.identificationCode,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

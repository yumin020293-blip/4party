class Application {
  final String id;
  final String userId;
  final String partyId;
  final String status;
  final DateTime? appliedAt;

  Application({
    required this.id,
    required this.userId,
    required this.partyId,
    required this.status,
    this.appliedAt,
  });

  factory Application.fromJson(Map<String, dynamic> json) {
    return Application(
      id: json['id'] ?? '',
      userId: json['userId'] ?? '',
      partyId: json['partyId'] ?? '',
      status: json['status'] ?? '',
      appliedAt: json['appliedAt'] != null 
          ? DateTime.parse(json['appliedAt']) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'partyId': partyId,
      'status': status,
      'appliedAt': appliedAt?.toIso8601String(),
    };
  }

  bool get isPending => status == 'pending';
  bool get isConfirmed => status == 'confirmed';
  bool get isCancelled => status == 'cancelled';

  String get statusDisplayName {
    switch (status) {
      case 'pending':
        return '대기 중';
      case 'confirmed':
        return '확정됨';
      case 'cancelled':
        return '취소됨';
      default:
        return '알 수 없음';
    }
  }

  Application copyWith({
    String? id,
    String? userId,
    String? partyId,
    String? status,
    DateTime? appliedAt,
  }) {
    return Application(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      partyId: partyId ?? this.partyId,
      status: status ?? this.status,
      appliedAt: appliedAt ?? this.appliedAt,
    );
  }
}

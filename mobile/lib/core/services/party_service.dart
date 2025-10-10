import '../api/api_client.dart';
import '../models/party_model.dart';
import '../models/application_model.dart';
import '../utils/identification_code_generator.dart';

class PartyService {
  static final PartyService _instance = PartyService._internal();
  factory PartyService() => _instance;
  PartyService._internal();

  final ApiClient _apiClient = ApiClient();

  Future<List<Party>> getParties({
    String? departureTime,
    String? course,
    String? status,
    int? limit,
    int? offset,
  }) async {
    try {
      final response = await _apiClient.getParties(
        departureTime: departureTime,
        course: course,
        status: status,
        limit: limit,
        offset: offset,
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true) {
          final List<dynamic> partiesJson = data['data'];
          return partiesJson.map((json) => Party.fromJson(json)).toList();
        } else {
          throw Exception(data['error'] ?? '파티 목록 조회 실패');
        }
      } else {
        throw Exception('서버 오류가 발생했습니다');
      }
    } catch (e) {
      print('Get parties error: $e');
      throw Exception('네트워크 오류가 발생했습니다');
    }
  }

  Future<Party> getPartyById(String partyId) async {
    try {
      final response = await _apiClient.getPartyById(partyId);

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true) {
          return Party.fromJson(data['data']);
        } else {
          throw Exception(data['error'] ?? '파티 조회 실패');
        }
      } else {
        throw Exception('서버 오류가 발생했습니다');
      }
    } catch (e) {
      print('Get party error: $e');
      throw Exception('네트워크 오류가 발생했습니다');
    }
  }

  Future<Party> createParty({
    required DateTime departureTime,
    required int minParticipants,
    required int maxParticipants,
    required String course,
    required String meetingLocation,
    required String identificationInfo,
    required String kakaoChatUrl,
  }) async {
    try {
      // Generate unique identification code
      final identificationCode = IdentificationCodeGenerator.generateCode();
      
      final response = await _apiClient.createParty({
        'departureTime': departureTime.toIso8601String(),
        'minParticipants': minParticipants,
        'maxParticipants': maxParticipants,
        'course': course,
        'meetingLocation': meetingLocation,
        'identificationInfo': identificationInfo,
        'kakaoChatUrl': kakaoChatUrl,
        'identificationCode': identificationCode,
      });

      if (response.statusCode == 201) {
        final data = response.data;
        if (data['success'] == true) {
          return Party.fromJson(data['data']);
        } else {
          throw Exception(data['error'] ?? '파티 생성 실패');
        }
      } else {
        throw Exception('서버 오류가 발생했습니다');
      }
    } catch (e) {
      print('Create party error: $e');
      throw Exception('네트워크 오류가 발생했습니다');
    }
  }

  Future<bool> joinParty(String partyId) async {
    try {
      final response = await _apiClient.joinParty(partyId);

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true) {
          return true;
        } else {
          throw Exception(data['error'] ?? '파티 참여 실패');
        }
      } else {
        throw Exception('서버 오류가 발생했습니다');
      }
    } catch (e) {
      print('Join party error: $e');
      throw Exception('네트워크 오류가 발생했습니다');
    }
  }

  Future<bool> leaveParty(String partyId) async {
    try {
      final response = await _apiClient.leaveParty(partyId);

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true) {
          return true;
        } else {
          throw Exception(data['error'] ?? '파티 탈퇴 실패');
        }
      } else {
        throw Exception('서버 오류가 발생했습니다');
      }
    } catch (e) {
      print('Leave party error: $e');
      throw Exception('네트워크 오류가 발생했습니다');
    }
  }

  Future<bool> updatePartyStatus(String partyId, String status) async {
    try {
      final response = await _apiClient.updatePartyStatus(partyId, status);

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true) {
          return true;
        } else {
          throw Exception(data['error'] ?? '파티 상태 변경 실패');
        }
      } else {
        throw Exception('서버 오류가 발생했습니다');
      }
    } catch (e) {
      print('Update party status error: $e');
      throw Exception('네트워크 오류가 발생했습니다');
    }
  }

  Future<List<Application>> getUserApplications() async {
    try {
      final response = await _apiClient.getUserApplications();

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true) {
          final List<dynamic> applicationsJson = data['data'];
          return applicationsJson.map((json) => Application.fromJson(json)).toList();
        } else {
          throw Exception(data['error'] ?? '지원 현황 조회 실패');
        }
      } else {
        throw Exception('서버 오류가 발생했습니다');
      }
    } catch (e) {
      print('Get user applications error: $e');
      throw Exception('네트워크 오류가 발생했습니다');
    }
  }
}

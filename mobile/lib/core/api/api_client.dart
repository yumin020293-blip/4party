import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';

class ApiClient {
  static final ApiClient _instance = ApiClient._internal();
  factory ApiClient() => _instance;
  ApiClient._internal();

  late Dio _dio;
  String? _authToken;

  void initialize() {
    _dio = Dio(BaseOptions(
      baseUrl: AppConstants.baseUrl,
      connectTimeout: AppConstants.apiTimeout,
      receiveTimeout: AppConstants.apiTimeout,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ));

    _setupInterceptors();
    _loadAuthToken();
  }

  void _setupInterceptors() {
    // Request interceptor
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Add auth token to requests
          if (_authToken != null) {
            options.headers['Authorization'] = 'Bearer $_authToken';
          }
          
          print('🚀 API Request: ${options.method} ${options.uri}');
          if (options.data != null) {
            print('📤 Request Data: ${options.data}');
          }
          
          handler.next(options);
        },
        onResponse: (response, handler) {
          print('✅ API Response: ${response.statusCode} ${response.requestOptions.uri}');
          print('📥 Response Data: ${response.data}');
          handler.next(response);
        },
        onError: (error, handler) {
          print('❌ API Error: ${error.response?.statusCode} ${error.requestOptions.uri}');
          print('📥 Error Data: ${error.response?.data}');
          
          // Handle token expiration
          if (error.response?.statusCode == 401) {
            _clearAuthToken();
          }
          
          handler.next(error);
        },
      ),
    );
  }

  Future<void> _loadAuthToken() async {
    final prefs = await SharedPreferences.getInstance();
    _authToken = prefs.getString(AppConstants.keyAuthToken);
  }

  Future<void> setAuthToken(String token) async {
    _authToken = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.keyAuthToken, token);
  }

  Future<void> _clearAuthToken() async {
    _authToken = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.keyAuthToken);
  }

  // Auth endpoints
  Future<Response> verifyPhone(String phoneNumber) async {
    return await _dio.post('/auth/verify-phone', data: {
      'phoneNumber': phoneNumber,
    });
  }

  Future<Response> verifyCode(String phoneNumber, String verificationCode) async {
    return await _dio.post('/auth/verify-code', data: {
      'phoneNumber': phoneNumber,
      'verificationCode': verificationCode,
    });
  }

  Future<Response> refreshToken() async {
    return await _dio.post('/auth/refresh');
  }

  Future<Response> getProfile() async {
    return await _dio.get('/auth/profile');
  }

  Future<Response> updateProfile(Map<String, dynamic> data) async {
    return await _dio.put('/auth/profile', data: data);
  }

  // Party endpoints
  Future<Response> getParties({
    String? departureTime,
    String? course,
    String? status,
    int? limit,
    int? offset,
  }) async {
    final queryParams = <String, dynamic>{};
    if (departureTime != null) queryParams['departureTime'] = departureTime;
    if (course != null) queryParams['course'] = course;
    if (status != null) queryParams['status'] = status;
    if (limit != null) queryParams['limit'] = limit;
    if (offset != null) queryParams['offset'] = offset;

    return await _dio.get('/parties', queryParameters: queryParams);
  }

  Future<Response> getPartyById(String partyId) async {
    return await _dio.get('/parties/$partyId');
  }

  Future<Response> createParty(Map<String, dynamic> partyData) async {
    return await _dio.post('/parties', data: partyData);
  }

  Future<Response> joinParty(String partyId) async {
    return await _dio.post('/parties/join', data: {
      'partyId': partyId,
    });
  }

  Future<Response> leaveParty(String partyId) async {
    return await _dio.post('/parties/leave', data: {
      'partyId': partyId,
    });
  }

  Future<Response> updatePartyStatus(String partyId, String status) async {
    return await _dio.put('/parties/$partyId/status', data: {
      'status': status,
    });
  }

  Future<Response> getUserApplications() async {
    return await _dio.get('/parties/my/applications');
  }

  // Health check
  Future<Response> healthCheck() async {
    return await _dio.get('/health');
  }
}

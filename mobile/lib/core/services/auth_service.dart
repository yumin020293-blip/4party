import 'package:shared_preferences/shared_preferences.dart';
import '../api/api_client.dart';
import '../constants/app_constants.dart';
import '../models/user_model.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  final ApiClient _apiClient = ApiClient();
  User? _currentUser;

  User? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;

  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString(AppConstants.keyUserInfo);
    
    if (userJson != null) {
      // Load user from stored data
      // In a real app, you might want to refresh user data from server
    }
  }

  Future<AuthResult> verifyPhone(String phoneNumber) async {
    try {
      final response = await _apiClient.verifyPhone(phoneNumber);
      
      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true) {
          return AuthResult.success(message: data['message']);
        } else {
          return AuthResult.error(data['error'] ?? '인증 요청 실패');
        }
      } else {
        return AuthResult.error('서버 오류가 발생했습니다');
      }
    } catch (e) {
      print('Phone verification error: $e');
      return AuthResult.error('네트워크 오류가 발생했습니다');
    }
  }

  Future<AuthResult> verifyCode(String phoneNumber, String verificationCode) async {
    try {
      final response = await _apiClient.verifyCode(phoneNumber, verificationCode);
      
      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true) {
          final token = data['token'];
          
          // Save auth token
          await _apiClient.setAuthToken(token);
          
          // Load user profile
          final profileResult = await getProfile();
          if (profileResult.isSuccess) {
            return AuthResult.success(
              message: data['message'],
              user: _currentUser,
            );
          } else {
            return AuthResult.error('프로필 로드 실패');
          }
        } else {
          return AuthResult.error(data['error'] ?? '인증 실패');
        }
      } else {
        return AuthResult.error('서버 오류가 발생했습니다');
      }
    } catch (e) {
      print('Code verification error: $e');
      return AuthResult.error('네트워크 오류가 발생했습니다');
    }
  }

  Future<AuthResult> getProfile() async {
    try {
      final response = await _apiClient.getProfile();
      
      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true) {
          _currentUser = User.fromJson(data['data']);
          
          // Save user info
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString(AppConstants.keyUserInfo, _currentUser!.toJson().toString());
          
          return AuthResult.success(user: _currentUser);
        } else {
          return AuthResult.error(data['error'] ?? '프로필 로드 실패');
        }
      } else {
        return AuthResult.error('서버 오류가 발생했습니다');
      }
    } catch (e) {
      print('Get profile error: $e');
      return AuthResult.error('네트워크 오류가 발생했습니다');
    }
  }

  Future<AuthResult> updateProfile(Map<String, dynamic> updateData) async {
    try {
      final response = await _apiClient.updateProfile(updateData);
      
      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true) {
          _currentUser = User.fromJson(data['data']);
          
          // Update stored user info
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString(AppConstants.keyUserInfo, _currentUser!.toJson().toString());
          
          return AuthResult.success(user: _currentUser);
        } else {
          return AuthResult.error(data['error'] ?? '프로필 업데이트 실패');
        }
      } else {
        return AuthResult.error('서버 오류가 발생했습니다');
      }
    } catch (e) {
      print('Update profile error: $e');
      return AuthResult.error('네트워크 오류가 발생했습니다');
    }
  }

  Future<void> logout() async {
    _currentUser = null;
    
    // Clear stored data
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.keyAuthToken);
    await prefs.remove(AppConstants.keyUserInfo);
  }

  Future<bool> isOnboardingCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(AppConstants.keyOnboardingCompleted) ?? false;
  }

  Future<void> setOnboardingCompleted(bool completed) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.keyOnboardingCompleted, completed);
  }
}

class AuthResult {
  final bool isSuccess;
  final String? message;
  final String? error;
  final User? user;

  AuthResult._({
    required this.isSuccess,
    this.message,
    this.error,
    this.user,
  });

  factory AuthResult.success({String? message, User? user}) {
    return AuthResult._(
      isSuccess: true,
      message: message,
      user: user,
    );
  }

  factory AuthResult.error(String error) {
    return AuthResult._(
      isSuccess: false,
      error: error,
    );
  }
}

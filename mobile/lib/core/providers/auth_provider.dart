import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  
  User? _user;
  bool _isLoading = false;
  String? _error;

  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _user != null;

  Future<void> initialize() async {
    try {
      await _authService.initialize();
      
      // Check if user is already logged in
      if (_authService.isAuthenticated) {
        _user = _authService.currentUser;
        notifyListeners();
      }
    } catch (e) {
      _setError('초기화 중 오류가 발생했습니다: $e');
    }
  }

  Future<bool> verifyPhone(String phoneNumber) async {
    _setLoading(true);
    _clearError();
    
    try {
      final result = await _authService.verifyPhone(phoneNumber);
      
      if (result.isSuccess) {
        _setLoading(false);
        return true;
      } else {
        _setError(result.error ?? '인증 요청 실패');
        return false;
      }
    } catch (e) {
      _setError('네트워크 오류가 발생했습니다: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> verifyCode(String phoneNumber, String verificationCode) async {
    _setLoading(true);
    _clearError();
    
    try {
      final result = await _authService.verifyCode(phoneNumber, verificationCode);
      
      if (result.isSuccess) {
        _user = result.user;
        notifyListeners();
        _setLoading(false);
        return true;
      } else {
        _setError(result.error ?? '인증 실패');
        return false;
      }
    } catch (e) {
      _setError('네트워크 오류가 발생했습니다: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // 프로젝트 초기 단계용 임시 로그인 메서드
  Future<bool> simpleLogin(String phoneNumber, String password) async {
    _setLoading(true);
    _clearError();
    
    // 임시 로직: 어떤 입력이든 허용
    await Future.delayed(const Duration(seconds: 1)); // 로딩 시뮬레이션
    
    // 임시 사용자 객체 생성
    _user = User(
      id: 'temp_user_${DateTime.now().millisecondsSinceEpoch}',
      phoneNumber: phoneNumber,
      nickname: '사용자',
      isVerified: true,
      isOnboardingCompleted: false,
      createdAt: DateTime.now(),
      lastLoginAt: DateTime.now(),
    );
    
    notifyListeners();
    _setLoading(false);
    return true;
  }

  Future<void> loadProfile() async {
    _setLoading(true);
    _clearError();
    
    try {
      final result = await _authService.getProfile();
      
      if (result.isSuccess) {
        _user = result.user;
        notifyListeners();
      } else {
        _setError(result.error ?? '프로필 로드 실패');
      }
    } catch (e) {
      _setError('네트워크 오류가 발생했습니다: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> updateProfile(Map<String, dynamic> updateData) async {
    _setLoading(true);
    _clearError();
    
    try {
      final result = await _authService.updateProfile(updateData);
      
      if (result.isSuccess) {
        _user = result.user;
        notifyListeners();
        _setLoading(false);
        return true;
      } else {
        _setError(result.error ?? '프로필 업데이트 실패');
        return false;
      }
    } catch (e) {
      _setError('네트워크 오류가 발생했습니다: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> logout() async {
    _setLoading(true);
    
    try {
      await _authService.logout();
      _user = null;
      _clearError();
      notifyListeners();
    } catch (e) {
      _setError('로그아웃 중 오류가 발생했습니다: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> isOnboardingCompleted() async {
    return await _authService.isOnboardingCompleted();
  }

  Future<void> setOnboardingCompleted(bool completed) async {
    await _authService.setOnboardingCompleted(completed);
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _error = error;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
    notifyListeners();
  }

  void clearError() {
    _clearError();
  }
}

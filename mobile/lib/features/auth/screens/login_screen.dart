import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/colors.dart';
import '../widgets/phone_input_field.dart';
import '../widgets/verification_code_field.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneController = TextEditingController();
  final _codeController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  
  bool _isCodeSent = false;
  bool _isResendCooldown = false;
  int _resendCountdown = 0;

  @override
  void dispose() {
    _phoneController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  void _startResendCountdown() {
    setState(() {
      _isResendCooldown = true;
      _resendCountdown = 60;
    });

    Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendCountdown > 0) {
        setState(() {
          _resendCountdown--;
        });
      } else {
        setState(() {
          _isResendCooldown = false;
        });
        timer.cancel();
      }
    });
  }

  Future<void> _sendVerificationCode() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final success = await authProvider.verifyPhone(_phoneController.text);

    if (success) {
      setState(() {
        _isCodeSent = true;
      });
      _startResendCountdown();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('인증 코드가 전송되었습니다'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    }
  }

  Future<void> _verifyCode() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final success = await authProvider.verifyCode(
      _phoneController.text,
      _codeController.text,
    );

    if (success && mounted) {
      // Navigate to main screen or onboarding
      final isOnboardingCompleted = await authProvider.isOnboardingCompleted();
      
      if (isOnboardingCompleted) {
        // Navigate to main screen
        Navigator.of(context).pushReplacementNamed('/main');
      } else {
        // Navigate to onboarding
        Navigator.of(context).pushReplacementNamed('/onboarding');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: _isCodeSent
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () {
                  setState(() {
                    _isCodeSent = false;
                    _codeController.clear();
                  });
                },
              )
            : null,
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(24.w),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 40.h),
                
                // Title
                Text(
                  _isCodeSent ? '인증 코드 입력' : '휴대폰 번호 인증',
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8.h),
                
                Text(
                  _isCodeSent 
                      ? '휴대폰으로 전송된 6자리 코드를 입력해주세요'
                      : '휴대폰 번호를 입력하면 인증 코드를 전송합니다',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                SizedBox(height: 48.h),
                
                // Input fields
                if (!_isCodeSent) ...[
                  PhoneInputField(controller: _phoneController),
                  SizedBox(height: 32.h),
                ] else ...[
                  VerificationCodeField(controller: _codeController),
                  SizedBox(height: 16.h),
                  
                  // Resend code button
                  Center(
                    child: TextButton(
                      onPressed: _isResendCooldown ? null : _sendVerificationCode,
                      child: Text(
                        _isResendCooldown 
                            ? '재전송 가능 ($_resendCountdown초)'
                            : '인증 코드 재전송',
                        style: TextStyle(
                          color: _isResendCooldown 
                              ? AppColors.textDisabled 
                              : AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 32.h),
                ],
                
                // Submit button
                SizedBox(
                  width: double.infinity,
                  height: 56.h,
                  child: Consumer<AuthProvider>(
                    builder: (context, authProvider, child) {
                      return ElevatedButton(
                        onPressed: authProvider.isLoading
                            ? null
                            : (_isCodeSent ? _verifyCode : _sendVerificationCode),
                        child: authProvider.isLoading
                            ? SizedBox(
                                width: 20.w,
                                height: 20.w,
                                child: const CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                ),
                              )
                            : Text(
                                _isCodeSent ? '인증 완료' : '인증 코드 전송',
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      );
                    },
                  ),
                ),
                
                SizedBox(height: 24.h),
                
                // Error message
                Consumer<AuthProvider>(
                  builder: (context, authProvider, child) {
                    if (authProvider.error != null) {
                      return Container(
                        padding: EdgeInsets.all(12.w),
                        decoration: BoxDecoration(
                          color: AppColors.error.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.error_outline,
                              color: AppColors.error,
                              size: 20.sp,
                            ),
                            SizedBox(width: 8.w),
                            Expanded(
                              child: Text(
                                authProvider.error!,
                                style: TextStyle(
                                  color: AppColors.error,
                                  fontSize: 14.sp,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
                
                const Spacer(),
                
                // Terms and privacy
                Center(
                  child: RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: AppColors.textSecondary,
                      ),
                      children: [
                        const TextSpan(text: '계속 진행하면 '),
                        TextSpan(
                          text: '이용약관',
                          style: TextStyle(
                            color: AppColors.primary,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                        const TextSpan(text: ' 및 '),
                        TextSpan(
                          text: '개인정보처리방침',
                          style: TextStyle(
                            color: AppColors.primary,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                        const TextSpan(text: '에 동의하게 됩니다'),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/constants/colors.dart';

class VerificationCodeField extends StatefulWidget {
  final TextEditingController controller;

  const VerificationCodeField({
    super.key,
    required this.controller,
  });

  @override
  State<VerificationCodeField> createState() => _VerificationCodeFieldState();
}

class _VerificationCodeFieldState extends State<VerificationCodeField> {
  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(6),
      ],
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: 24.sp,
        fontWeight: FontWeight.bold,
        letterSpacing: 8.w,
      ),
      decoration: InputDecoration(
        labelText: '인증 코드',
        hintText: '123456',
        prefixIcon: const Icon(Icons.security),
        suffixIcon: widget.controller.text.isNotEmpty
            ? IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () {
                  widget.controller.clear();
                  setState(() {});
                },
              )
            : null,
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return '인증 코드를 입력해주세요';
        }
        
        if (value.length != 6) {
          return '6자리 인증 코드를 입력해주세요';
        }
        
        if (!RegExp(r'^\d{6}$').hasMatch(value)) {
          return '숫자만 입력 가능합니다';
        }
        
        return null;
      },
      onChanged: (value) {
        setState(() {});
      },
    );
  }
}

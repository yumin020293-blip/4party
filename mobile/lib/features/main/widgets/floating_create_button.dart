import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/constants/colors.dart';
import '../../party/screens/create_party_screen.dart';

class FloatingCreateButton extends StatelessWidget {
  const FloatingCreateButton({super.key});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.extended(
      onPressed: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => const CreatePartyScreen(),
          ),
        );
      },
      backgroundColor: AppColors.primary,
      foregroundColor: AppColors.white,
      icon: Icon(
        Icons.add,
        size: 20.sp,
      ),
      label: Text(
        '파티 만들기',
        style: TextStyle(
          fontSize: 14.sp,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

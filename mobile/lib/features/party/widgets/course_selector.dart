import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/constants/colors.dart';
import '../../../core/constants/app_constants.dart';

class CourseSelector extends StatelessWidget {
  final String? selectedCourse;
  final Function(String) onCourseChanged;

  const CourseSelector({
    super.key,
    required this.selectedCourse,
    required this.onCourseChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.grey300),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Column(
        children: AppConstants.courseOptions.map((course) {
          final isSelected = selectedCourse == course;
          return InkWell(
            onTap: () => onCourseChanged(course),
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary.withOpacity(0.1) : null,
                border: Border(
                  bottom: course != AppConstants.courseOptions.last
                      ? BorderSide(color: AppColors.grey300)
                      : BorderSide.none,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.directions,
                    color: isSelected ? AppColors.primary : AppColors.textSecondary,
                    size: 20.sp,
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Text(
                      course,
                      style: TextStyle(
                        fontSize: 16.sp,
                        color: isSelected ? AppColors.primary : AppColors.textPrimary,
                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                      ),
                    ),
                  ),
                  if (isSelected)
                    Icon(
                      Icons.check,
                      color: AppColors.primary,
                      size: 20.sp,
                    ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/constants/colors.dart';
import '../../../core/constants/app_constants.dart';

class MeetingLocationSelector extends StatelessWidget {
  final String? selectedLocation;
  final Function(String) onLocationChanged;

  const MeetingLocationSelector({
    super.key,
    required this.selectedLocation,
    required this.onLocationChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.grey300),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Column(
        children: AppConstants.meetingLocations.map((location) {
          final isSelected = selectedLocation == location;
          return InkWell(
            onTap: () => onLocationChanged(location),
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary.withOpacity(0.1) : null,
                border: Border(
                  bottom: location != AppConstants.meetingLocations.last
                      ? BorderSide(color: AppColors.grey300)
                      : BorderSide.none,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.location_on,
                    color: isSelected ? AppColors.primary : AppColors.textSecondary,
                    size: 20.sp,
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Text(
                      location,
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

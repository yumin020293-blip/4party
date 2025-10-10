import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/colors.dart';
import '../../../core/models/party_model.dart';
import '../../../core/constants/app_constants.dart';

class PartySearchCard extends StatelessWidget {
  final Party party;
  final VoidCallback onTap;

  const PartySearchCard({
    super.key,
    required this.party,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.r),
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with status and time
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                    decoration: BoxDecoration(
                      color: _getStatusColor(party.status).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Text(
                      party.statusDisplayName,
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        color: _getStatusColor(party.status),
                      ),
                    ),
                  ),
                  Text(
                    _formatTime(party.departureTime),
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
              
              SizedBox(height: 12.h),
              
              // Course and identification code
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.directions,
                              size: 16.sp,
                              color: AppColors.primary,
                            ),
                            SizedBox(width: 4.w),
                            Expanded(
                              child: Text(
                                party.course,
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 4.h),
                        Row(
                          children: [
                            Icon(
                              Icons.qr_code,
                              size: 16.sp,
                              color: AppColors.textSecondary,
                            ),
                            SizedBox(width: 4.w),
                            Text(
                              '식별코드: ${party.identificationCode}',
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: AppColors.textSecondary,
                                fontFamily: 'monospace',
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              
              SizedBox(height: 12.h),
              
              // Meeting location
              Row(
                children: [
                  Icon(
                    Icons.location_on,
                    size: 16.sp,
                    color: AppColors.textSecondary,
                  ),
                  SizedBox(width: 4.w),
                  Expanded(
                    child: Text(
                      party.meetingLocation,
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
              
              SizedBox(height: 8.h),
              
              // Identification info
              Row(
                children: [
                  Icon(
                    Icons.person,
                    size: 16.sp,
                    color: AppColors.textSecondary,
                  ),
                  SizedBox(width: 4.w),
                  Expanded(
                    child: Text(
                      party.identificationInfo,
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
              
              SizedBox(height: 12.h),
              
              // Footer with participants and time remaining
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.group,
                        size: 16.sp,
                        color: AppColors.textSecondary,
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        '${party.currentParticipantCount}/${party.maxParticipants}명',
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    _getTimeRemaining(party.departureTime),
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: _getTimeRemainingColor(party.departureTime),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case AppConstants.statusRecruiting:
        return AppColors.statusRecruiting;
      case AppConstants.statusConfirmed:
        return AppColors.statusConfirmed;
      case AppConstants.statusDeparted:
        return AppColors.statusDeparted;
      case AppConstants.statusCancelled:
        return AppColors.statusCancelled;
      case AppConstants.statusExpired:
        return AppColors.statusExpired;
      default:
        return AppColors.textSecondary;
    }
  }

  String _formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final targetDate = DateTime(dateTime.year, dateTime.month, dateTime.day);
    
    if (targetDate == today) {
      return '오늘 ${DateFormat('HH:mm').format(dateTime)}';
    } else if (targetDate == today.add(const Duration(days: 1))) {
      return '내일 ${DateFormat('HH:mm').format(dateTime)}';
    } else {
      return DateFormat('MM/dd HH:mm').format(dateTime);
    }
  }

  String _getTimeRemaining(DateTime departureTime) {
    final now = DateTime.now();
    final difference = departureTime.difference(now);
    
    if (difference.isNegative) {
      return '출발 완료';
    }
    
    final hours = difference.inHours;
    final minutes = difference.inMinutes % 60;
    
    if (hours > 0) {
      return '${hours}시간 ${minutes}분 후';
    } else {
      return '${minutes}분 후';
    }
  }

  Color _getTimeRemainingColor(DateTime departureTime) {
    final now = DateTime.now();
    final difference = departureTime.difference(now);
    
    if (difference.isNegative) {
      return AppColors.textDisabled;
    }
    
    final minutes = difference.inMinutes;
    
    if (minutes <= 5) {
      return AppColors.error;
    } else if (minutes <= 30) {
      return AppColors.warning;
    } else {
      return AppColors.textSecondary;
    }
  }
}

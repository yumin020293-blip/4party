import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/providers/party_provider.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/constants/colors.dart';
import '../../../core/models/party_model.dart';
import '../../../core/constants/app_constants.dart';

class PartyDetailScreen extends StatefulWidget {
  final Party party;

  const PartyDetailScreen({
    super.key,
    required this.party,
  });

  @override
  State<PartyDetailScreen> createState() => _PartyDetailScreenState();
}

class _PartyDetailScreenState extends State<PartyDetailScreen> {
  bool _isJoined = false;

  @override
  void initState() {
    super.initState();
    _checkJoinStatus();
  }

  void _checkJoinStatus() {
    // Check if current user is in the party
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final currentUserId = authProvider.user?.id;
    
    if (currentUserId != null) {
      setState(() {
        _isJoined = widget.party.currentParticipants.contains(currentUserId);
      });
    }
  }

  Future<void> _joinParty() async {
    final partyProvider = Provider.of<PartyProvider>(context, listen: false);
    final success = await partyProvider.joinParty(widget.party.id);

    if (success && mounted) {
      setState(() {
        _isJoined = true;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('파티에 참여했습니다'),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }

  Future<void> _leaveParty() async {
    final partyProvider = Provider.of<PartyProvider>(context, listen: false);
    final success = await partyProvider.leaveParty(widget.party.id);

    if (success && mounted) {
      setState(() {
        _isJoined = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('파티에서 탈퇴했습니다'),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }

  Future<void> _openKakaoChat() async {
    try {
      final uri = Uri.parse(widget.party.kakaoChatUrl);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('카카오톡을 열 수 없습니다'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final isCreator = authProvider.user?.id == widget.party.creatorId;

    return Scaffold(
      appBar: AppBar(
        title: const Text('파티 상세'),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status and time card
            Card(
              child: Padding(
                padding: EdgeInsets.all(16.w),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                          decoration: BoxDecoration(
                            color: _getStatusColor(widget.party.status).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                          child: Text(
                            widget.party.statusDisplayName,
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600,
                              color: _getStatusColor(widget.party.status),
                            ),
                          ),
                        ),
                        Text(
                          _formatDateTime(widget.party.departureTime),
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16.h),
                    Row(
                      children: [
                        Icon(
                          Icons.directions,
                          color: AppColors.primary,
                          size: 20.sp,
                        ),
                        SizedBox(width: 8.w),
                        Text(
                          widget.party.course,
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            
            SizedBox(height: 16.h),
            
            // Meeting location card
            Card(
              child: Padding(
                padding: EdgeInsets.all(16.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '미팅 장소',
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Row(
                      children: [
                        Icon(
                          Icons.location_on,
                          color: AppColors.textSecondary,
                          size: 20.sp,
                        ),
                        SizedBox(width: 8.w),
                        Expanded(
                          child: Text(
                            widget.party.meetingLocation,
                            style: TextStyle(
                              fontSize: 16.sp,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            
            SizedBox(height: 16.h),
            
              // Identification info card
              Card(
                child: Padding(
                  padding: EdgeInsets.all(16.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '식별 정보',
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      SizedBox(height: 8.h),
                      Row(
                        children: [
                          Icon(
                            Icons.qr_code,
                            color: AppColors.primary,
                            size: 20.sp,
                          ),
                          SizedBox(width: 8.w),
                          Text(
                            '식별코드: ${widget.party.identificationCode}',
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
                              fontFamily: 'monospace',
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 8.h),
                      Row(
                        children: [
                          Icon(
                            Icons.person,
                            color: AppColors.textSecondary,
                            size: 20.sp,
                          ),
                          SizedBox(width: 8.w),
                          Expanded(
                            child: Text(
                              widget.party.identificationInfo,
                              style: TextStyle(
                                fontSize: 16.sp,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            
            SizedBox(height: 16.h),
            
            // Participants card
            Card(
              child: Padding(
                padding: EdgeInsets.all(16.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '참가자',
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          '${widget.party.currentParticipantCount}/${widget.party.maxParticipants}명',
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8.h),
                    LinearProgressIndicator(
                      value: widget.party.currentParticipantCount / widget.party.maxParticipants,
                      backgroundColor: AppColors.grey300,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        widget.party.hasMinimumParticipants 
                            ? AppColors.success 
                            : AppColors.primary,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      widget.party.hasMinimumParticipants 
                          ? '최소 인원 충족됨'
                          : '최소 ${widget.party.minParticipants}명 필요',
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: widget.party.hasMinimumParticipants 
                            ? AppColors.success 
                            : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            SizedBox(height: 32.h),
            
            // Action buttons
            if (!isCreator) ...[
              SizedBox(
                width: double.infinity,
                height: 56.h,
                child: ElevatedButton.icon(
                  onPressed: _isJoined ? _leaveParty : _joinParty,
                  icon: Icon(
                    _isJoined ? Icons.exit_to_app : Icons.group_add,
                    size: 20.sp,
                  ),
                  label: Text(
                    _isJoined ? '파티 탈퇴' : '파티 참여',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _isJoined ? AppColors.error : AppColors.primary,
                    foregroundColor: AppColors.white,
                  ),
                ),
              ),
              SizedBox(height: 12.h),
            ],
            
            SizedBox(
              width: double.infinity,
              height: 56.h,
              child: OutlinedButton.icon(
                onPressed: _openKakaoChat,
                icon: Icon(
                  Icons.chat,
                  size: 20.sp,
                ),
                label: Text(
                  '카카오톡 채팅방 참여',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: BorderSide(color: AppColors.primary),
                ),
              ),
            ),
          ],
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

  String _formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final targetDate = DateTime(dateTime.year, dateTime.month, dateTime.day);
    
    if (targetDate == today) {
      return '오늘 ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
    } else if (targetDate == today.add(const Duration(days: 1))) {
      return '내일 ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
    } else {
      return '${dateTime.month}/${dateTime.day} ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
    }
  }
}

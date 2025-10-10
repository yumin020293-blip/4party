import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/party_provider.dart';
import '../../../core/constants/colors.dart';
import '../../../core/constants/app_constants.dart';
import '../widgets/date_time_picker.dart';
import '../widgets/course_selector.dart';
import '../widgets/meeting_location_selector.dart';

class CreatePartyScreen extends StatefulWidget {
  const CreatePartyScreen({super.key});

  @override
  State<CreatePartyScreen> createState() => _CreatePartyScreenState();
}

class _CreatePartyScreenState extends State<CreatePartyScreen> {
  final _formKey = GlobalKey<FormState>();
  final _identificationController = TextEditingController();
  final _kakaoChatController = TextEditingController();

  DateTime? _selectedDateTime;
  String? _selectedCourse;
  String? _selectedMeetingLocation;
  int _minParticipants = 2;
  int _maxParticipants = 4;

  @override
  void dispose() {
    _identificationController.dispose();
    _kakaoChatController.dispose();
    super.dispose();
  }

  Future<void> _createParty() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedDateTime == null || _selectedCourse == null || _selectedMeetingLocation == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('모든 필드를 입력해주세요'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final partyProvider = Provider.of<PartyProvider>(context, listen: false);
    final success = await partyProvider.createParty(
      departureTime: _selectedDateTime!,
      minParticipants: _minParticipants,
      maxParticipants: _maxParticipants,
      course: _selectedCourse!,
      meetingLocation: _selectedMeetingLocation!,
      identificationInfo: _identificationController.text,
      kakaoChatUrl: _kakaoChatController.text,
    );

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('파티가 성공적으로 생성되었습니다'),
          backgroundColor: AppColors.success,
        ),
      );
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('새 파티 만들기'),
        actions: [
          Consumer<PartyProvider>(
            builder: (context, partyProvider, child) {
              return TextButton(
                onPressed: partyProvider.isLoading ? null : _createParty,
                child: partyProvider.isLoading
                    ? SizedBox(
                        width: 16.w,
                        height: 16.w,
                        child: const CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Text(
                        '생성',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              );
            },
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Departure time
              Text(
                '출발 시간',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              SizedBox(height: 8.h),
              DateTimePicker(
                selectedDateTime: _selectedDateTime,
                onDateTimeChanged: (dateTime) {
                  setState(() {
                    _selectedDateTime = dateTime;
                  });
                },
              ),
              SizedBox(height: 24.h),

              // Course
              Text(
                '코스',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              SizedBox(height: 8.h),
              CourseSelector(
                selectedCourse: _selectedCourse,
                onCourseChanged: (course) {
                  setState(() {
                    _selectedCourse = course;
                  });
                },
              ),
              SizedBox(height: 24.h),

              // Meeting location
              Text(
                '미팅 장소',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              SizedBox(height: 8.h),
              MeetingLocationSelector(
                selectedLocation: _selectedMeetingLocation,
                onLocationChanged: (location) {
                  setState(() {
                    _selectedMeetingLocation = location;
                  });
                },
              ),
              SizedBox(height: 24.h),

              // Participants
              Text(
                '참가 인원',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              SizedBox(height: 8.h),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '최소 인원',
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        DropdownButtonFormField<int>(
                          initialValue: _minParticipants,
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          ),
                          items: List.generate(3, (index) => index + 2)
                              .map((value) => DropdownMenuItem(
                                    value: value,
                                    child: Text('$value명'),
                                  ))
                              .toList(),
                          onChanged: (value) {
                            setState(() {
                              _minParticipants = value!;
                              if (_maxParticipants < _minParticipants) {
                                _maxParticipants = _minParticipants;
                              }
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 16.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '최대 인원',
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        DropdownButtonFormField<int>(
                          initialValue: _maxParticipants,
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          ),
                          items: List.generate(3, (index) => index + 2)
                              .where((value) => value >= _minParticipants)
                              .map((value) => DropdownMenuItem(
                                    value: value,
                                    child: Text('$value명'),
                                  ))
                              .toList(),
                          onChanged: (value) {
                            setState(() {
                              _maxParticipants = value!;
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 24.h),

              // Identification info
              Text(
                '식별 정보',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              SizedBox(height: 8.h),
              TextFormField(
                controller: _identificationController,
                decoration: const InputDecoration(
                  hintText: '예: 빨간색 후드티, 검은색 가방 등',
                  prefixIcon: Icon(Icons.person),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return '식별 정보를 입력해주세요';
                  }
                  return null;
                },
              ),
              SizedBox(height: 24.h),

              // Kakao chat URL
              Text(
                '카카오톡 오픈채팅방 링크',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              SizedBox(height: 8.h),
              TextFormField(
                controller: _kakaoChatController,
                decoration: const InputDecoration(
                  hintText: 'https://open.kakao.com/o/...',
                  prefixIcon: Icon(Icons.chat),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return '카카오톡 오픈채팅방 링크를 입력해주세요';
                  }
                  final uri = Uri.tryParse(value);
                  if (uri == null || !uri.isAbsolute) {
                    return '올바른 URL을 입력해주세요';
                  }
                  return null;
                },
              ),
              SizedBox(height: 32.h),

              // Error message
              Consumer<PartyProvider>(
                builder: (context, partyProvider, child) {
                  if (partyProvider.error != null && partyProvider.error!.isNotEmpty) {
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
                              partyProvider.error!,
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
            ],
          ),
        ),
      ),
    );
  }
}

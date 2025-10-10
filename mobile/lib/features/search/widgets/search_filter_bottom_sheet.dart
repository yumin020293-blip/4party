import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/constants/colors.dart';
import '../../../core/constants/app_constants.dart';

class SearchFilterBottomSheet extends StatefulWidget {
  final String selectedCourse;
  final String selectedLocation;
  final DateTime? selectedDate;
  final String selectedStatus;
  final Function(String course, String location, DateTime? date, String status) onApplyFilters;

  const SearchFilterBottomSheet({
    super.key,
    required this.selectedCourse,
    required this.selectedLocation,
    required this.selectedDate,
    required this.selectedStatus,
    required this.onApplyFilters,
  });

  @override
  State<SearchFilterBottomSheet> createState() => _SearchFilterBottomSheetState();
}

class _SearchFilterBottomSheetState extends State<SearchFilterBottomSheet> {
  late String _tempSelectedCourse;
  late String _tempSelectedLocation;
  late DateTime? _tempSelectedDate;
  late String _tempSelectedStatus;

  @override
  void initState() {
    super.initState();
    _tempSelectedCourse = widget.selectedCourse;
    _tempSelectedLocation = widget.selectedLocation;
    _tempSelectedDate = widget.selectedDate;
    _tempSelectedStatus = widget.selectedStatus;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            margin: EdgeInsets.only(top: 8.h),
            width: 40.w,
            height: 4.h,
            decoration: BoxDecoration(
              color: AppColors.grey400,
              borderRadius: BorderRadius.circular(2.r),
            ),
          ),
          
          // Header
          Padding(
            padding: EdgeInsets.all(16.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '검색 필터',
                  style: TextStyle(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    setState(() {
                      _tempSelectedCourse = '전체';
                      _tempSelectedLocation = '전체';
                      _tempSelectedDate = null;
                      _tempSelectedStatus = '모집 중';
                    });
                  },
                  child: Text(
                    '초기화',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14.sp,
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // Filter options
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Course filter
                  _buildFilterSection(
                    '코스',
                    AppConstants.courseOptions,
                    _tempSelectedCourse,
                    (value) => setState(() => _tempSelectedCourse = value),
                  ),
                  
                  SizedBox(height: 24.h),
                  
                  // Location filter
                  _buildFilterSection(
                    '미팅 장소',
                    AppConstants.meetingLocations,
                    _tempSelectedLocation,
                    (value) => setState(() => _tempSelectedLocation = value),
                  ),
                  
                  SizedBox(height: 24.h),
                  
                  // Date filter
                  _buildDateFilter(),
                  
                  SizedBox(height: 24.h),
                  
                  // Status filter
                  _buildFilterSection(
                    '상태',
                    ['전체', '모집 중', '확정됨'],
                    _tempSelectedStatus,
                    (value) => setState(() => _tempSelectedStatus = value),
                  ),
                ],
              ),
            ),
          ),
          
          // Apply button
          Padding(
            padding: EdgeInsets.all(16.w),
            child: SizedBox(
              width: double.infinity,
              height: 56.h,
              child: ElevatedButton(
                onPressed: () {
                  widget.onApplyFilters(
                    _tempSelectedCourse,
                    _tempSelectedLocation,
                    _tempSelectedDate,
                    _tempSelectedStatus,
                  );
                  Navigator.of(context).pop();
                },
                child: Text(
                  '필터 적용',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterSection(
    String title,
    List<String> options,
    String selectedValue,
    Function(String) onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: 12.h),
        Wrap(
          spacing: 8.w,
          runSpacing: 8.h,
          children: options.map((option) {
            final isSelected = selectedValue == option;
            return GestureDetector(
              onTap: () => onChanged(option),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary : AppColors.grey100,
                  borderRadius: BorderRadius.circular(20.r),
                  border: Border.all(
                    color: isSelected ? AppColors.primary : AppColors.grey300,
                  ),
                ),
                child: Text(
                  option,
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: isSelected ? AppColors.white : AppColors.textPrimary,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildDateFilter() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '날짜',
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: 12.h),
        InkWell(
          onTap: () async {
            final DateTime? picked = await showDatePicker(
              context: context,
              initialDate: _tempSelectedDate ?? DateTime.now(),
              firstDate: DateTime.now(),
              lastDate: DateTime.now().add(const Duration(days: 30)),
            );
            
            if (picked != null) {
              setState(() {
                _tempSelectedDate = picked;
              });
            }
          },
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.grey300),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _tempSelectedDate != null
                      ? '${_tempSelectedDate!.year}년 ${_tempSelectedDate!.month}월 ${_tempSelectedDate!.day}일'
                      : '날짜 선택',
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: _tempSelectedDate != null 
                        ? AppColors.textPrimary 
                        : AppColors.textDisabled,
                  ),
                ),
                Icon(
                  Icons.calendar_today,
                  color: AppColors.textSecondary,
                  size: 20.sp,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

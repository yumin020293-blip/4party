import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/party_provider.dart';
import '../../../core/constants/colors.dart';
import '../../../core/constants/app_constants.dart';
import '../widgets/search_filter_bottom_sheet.dart';
import '../widgets/party_search_card.dart';
import '../../party/screens/party_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  
  String _selectedCourse = '전체';
  String _selectedLocation = '전체';
  DateTime? _selectedDate;
  String _selectedStatus = '모집 중';

  @override
  void initState() {
    super.initState();
    _loadParties();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadParties() async {
    final partyProvider = Provider.of<PartyProvider>(context, listen: false);
    await partyProvider.loadParties(
      course: _selectedCourse == '전체' ? null : _selectedCourse,
      status: _selectedStatus == '전체' ? null : _selectedStatus,
    );
  }

  void _showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => SearchFilterBottomSheet(
        selectedCourse: _selectedCourse,
        selectedLocation: _selectedLocation,
        selectedDate: _selectedDate,
        selectedStatus: _selectedStatus,
        onApplyFilters: (course, location, date, status) {
          setState(() {
            _selectedCourse = course;
            _selectedLocation = location;
            _selectedDate = date;
            _selectedStatus = status;
          });
          _loadParties();
        },
      ),
    );
  }

  void _onPartyTap(party) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => PartyDetailScreen(party: party),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('파티 검색'),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune),
            onPressed: _showFilterBottomSheet,
          ),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: EdgeInsets.all(16.w),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: '파티 검색...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
              onChanged: (value) {
                setState(() {});
              },
            ),
          ),

          // Filter chips
          Container(
            height: 50.h,
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _buildFilterChip('코스', _selectedCourse),
                SizedBox(width: 8.w),
                _buildFilterChip('장소', _selectedLocation),
                SizedBox(width: 8.w),
                _buildFilterChip('날짜', _selectedDate != null 
                    ? '${_selectedDate!.month}/${_selectedDate!.day}' 
                    : '전체'),
                SizedBox(width: 8.w),
                _buildFilterChip('상태', _selectedStatus),
              ],
            ),
          ),

          SizedBox(height: 8.h),

          // Results count
          Consumer<PartyProvider>(
            builder: (context, partyProvider, child) {
              return Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '검색 결과 ${partyProvider.parties.length}개',
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    TextButton(
                      onPressed: _loadParties,
                      child: Text(
                        '새로고침',
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),

          // Party list
          Expanded(
            child: Consumer<PartyProvider>(
              builder: (context, partyProvider, child) {
                if (partyProvider.isLoading && partyProvider.parties.isEmpty) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                if (partyProvider.parties.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.search_off,
                          size: 64.sp,
                          color: AppColors.textDisabled,
                        ),
                        SizedBox(height: 16.h),
                        Text(
                          '검색 결과가 없습니다',
                          style: TextStyle(
                            fontSize: 16.sp,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          '다른 조건으로 검색해보세요',
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: AppColors.textDisabled,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: _loadParties,
                  child: ListView.builder(
                    controller: _scrollController,
                    padding: EdgeInsets.all(16.w),
                    itemCount: partyProvider.parties.length,
                    itemBuilder: (context, index) {
                      final party = partyProvider.parties[index];
                      return Padding(
                        padding: EdgeInsets.only(bottom: 12.h),
                        child: PartySearchCard(
                          party: party,
                          onTap: () => _onPartyTap(party),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String value) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.primary.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$label: ',
            style: TextStyle(
              fontSize: 12.sp,
              color: AppColors.textSecondary,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

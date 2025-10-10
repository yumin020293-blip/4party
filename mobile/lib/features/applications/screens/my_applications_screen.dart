import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/party_provider.dart';
import '../../../core/constants/colors.dart';
import '../../../core/models/application_model.dart';
import '../widgets/application_card.dart';
import '../../party/screens/party_detail_screen.dart';

class MyApplicationsScreen extends StatefulWidget {
  const MyApplicationsScreen({super.key});

  @override
  State<MyApplicationsScreen> createState() => _MyApplicationsScreenState();
}

class _MyApplicationsScreenState extends State<MyApplicationsScreen> with TickerProviderStateMixin {
  late TabController _tabController;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadApplications();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadApplications() async {
    final partyProvider = Provider.of<PartyProvider>(context, listen: false);
    await partyProvider.loadUserApplications();
  }

  void _onApplicationTap(application) {
    // Navigate to party detail if party info is available
    if (application.party != null) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => PartyDetailScreen(party: application.party!),
        ),
      );
    }
  }

  List<Application> _getFilteredApplications(List<Application> applications, int tabIndex) {
    switch (tabIndex) {
      case 0: // 전체
        return applications;
      case 1: // 대기 중
        return applications.where((app) => app.isPending).toList();
      case 2: // 확정됨
        return applications.where((app) => app.isConfirmed).toList();
      default:
        return applications;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('내 지원 현황'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: '전체'),
            Tab(text: '대기 중'),
            Tab(text: '확정됨'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildApplicationList(0),
          _buildApplicationList(1),
          _buildApplicationList(2),
        ],
      ),
    );
  }

  Widget _buildApplicationList(int tabIndex) {
    return Consumer<PartyProvider>(
      builder: (context, partyProvider, child) {
        final filteredApplications = _getFilteredApplications(
          partyProvider.applications,
          tabIndex,
        );

        if (partyProvider.isLoading && partyProvider.applications.isEmpty) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (filteredApplications.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  _getEmptyIcon(tabIndex),
                  size: 64.sp,
                  color: AppColors.textDisabled,
                ),
                SizedBox(height: 16.h),
                Text(
                  _getEmptyMessage(tabIndex),
                  style: TextStyle(
                    fontSize: 16.sp,
                    color: AppColors.textSecondary,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  _getEmptySubMessage(tabIndex),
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
          onRefresh: _loadApplications,
          child: ListView.builder(
            controller: _scrollController,
            padding: EdgeInsets.all(16.w),
            itemCount: filteredApplications.length,
            itemBuilder: (context, index) {
              final application = filteredApplications[index];
              return Padding(
                padding: EdgeInsets.only(bottom: 12.h),
                child: ApplicationCard(
                  application: application,
                  onTap: () => _onApplicationTap(application),
                ),
              );
            },
          ),
        );
      },
    );
  }

  IconData _getEmptyIcon(int tabIndex) {
    switch (tabIndex) {
      case 0:
        return Icons.assignment_outlined;
      case 1:
        return Icons.hourglass_empty;
      case 2:
        return Icons.check_circle_outline;
      default:
        return Icons.assignment_outlined;
    }
  }

  String _getEmptyMessage(int tabIndex) {
    switch (tabIndex) {
      case 0:
        return '지원한 파티가 없습니다';
      case 1:
        return '대기 중인 파티가 없습니다';
      case 2:
        return '확정된 파티가 없습니다';
      default:
        return '지원한 파티가 없습니다';
    }
  }

  String _getEmptySubMessage(int tabIndex) {
    switch (tabIndex) {
      case 0:
        return '새로운 파티에 지원해보세요!';
      case 1:
        return '파티장의 승인을 기다리고 있습니다';
      case 2:
        return '확정된 파티에 참여해보세요!';
      default:
        return '새로운 파티에 지원해보세요!';
    }
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/party_provider.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/constants/colors.dart';
import '../widgets/party_card.dart';
import '../widgets/floating_create_button.dart';
import '../../party/screens/party_detail_screen.dart';
import '../../party/screens/create_party_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> with TickerProviderStateMixin {
  late TabController _tabController;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final partyProvider = Provider.of<PartyProvider>(context, listen: false);
    await partyProvider.loadParties();
  }

  void _refreshData() {
    _loadData();
  }

  void _onPartyTap(party) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => PartyDetailScreen(party: party),
      ),
    );
  }

  void _onCreatePartyTap() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const CreatePartyScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          '사파뤼',
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshData,
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'logout') {
                _showLogoutDialog();
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout, color: AppColors.textSecondary),
                    SizedBox(width: 8),
                    Text('로그아웃'),
                  ],
                ),
              ),
            ],
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: '모집 중'),
            Tab(text: '확정됨'),
          ],
        ),
      ),
      body: Consumer2<PartyProvider, AuthProvider>(
        builder: (context, partyProvider, authProvider, child) {
          if (partyProvider.isLoading && partyProvider.parties.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          return TabBarView(
            controller: _tabController,
            children: [
              _buildPartyList(partyProvider.recruitingParties),
              _buildPartyList(partyProvider.confirmedParties),
            ],
          );
        },
      ),
      floatingActionButton: const FloatingCreateButton(),
    );
  }

  Widget _buildPartyList(List<dynamic> parties) {
    if (parties.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.local_taxi_outlined,
              size: 64.sp,
              color: AppColors.textDisabled,
            ),
            SizedBox(height: 16.h),
            Text(
              '현재 파티가 없습니다',
              style: TextStyle(
                fontSize: 16.sp,
                color: AppColors.textSecondary,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              '새로운 파티를 만들어보세요!',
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
      onRefresh: () async {
        _refreshData();
      },
      child: ListView.builder(
        controller: _scrollController,
        padding: EdgeInsets.all(16.w),
        itemCount: parties.length,
        itemBuilder: (context, index) {
          final party = parties[index];
          return Padding(
            padding: EdgeInsets.only(bottom: 12.h),
            child: PartyCard(
              party: party,
              onTap: () => _onPartyTap(party),
            ),
          );
        },
      ),
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('로그아웃'),
        content: const Text('정말 로그아웃하시겠습니까?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('취소'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Provider.of<AuthProvider>(context, listen: false).logout();
            },
            child: const Text('로그아웃'),
          ),
        ],
      ),
    );
  }
}

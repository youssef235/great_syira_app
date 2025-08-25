import 'package:ciaosyria/Features/ride_history/screens/ride_details_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:animations/animations.dart';
import '../../../api_services/ApiClient.dart';
import '../../../cubit/profile/profile_cubit.dart';
import '../../../cubit/profile/profile_state.dart';
import '../../../widgets/CustomAppBar.dart';
import '../cubit/ride_history_cubit.dart';
import '../cubit/ride_history_state.dart';
import '../models/ride_history_model.dart';
import '../widgets/ride_history_card.dart';
import '../widgets/ride_history_statistics.dart';

class RideHistoryScreen extends StatefulWidget {
  const RideHistoryScreen({Key? key}) : super(key: key);

  @override
  _RideHistoryScreenState createState() => _RideHistoryScreenState();
}

class _RideHistoryScreenState extends State<RideHistoryScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  String? _currentStatus;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(_handleTabSelection);

    _currentStatus = 'all';
    context.read<RideHistoryCubit>().fetchRideHistory(status: _currentStatus!);
    context.read<ProfileCubit>().fetchProfile();

    // تأكيد مزامنة التبويبة الأولى
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _handleTabSelection();
    });
  }

  void _handleTabSelection() {
    if (!_tabController.indexIsChanging) {
      final newStatus = _getStatusFromTab(_tabController.index);
      if (_currentStatus != newStatus) {
        _currentStatus = newStatus;
        context.read<RideHistoryCubit>().fetchRideHistory(status: _currentStatus!);
      }
    }
  }

  @override
  void dispose() {
    _tabController.removeListener(_handleTabSelection);
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final profileState = context.watch<ProfileCubit>().state;

    bool customerInRide = false;
    if (profileState is ProfileLoaded) {
      customerInRide = profileState.profile.inRide;
    }

    return Scaffold(
      appBar: CustomAppBar(title: 'تاريخ الطلبات'),
      body: Column(
        children: [
          SizedBox(height: 10.h),
          _buildCustomTabBar(theme),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => context.read<RideHistoryCubit>().fetchRideHistory(status: _currentStatus!),
              child: BlocBuilder<RideHistoryCubit, RideHistoryState>(
                builder: (context, state) {
                  if (state is RideHistoryLoading) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (state is RideHistoryLoaded) {
                    return ListView.builder(
                      padding: EdgeInsets.symmetric(vertical: 8.h),
                      itemCount: state.rides.length + (state.hasMore ? 2 : 1),
                      itemBuilder: (context, index) {
                        if (index == 0) {
                          return FadeTransition(
                            opacity: CurvedAnimation(
                              parent: ModalRoute.of(context)!.animation!,
                              curve: Curves.easeInOut,
                            ),
                            child: RideHistoryStatistics(statistics: state.statistics),
                          );
                        }

                        if (index == state.rides.length + 1 && state.hasMore) {
                          context.read<RideHistoryCubit>().fetchRideHistory(
                            loadMore: true,
                            status: _currentStatus!,
                          );
                          return const Center(child: CircularProgressIndicator());
                        }

                        if (index - 1 >= state.rides.length) return const SizedBox.shrink();

                        Ride? cancelableRide;
                        if (!customerInRide) {
                          for (final ride in state.rides) {
                            if (ride.status != 'accepted' && ride.status != 'cancelled' && ride.inRide == false) {
                              cancelableRide = ride;
                              break;
                            }
                          }
                        }

                        final ride = state.rides[index - 1];

                        return OpenContainer(
                          transitionType: ContainerTransitionType.fadeThrough,
                          openBuilder: (context, _) => RideDetailsScreen(ride: ride),
                          closedBuilder: (context, openContainer) => RideHistoryCard(
                            ride: ride,
                            onTap: openContainer,
                            onCancel: (cancelableRide != null && ride.id == cancelableRide.id)
                                ? () => _handleCancelRide(ride.id)
                                : null,
                          ),
                        );
                      },
                    );
                  } else if (state is RideHistoryError) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('خطأ: ${state.message}', style: TextStyle(fontSize: 16.sp)),
                          SizedBox(height: 16.h),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                              backgroundColor: theme.primaryColor,
                            ),
                            onPressed: () => context.read<RideHistoryCubit>().fetchRideHistory(status: _currentStatus!),
                            child: Text('إعادة المحاولة', style: TextStyle(fontSize: 14.sp, color: Colors.white)),
                          ),
                        ],
                      ),
                    );
                  }
                  return Center(child: Text('لا توجد بيانات', style: TextStyle(fontSize: 16.sp)));
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getStatusFromTab(int tabIndex) {
    switch (tabIndex) {
      case 0:
        return 'all';
      case 1:
        return 'finished';
      case 2:
        return 'cancelled';
      default:
        return 'all';
    }
  }

  Widget _buildCustomTabBar(ThemeData theme) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        width: double.infinity,
        height: 50,
        margin: EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[300]!, width: 1),
        ),
        child: Stack(
          children: [
            // ✅ المؤشر المتحرك الذكي
            AnimatedBuilder(
              animation: _tabController.animation!,
              builder: (context, child) {
                double animationValue = _tabController.animation!.value.clamp(0.0, 2.0);
                // نحسب القيمة العكسية لمحاذاة RTL: 0 -> right, 1 -> center, 2 -> left
                double rtlAlignedValue = 1.0 - (animationValue / 2); // بين 1.0 → 0.0
                double xAlign = rtlAlignedValue * 2 - 1; // يتحول إلى -1 ← 1 (لـ Align)

                return Align(
                  alignment: Alignment(xAlign, 0),
                  child: Container(
                    width: MediaQuery.of(context).size.width / 3 - 32,
                    height: 50,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.blue[300]!, Colors.blue[500]!],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 6,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),

            // ✅ التبويبات
            TabBar(
              controller: _tabController,
              labelStyle: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.bold,
                fontFamily: 'Cairo',
              ),
              unselectedLabelStyle: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
                color: Colors.grey[600],
                fontFamily: 'Cairo',
              ),
              indicator: const BoxDecoration(), // نلغي المؤشر الافتراضي
              labelColor: Colors.white,
              unselectedLabelColor: Colors.grey[700],
              labelPadding: EdgeInsets.zero,
              tabs: const [
                Tab(text: 'الكل'),
                Tab(text: 'مكتمل'),
                Tab(text: 'ملغي'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _handleCancelRide(int rideId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('تأكيد الإلغاء'),
        content: Text('هل تريد إلغاء هذه الرحلة؟'),
        actions: [
          TextButton(child: Text('لا'), onPressed: () => Navigator.pop(context, false)),
          ElevatedButton(child: Text('نعم'), onPressed: () => Navigator.pop(context, true)),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await ApiClient(baseUrl: 'https://ridenew-production-d802.up.railway.app/').request(
          path: 'authentication/cancel-ride/',
          method: 'POST',
        );

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('تم إلغاء الرحلة')),
        );

        context.read<RideHistoryCubit>().fetchRideHistory(status: _currentStatus!);
        context.read<ProfileCubit>().fetchProfile();
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('حدث خطأ أثناء الإلغاء')),
        );
      }
    }
  }
}

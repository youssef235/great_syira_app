import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../Features/car/Screen/ManageCarsScreen.dart';
import '../../Features/online_store/Screen/ManageProductsScreen.dart';
import '../../Features/ride_history/cubit/ride_history_cubit.dart';
import '../../Features/ride_history/screens/ride_history_screen.dart';
import '../../setup/setup.dart';
import '../chat/ChatsScreen.dart';
import '../OrderHistoryScreen.dart';
import '../ProfileScreen.dart';
import 'CurrentTaskScreen.dart';
import 'DriverHomeScreen.dart';
import 'ProviderHomeScreen.dart';

class ProviderDriverMainScreen extends StatefulWidget {
  final String userType;
  final String serviceType;

  const ProviderDriverMainScreen({
    Key? key,
    required this.userType,
    required this.serviceType,
  }) : super(key: key);

  @override
  State<ProviderDriverMainScreen> createState() => _ProviderDriverMainScreenState();
}

class _ProviderDriverMainScreenState extends State<ProviderDriverMainScreen> {
  int _currentIndex = 0;
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _currentIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onItemTapped(int index) {
    setState(() {
      _currentIndex = index;
      _pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDriver = widget.userType == 'DR';
    final isCarAgency = widget.userType == 'PR' && widget.serviceType.toLowerCase() == 'car agency';
    final isOnlineStore = widget.userType == 'PR' && widget.serviceType.toLowerCase() == 'online store';

    final List<Widget> _screens = [
      isDriver ? const DriverHomeScreen() : const ProviderHomeScreen(),
      const CurrentTaskScreen(),
       ChatsScreen(),
      isCarAgency
          ?  ManageCarsScreen()
          : isOnlineStore
          ?  ManageProductsScreen()
          : BlocProvider.value(
        value: getIt<RideHistoryCubit>(),
        child: const RideHistoryScreen(),
      ),
      const ProfileScreen(),
    ];

    return Scaffold(
      body: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        children: _screens,
        onPageChanged: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
      ),
      bottomNavigationBar: _buildModernBottomNavBar(),
    );
  }

  Widget _buildModernBottomNavBar() {
    final isCarAgency = widget.userType == 'PR' && widget.serviceType.toLowerCase() == 'car agency';
    final isOnlineStore = widget.userType == 'PR' && widget.serviceType.toLowerCase() == 'online store';

    return Container(
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        child: BottomNavigationBar(
          items: <BottomNavigationBarItem>[
            BottomNavigationBarItem(
              icon: const Icon(Icons.home_outlined),
              activeIcon: const Icon(Icons.home),
              label: 'الرئيسية',
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.assignment_outlined),
              activeIcon: const Icon(Icons.assignment),
              label: 'المهام',
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.chat_bubble_outline),
              activeIcon: const Icon(Icons.chat),
              label: 'المحادثة',
            ),
            BottomNavigationBarItem(
              icon: Icon(
                isCarAgency
                    ? Icons.directions_car_outlined
                    : isOnlineStore
                    ? Icons.store_outlined
                    : Icons.receipt_outlined,
              ),
              activeIcon: Icon(
                isCarAgency
                    ? Icons.directions_car
                    : isOnlineStore
                    ? Icons.store
                    : Icons.receipt,
              ),
              label: isCarAgency
                  ? 'السيارات'
                  : isOnlineStore
                  ? 'المنتجات'
                  : 'السجل',
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.person_outlined),
              activeIcon: const Icon(Icons.person),
              label: 'الملف',
            ),
          ],
          currentIndex: _currentIndex,
          selectedItemColor: Theme.of(context).primaryColor,
          unselectedItemColor: Colors.grey,
          showUnselectedLabels: true,
          type: BottomNavigationBarType.fixed,
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          elevation: 10,
          onTap: _onItemTapped,
        ),
      ),
    );
  }
}
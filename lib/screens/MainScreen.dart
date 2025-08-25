import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get_it/get_it.dart';
import '../Features/ride_history/cubit/ride_history_cubit.dart';
import '../Features/ride_history/screens/ride_history_screen.dart';
import '../api_services/ApiClient.dart';
import '../api_services/ApiService_request.dart';
import '../cubit/Service/ServiceCubit.dart';
import '../cubit/auth/AuthCubit.dart';
import '../cubit/auth/AuthState.dart';
import '../cubit/profile/profile_cubit.dart';
import '../cubit/profile/profile_state.dart';
import '../locallization/AppLocalizations.dart';
import '../setup/setup.dart';
import 'AllNearbyProvidersScreen.dart';
import 'HomeScreen.dart';
import 'NearbyServicesScreen.dart';
import 'OrderHistoryScreen.dart';
import 'ProfileScreen.dart';
import 'WalletScreen.dart';
import 'chat/ChatsScreen.dart';

class MainScreen extends StatefulWidget {
  @override
  _MainScreenState createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;
  late PageController _pageController;

  final List<Widget> _screens = [
    HomeScreen(),
    BlocProvider.value(
      value: getIt<RideHistoryCubit>(),
      child: RideHistoryScreen(),
    ),
    ChatsScreen(),
    NearbyServicesScreen(),
    ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _selectedIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
      _pageController.animateToPage(
        index,
        duration: Duration(milliseconds: 300), // مدة الانتقال
        curve: Curves.easeInOut, // نوع الانتقال (سلس)
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: GetIt.instance<ProfileCubit>(),
      child: MultiBlocListener(
        listeners: [
          BlocListener<AuthCubit, AuthState>(
            listener: (context, state) {
              print('🔍 AuthCubit state: $state');
              if (state is AuthInitial) {
                print('🔍 AuthInitial detected in MainScreen, navigation handled by AuthCubit');
              }
            },
          ),
          BlocListener<ProfileCubit, ProfileState>(
            listener: (context, state) {
              print('🔍 ProfileCubit state: $state');
              if (state is ProfileError) {
                print('❌ Profile error: ${state.message}');
              }
            },
          ),
        ],
        child: Scaffold(
          body: PageView(
            controller: _pageController,
            physics: NeverScrollableScrollPhysics(), // منع التمرير اليدوي
            children: _screens,
            onPageChanged: (index) {
              setState(() {
                _selectedIndex = index;
              });
            },
          ),
          bottomNavigationBar: _buildModernBottomNavBar(),
        ),
      ),
    );
  }

  Widget _buildModernBottomNavBar() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        child: BottomNavigationBar(
          items: <BottomNavigationBarItem>[
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: AppLocalizations.of(context).home,
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.history_outlined),
              activeIcon: Icon(Icons.history),
              label: AppLocalizations.of(context).manageOrders,
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.chat_bubble_outline),
              activeIcon: Icon(Icons.chat),
              label: 'Chats',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.near_me_outlined),
              activeIcon: Icon(Icons.near_me),
              label: AppLocalizations.of(context).wallet,
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outlined),
              activeIcon: Icon(Icons.person),
              label: AppLocalizations.of(context).profile,
            ),
          ],
          currentIndex: _selectedIndex,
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
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:get_it/get_it.dart';
// import '../cubit/auth/AuthCubit.dart';
// import '../cubit/auth/AuthState.dart';
// import '../cubit/profile/profile_cubit.dart';
// import '../locallization/AppLocalizations.dart';
// import 'HomeScreen.dart';
// import 'OrderHistoryScreen.dart';
// import 'ProfileScreen.dart';
// import 'WalletScreen.dart';
// import 'SettingsScreen.dart';
//
// class MainScreen extends StatefulWidget {
//   @override
//   _MainScreenState createState() => _MainScreenState();
// }
//
// class _MainScreenState extends State<MainScreen> {
//   int _selectedIndex = 0;
//   final List<GlobalKey<NavigatorState>> _navigatorKeys = [
//     GlobalKey<NavigatorState>(),
//     GlobalKey<NavigatorState>(),
//     GlobalKey<NavigatorState>(),
//     GlobalKey<NavigatorState>(),
//   ];
//
//   final List<Widget> _screens = [
//     HomeScreen(),
//     OrderHistoryScreen(),
//     WalletScreen(),
//     ProfileScreen(),
//   ];
//
//   void _onItemTapped(int index) {
//     setState(() {
//       _selectedIndex = index;
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return BlocProvider.value(
//       value: GetIt.instance<ProfileCubit>(), // توفير ProfileCubit
//       child: BlocListener<AuthCubit, AuthState>(
//         listener: (context, state) {
//           if (state is AuthInitial) {
//             Navigator.pushReplacementNamed(context, '/login');
//           }
//         },
//         child: IndexedStack(
//           index: _selectedIndex,
//           children: _screens.asMap().entries.map((entry) {
//             return Offstage(
//               offstage: _selectedIndex != entry.key,
//               child: Navigator(
//                 key: _navigatorKeys[entry.key],
//                 onGenerateRoute: (settings) {
//                   return MaterialPageRoute(
//                     builder: (context) => entry.value,
//                   );
//                 },
//               ),
//             );
//           }).toList(),
//         ),
//       ),
//     );
//   }
// }
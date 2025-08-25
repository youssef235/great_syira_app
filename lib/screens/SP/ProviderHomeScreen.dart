import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../cubit/service_request/service_ride_cubit.dart';
import '../../cubit/service_request/service_ride_state.dart';
import '../../locallization/AppLocalizations.dart';
import '../../widgets/CustomAppBar.dart';

class ProviderHomeScreen extends StatefulWidget {
  const ProviderHomeScreen({super.key});

  @override
  State<ProviderHomeScreen> createState() => _ProviderHomeScreenState();
}

class _ProviderHomeScreenState extends State<ProviderHomeScreen> {
  final List<String> bannerImages = const [
    'assets/imgs/banner.png',
    'assets/imgs/banner.png',
    'assets/imgs/banner.png',
  ];

  final List<Map<String, dynamic>> providerOptions = const [
    {
      'title': 'المهام الجديدة',
      'icon': Icons.assignment_turned_in,
      'color': Color(0xFF0288D1),
      'route': '/current_tasks',
    },
    {
      'title': 'السجل',
      'icon': Icons.history,
      'color': Color(0xFF4CAF50),
      'route': '/order_history',
    },
    {
      'title': 'الملف',
      'icon': Icons.person,
      'color': Color(0xFFFFA000),
      'route': '/profile',
    },
  ];

  @override
  Widget build(BuildContext context) {


    return Scaffold(
      appBar:  CustomAppBar(
        title: AppLocalizations.of(context).home,
        actions: [
          // _buildLanguageButton(context, isArabic),
        ],
      ),
      backgroundColor: const Color(0xFFF5F6FA),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _buildBannerSlider()),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  const Text(
                    'مرحبًا بك ',
                    style: TextStyle(fontSize: 25, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'إليك اختصارات مهمة لعملك كمقدم خدمة',
                    style: TextStyle(fontSize: 15, color: Colors.grey),
                  ),
                  const SizedBox(height: 20),
                  _buildOptionsGrid(context),
                  const SizedBox(height: 30),
                  _buildPromoCard(context),
                  const SizedBox(height: 30),

                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBannerSlider() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: CarouselSlider(
        options: CarouselOptions(
          height: 160.0,
          autoPlay: true,
          viewportFraction: 0.9,
        ),
        items: bannerImages.map((imagePath) {
          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 5.0),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                imagePath,
                fit: BoxFit.cover,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildOptionsGrid(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      itemCount: providerOptions.length,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 15,
        mainAxisSpacing: 15,
        childAspectRatio: 0.85,
      ),
      itemBuilder: (context, index) {
        final option = providerOptions[index];
        return GestureDetector(
          onTap: () {
            Navigator.pushNamed(context, option['route']);
          },
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: option['color'].withOpacity(0.15),
                  child: Icon(option['icon'], color: option['color'], size: 28),
                ),
                const SizedBox(height: 10),
                Text(
                  option['title'],
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildPromoCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          colors: [Color(0xFF7C4DFF), Color(0xFF9575CD)],
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  "اعمل أكثر 🔥",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  "كل مهمة تنجزها تزيد من فرصك بالوصول لعملاء جدد!",
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 20),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.arrow_forward, color: Color(0xFF7C4DFF)),
          ),
        ],
      ),
    );
  }
}

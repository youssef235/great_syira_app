import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';

import '../../locallization/AppLocalizations.dart';
import '../../widgets/CustomAppBar.dart';

class DriverHomeScreen extends StatelessWidget {
  const DriverHomeScreen({super.key});

  final List<String> bannerImages = const [
    'assets/imgs/banner.png',
    'assets/imgs/banner.png',
    'assets/imgs/banner.png',
  ];

  final List<Map<String, dynamic>> driverOptions = const [
    {
      'title': 'طلبات قريبة',
      'icon': Icons.location_on,
      'color': Color(0xFF0288D1),
      'route': '/current_tasks',
    },
    {
      'title': 'سجل الرحلات',
      'icon': Icons.local_taxi,
      'color': Color(0xFFE91E63),
      'route': '/order_history',
    },
    {
      'title': 'الملف الشخصي',
      'icon': Icons.person,
      'color': Color(0xFF4CAF50),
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
                    'مرحبًا بك 👋',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'إليك اختصارات تهمك كسائق',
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
      itemCount: driverOptions.length,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 15,
        mainAxisSpacing: 15,
        childAspectRatio: 0.85,
      ),
      itemBuilder: (context, index) {
        final option = driverOptions[index];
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
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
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
          colors: [Color(0xFFE91E63), Color(0xFFFFC107)],
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  "اكسب أكثر 💰",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  "كل رحلة تكملها، توصلك لمزيد من الأرباح!",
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
            child: const Icon(Icons.arrow_forward, color: Color(0xFFE91E63)),
          ),
        ],
      ),
    );
  }
}

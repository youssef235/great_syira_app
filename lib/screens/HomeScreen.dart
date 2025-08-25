import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:carousel_slider/carousel_slider.dart';
import '../cubit/ServiceListCubit/Service_List_cubit.dart';
import '../cubit/ServiceListCubit/service_list_state.dart';
import '../widgets/CustomAppBar.dart';
import 'AvailableItemsScreen.dart';
import 'ServiceRequestScreen.dart';

class HomeScreen extends StatefulWidget {
  @override
  State<HomeScreen> createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();

    context.read<ServiceListCubit>().fetchServices();


  }

  bool _isViewOnly(int serviceId) {
    return serviceId == 6 || serviceId == 3;
  }

  final List<String> bannerImages = [
    'assets/imgs/banner.png',
    'assets/imgs/banner.png',
    'assets/imgs/banner.png',
  ];

  final Map<int, Map<String, dynamic>> localServiceMeta = {
    6: {'name': 'المتجر الإلكتروني', 'icon': Icons.store, 'color': Color(0xFFD81B60)},
    2: {'name': 'توصيل الطعام', 'icon': Icons.fastfood, 'color': Color(0xFFE91E63)},
    3: {'name': 'وكالة السيارات', 'icon': Icons.car_rental, 'color': Color(0xFF4CAF50)},
    5: {'name': 'طلب سيارة', 'icon': Icons.directions_car, 'color': Color(0xFF0288D1)},
    1: {'name': 'خدمة التوصيل', 'icon': Icons.local_shipping, 'color': Color(0xFF7C4DFF)},
    4: {'name': 'الصيانة', 'icon': Icons.build, 'color': Color(0xFFFFA000)},
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: CustomAppBar(
        title: 'الرئيسية',
        actions: [],
      ),
      body: BlocBuilder<ServiceListCubit, ServiceListState>(
        builder: (context, state) {
          if (state is ServiceListLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is ServiceListLoaded) {
            final services = state.services
                .where((s) => localServiceMeta.containsKey(s['id']))
                .toList();

            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(child: _buildBannerSlider()),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 20),
                        _buildSectionTitle(),
                        const SizedBox(height: 10),
                        _buildSectionSubtitle(),
                        const SizedBox(height: 20),
                        _buildServicesGrid(context, services),
                        const SizedBox(height: 30),
                        _buildPromoCard(),
                        const SizedBox(height: 30),
                      ],
                    ),
                  ),
                ),
              ],
            );
          } else if (state is ServiceListError) {
            return Center(child: Text('خطأ: ${state.message}'));
          } else {
            return const Center(child: Text('لا توجد خدمات متاحة'));
          }
        },
      ),
    );
  }

  Widget _buildServicesGrid(BuildContext context, List<dynamic> services) {
    // ترتيب الخدمات بناءً على الـ ID
    services.sort((a, b) => a['id'].compareTo(b['id']));

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 15,
        mainAxisSpacing: 15,
        childAspectRatio: 0.9,
      ),
      itemCount: services.length,
      itemBuilder: (context, index) {
        final service = services[index];
        final int serviceId = service['id'];

        final match = localServiceMeta[serviceId];
        if (match == null) return const SizedBox();

        return GestureDetector(
          onTap: () {
            if (_isViewOnly(serviceId)) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AvailableItemsScreen(
                    serviceId: serviceId,
                    serviceName: match['name'],
                  ),
                ),
              );
            } else {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ServiceRequestScreen(
                    serviceId: serviceId,
                    serviceName: service['name'],
                  ),
                ),
              );
            }
          },
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                  child: Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: match['color'].withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(match['icon'], size: 25, color: match['color']),
                  ),
                ),
                const SizedBox(height: 12),
                Flexible(
                  child: Text(
                    match['name'],
                    style: const TextStyle(
                      fontSize: 15,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBannerSlider() {
    return Container(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10.0),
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
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: Colors.grey[300],
                      child: const Center(child: Icon(Icons.broken_image)),
                    );
                  },
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildSectionTitle() {
    return const Text(
      'نوع الخدمة',
      style: TextStyle(fontSize: 25 ,         fontWeight: FontWeight.w500,
      ),
    );
  }

  Widget _buildSectionSubtitle() {
    return const Text(
      'اختر الخدمة التي تريدها',
      style: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w500,
        color: Color(0xFF636E72),
      ),
    );
  }

  Widget _buildPromoCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          colors: [Color(0xFF0288D1), Color(0xFF4FC3F7)],
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end, // Always right-aligned for Arabic
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  'عروض حصرية',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'استفد من الخصومات الآن!',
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
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.arrow_back, // Always back arrow for Arabic
              color: Color(0xFF0288D1),
            ),
          ),
        ],
      ),
    );
  }
}
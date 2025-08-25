import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import '../cubit/ServiceListCubit/Service_List_cubit.dart';
import '../cubit/ServiceListCubit/service_list_state.dart';
import '../cubit/Service/ServiceCubit.dart';
import '../widgets/CustomAppBar.dart';
import 'NearbyProvidersScreen.dart';

class NearbyServicesScreen extends StatefulWidget {
  @override
  _NearbyServicesScreenState createState() => _NearbyServicesScreenState();
}

class _NearbyServicesScreenState extends State<NearbyServicesScreen> {
  final Map<int, Map<String, dynamic>> localServiceMeta = {
    6: {'name': 'المتجر الإلكتروني', 'icon': Icons.store, 'color': Color(0xFFD81B60)},
    2: {'name': 'توصيل الطعام', 'icon': Icons.fastfood, 'color': Color(0xFFE91E63)},
    3: {'name': 'وكالة السيارات', 'icon': Icons.car_rental, 'color': Color(0xFF4CAF50)},
    5: {'name': 'طلب سيارة', 'icon': Icons.directions_car, 'color': Color(0xFF0288D1)},
    1: {'name': 'خدمة التوصيل', 'icon': Icons.local_shipping, 'color': Color(0xFF7C4DFF)},
    4: {'name': 'الصيانة', 'icon': Icons.build, 'color': Color(0xFFFFA000)},
  };

  Position? _currentPosition;
  Map<int, List<dynamic>> _cachedProviders = {};

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
    _prefetchProviders();
  }

  Future<void> _getCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('⚠️ خدمات الموقع معطلة')),
        );
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('⚠️ تم رفض إذن الموقع')),
          );
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('⚠️ تم رفض إذن الموقع بشكل دائم')),
        );
        return;
      }

      _currentPosition = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      setState(() {});
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('⚠️ تعذر الحصول على الموقع الحالي')),
      );
    }
  }

  Future<void> _prefetchProviders() async {
    if (_currentPosition == null) return;
    final cubit = context.read<ServiceRequestCubit>();
    for (var serviceId in localServiceMeta.keys) {
      try {
        final providers = await cubit.fetchNearbyProviders(
          latitude: _currentPosition!.latitude,
          longitude: _currentPosition!.longitude,
          serviceId: serviceId,
        );
      } catch (e) {
        // تجاهل الأخطاء في التحميل المسبق
      }
    }
  }

  Future<void> _openNearbyProviders(BuildContext context, int serviceId) async {
    if (_currentPosition == null) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(child: CircularProgressIndicator()),
      );
      await _getCurrentLocation();
      Navigator.pop(context);
    }

    if (_currentPosition != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => NearbyProvidersScreen(
            latitude: _currentPosition!.latitude,
            longitude: _currentPosition!.longitude,
            serviceId: serviceId,
            cachedProviders: _cachedProviders[serviceId],
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('⚠️ تعذر الحصول على الموقع الحالي')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'الخدمات القريبة',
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

            return Padding(
              padding: const EdgeInsets.all(16),
              child: GridView.builder(
                itemCount: services.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 1,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                ),
                itemBuilder: (context, index) {
                  final service = services[index];
                  final id = service['id'];
                  final meta = localServiceMeta[id]!;

                  return GestureDetector(
                    onTap: () => _openNearbyProviders(context, id),
                    child: Container(
                      decoration: BoxDecoration(
                        color: meta['color'].withOpacity(0.1),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(meta['icon'], size: 40, color: meta['color']),
                          const SizedBox(height: 10),
                          Text(
                            meta['name'],
                            style: TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.w500,
                              color: meta['color'],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            );
          } else if (state is ServiceListError) {
            return Center(child: Text('حدث خطأ: ${state.message}'));
          } else {
            return const Center(child: Text('لا توجد خدمات متاحة.'));
          }
        },
      ),
    );
  }
}
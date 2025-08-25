import 'package:animate_do/animate_do.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:shimmer/shimmer.dart';
import '../api_services/ApiClient.dart';
import '../api_services/ApiService_request.dart';
import '../cubit/Service/ServiceCubit.dart';
import '../cubit/Service/ServiceState.dart';
import '../firebase_services/FirebaseChatServices.dart';
import '../cubit/chat/chat_cubit.dart';
import '../cubit/auth/AuthCubit.dart';
import '../cubit/auth/AuthState.dart';
import '../widgets/CustomAppBar.dart';
import 'chat/ChatDetailScreen.dart';

class NearbyProvidersScreen extends StatefulWidget {
  final double latitude;
  final double longitude;
  final int serviceId;
  final List<dynamic>? cachedProviders;

  const NearbyProvidersScreen({
    Key? key,
    required this.latitude,
    required this.longitude,
    required this.serviceId,
    this.cachedProviders,
  }) : super(key: key);

  @override
  _NearbyProvidersScreenState createState() => _NearbyProvidersScreenState();
}

class _NearbyProvidersScreenState extends State<NearbyProvidersScreen> {
  int? _expandedIndex;

  void _showSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(fontFamily: 'Tajawal')),
        backgroundColor: Theme.of(context).colorScheme.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Future<void> _startChat(BuildContext context, dynamic provider) async {
    final authState = context.read<AuthCubit>().state;
    final currentUserId = authState is AuthAuthenticated ? authState.userId : '';
    if (currentUserId.isEmpty) {
      _showSnackBar(context, 'خطأ: يجب تسجيل الدخول أولاً');
      return;
    }

    try {
      final chatId = await FirebaseChatServices().startChat(
        currentUserId: currentUserId,
        otherUserId: provider.id.toString(),
        otherUserName: provider.name ?? '',
        otherUserImageUrl: provider.imageUrl ?? '',
      );

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (_) => ChatCubit(FirebaseChatServices(), currentUserId),
            child: ChatDetailScreen(
              chatId: chatId,
              apiUserId: currentUserId,
            ),
          ),
        ),
      );
    } catch (e) {
      _showSnackBar(context, 'خطأ في بدء المحادثة: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.read<AuthCubit>().state;
    final currentUserId = authState is AuthAuthenticated ? authState.userId : '';

    return BlocProvider(
      create: (context) => ServiceRequestCubit(
        ApiService(ApiClient(baseUrl: 'https://ridenew-production-d802.up.railway.app/')),
      )..fetchNearbyProviders(
        latitude: widget.latitude,
        longitude: widget.longitude,
        serviceId: widget.serviceId,
      ),
      child: Scaffold(
        appBar: CustomAppBar(
          title: 'مقدمي الخدمة القريبون',
          actions: [],
        ),
        body: Directionality(
          textDirection: TextDirection.rtl,
          child: BlocBuilder<ServiceRequestCubit, ServiceRequestState>(
            builder: (context, state) {
              if (state is ServiceRequestLoading) {
                return _buildShimmerList(context);
              } else if (state is ServiceRequestLoaded) {
                final providers = state.providers;
                if (providers.isEmpty) {
                  return const Center(
                    child: Text(
                      'لا يوجد مزودون قريبون',
                      style: TextStyle(fontFamily: 'Tajawal', fontSize: 16),
                    ),
                  );
                }

                return AnimationLimiter(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: providers.length,
                    itemBuilder: (context, index) {
                      final provider = providers[index];
                      final isExpanded = _expandedIndex == index;

                      return AnimationConfiguration.staggeredList(
                        position: index,
                        duration: const Duration(milliseconds: 200), // تقليل مدة الرسوم المتحركة
                        child: FadeInUp(
                          child: ZoomIn(
                            duration: const Duration(milliseconds: 150), // تقليل مدة الرسوم المتحركة
                            child: Card(
                              elevation: isExpanded ? 8 : 4,
                              margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 0),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                curve: Curves.easeInOut,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      Theme.of(context).colorScheme.primary.withOpacity(0.1),
                                      Theme.of(context).colorScheme.surface,
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(isExpanded ? 0.2 : 0.1),
                                      blurRadius: isExpanded ? 15 : 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(20),
                                  onTap: () {
                                    setState(() {
                                      _expandedIndex = isExpanded ? null : index;
                                    });
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.center,
                                      children: [
                                        Row(
                                          crossAxisAlignment: CrossAxisAlignment.center,
                                          children: [
                                            Hero(
                                              tag: 'provider_avatar_${provider.id}',
                                              child: CachedNetworkImage(
                                                imageUrl: provider.imageUrl ?? '',
                                                width: 50, // تحديد حجم الصورة
                                                height: 50,
                                                placeholder: (context, url) => const CircularProgressIndicator(),
                                                errorWidget: (context, url, error) => const Icon(Icons.person, size: 35),
                                              ),
                                            ),
                                            const SizedBox(width: 16),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    provider.name ?? 'بدون اسم',
                                                    style: TextStyle(
                                                      fontFamily: 'Tajawal',
                                                      fontSize: isExpanded ? 22 : 18,
                                                      fontWeight: FontWeight.bold,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 6),
                                                  Text(
                                                    provider.serviceName,
                                                    style: TextStyle(
                                                      fontFamily: 'Tajawal',
                                                      fontSize: isExpanded ? 18 : 16,
                                                      color: Theme.of(context).colorScheme.primary,
                                                      fontWeight: FontWeight.w600,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 6),
                                                  Row(
                                                    children: [
                                                      Icon(
                                                        Icons.location_pin,
                                                        size: 16,
                                                        color: Theme.of(context).colorScheme.secondary,
                                                      ),
                                                      const SizedBox(width: 4),
                                                      Text(
                                                        '${provider.distance.toStringAsFixed(1)} كم',
                                                        style: TextStyle(
                                                          fontFamily: 'Tajawal',
                                                          fontSize: 14,
                                                          color: Theme.of(context).colorScheme.onSurface,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                        if (isExpanded) ...[
                                          const SizedBox(height: 16),
                                          Text(
                                            'البريد الإلكتروني: ${provider.email ?? 'غير متوفر'}',
                                            style: const TextStyle(
                                              fontFamily: 'Tajawal',
                                              fontSize: 16,
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            'رقم الهاتف: ${provider.phone ?? 'غير متوفر'}',
                                            style: const TextStyle(
                                              fontFamily: 'Tajawal',
                                              fontSize: 16,
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            'نوع الخدمة: ${provider.serviceType}',
                                            style: const TextStyle(
                                              fontFamily: 'Tajawal',
                                              fontSize: 16,
                                            ),
                                          ),
                                          const SizedBox(height: 16),
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.end,
                                            children: [
                                              ElevatedButton.icon(
                                                icon: const Icon(Icons.chat, size: 18, color: Colors.white),
                                                label: const Text(
                                                  'محادثة',
                                                  style: TextStyle(
                                                    fontFamily: 'Tajawal',
                                                    color: Colors.white,
                                                  ),
                                                ),
                                                onPressed: () => _startChat(context, provider),
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor: Theme.of(context).colorScheme.primary,
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius: BorderRadius.circular(12),
                                                  ),
                                                  padding: const EdgeInsets.symmetric(
                                                    horizontal: 16,
                                                    vertical: 10,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              ElevatedButton.icon(
                                                icon: const Icon(Icons.phone, size: 18, color: Colors.white),
                                                label: const Text(
                                                  'اتصال',
                                                  style: TextStyle(
                                                    fontFamily: 'Tajawal',
                                                    color: Colors.white,
                                                  ),
                                                ),
                                                onPressed: provider.phone != null
                                                    ? () {
                                                  _showSnackBar(context, 'الاتصال بـ ${provider.phone}');
                                                }
                                                    : null,
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor: Theme.of(context).colorScheme.secondary,
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius: BorderRadius.circular(12),
                                                  ),
                                                  padding: const EdgeInsets.symmetric(
                                                    horizontal: 16,
                                                    vertical: 10,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                );
              } else if (state is ServiceRequestError) {
                return _buildErrorState(context, state.message);
              }
              return const SizedBox();
            },
          ),
        ),
      ),
    );
  }

  Widget _buildShimmerList(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: AnimationLimiter(
        child: ListView.builder(
          itemCount: 5,
          itemBuilder: (context, index) {
            return AnimationConfiguration.staggeredList(
              position: index,
              duration: const Duration(milliseconds: 200),
              child: FadeInUp(
                child: Shimmer.fromColors(
                  baseColor: Colors.grey[300]!,
                  highlightColor: Colors.grey[100]!,
                  child: Card(
                    elevation: 4,
                    margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 0),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    child: Container(
                      height: 120,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'خطأ: $message',
            style: const TextStyle(fontFamily: 'Tajawal', fontSize: 16),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => context.read<ServiceRequestCubit>().fetchNearbyProviders(
              latitude: widget.latitude,
              longitude: widget.longitude,
              serviceId: widget.serviceId,
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.primary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text(
              'إعادة المحاولة',
              style: TextStyle(fontFamily: 'Tajawal', color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
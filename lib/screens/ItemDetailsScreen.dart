import 'package:ciaosyria/widgets/CustomAppBar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:get_it/get_it.dart';
import 'package:url_launcher/url_launcher.dart';
import '../Features/car/cubit/CarCubit.dart';
import '../Features/car/cubit/CarState.dart';
import '../Features/car/models/CarModel.dart';
import '../Features/online_store/cubit/StoreCubit.dart';
import '../Features/online_store/cubit/StoreState.dart';
import '../Features/online_store/models/StoreProductModel.dart';
import '../api_services/provider_api_service.dart';
import 'dart:developer' as developer; // For logging

class ItemDetailsScreen extends StatefulWidget {
  final int serviceId;
  final int itemId;
  final String itemType;

  const ItemDetailsScreen({
    Key? key,
    required this.serviceId,
    required this.itemId,
    required this.itemType,
  }) : super(key: key);

  @override
  State<ItemDetailsScreen> createState() => _ItemDetailsScreenState();
}

class _ItemDetailsScreenState extends State<ItemDetailsScreen> {
  CarModel? carDetails;
  ProductModel? productDetails;
  Map<String, dynamic>? providerDetails;

  @override
  void initState() {
    super.initState();
    _fetchItemDetails();
  }

  Future<void> _fetchItemDetails() async {
    developer.log('Fetching item details for ${widget.itemType} ID: ${widget.itemId}', name: 'ItemDetailsScreen');
    if (widget.itemType == 'car') {
      context.read<CarCubit>().fetchCarDetails(widget.itemId);
    } else {
      context.read<ProductCubit>().fetchProductDetails(widget.itemId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accentColor = Colors.blueAccent;

    return Scaffold(
      appBar: CustomAppBar(
        title: widget.itemType == 'car' ? 'تفاصيل السيارة' : 'تفاصيل المنتج',
        actions: [],
      ),
      body: BlocListener<CarCubit, CarState>(
        listener: (context, state) {
          if (state is CarDetailsLoaded && widget.itemType == 'car') {
            setState(() {
              carDetails = state.carDetails;
              productDetails = null;
              providerDetails = carDetails!.providerDetails?['user'] ?? {};            });
            developer.log('Car provider details set: ${providerDetails.toString()}', name: 'ItemDetailsScreen');
          } else if (state is CarError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('خطأ: ${state.message}')),
            );
          }
        },
        child: BlocListener<ProductCubit, ProductState>(
          listener: (context, state) {
            if (state is ProductDetailsLoaded && widget.itemType == 'product') {
              setState(() {
                productDetails = state.productDetails;
                carDetails = null;
                providerDetails = productDetails!.provider?['user'] ?? {}; // Extract user from provider
              });
              developer.log('Product provider details set: ${providerDetails.toString()}', name: 'ItemDetailsScreen');
            } else if (state is ProductError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('خطأ: ${state.message}')),
              );
            }
          },
          child: carDetails == null && productDetails == null
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
            padding: EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image Carousel or Single Image
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16.r),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 8.r,
                        offset: Offset(0, 4.h),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16.r),
                    child: widget.itemType == 'car'
                        ? carDetails!.image != null
                        ? Image.network(
                      carDetails!.image!,
                      height: 200.h,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          Icon(Icons.broken_image, size: 100.sp),
                    )
                        : Icon(Icons.image_not_supported, size: 100.sp)
                        : (productDetails!.images?.isNotEmpty ?? false)
                        ? CarouselSlider(
                      options: CarouselOptions(
                        height: 200.h,
                        autoPlay: true,
                        enlargeCenterPage: true,
                        aspectRatio: 16 / 9,
                        viewportFraction: 1.0,
                      ),
                      items: productDetails!.images!.map((image) {
                        return Image.network(
                          image,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          errorBuilder: (context, error, stackTrace) =>
                              Icon(Icons.broken_image, size: 100.sp),
                        );
                      }).toList(),
                    )
                        : Icon(Icons.image_not_supported, size: 100.sp),
                  ),
                ),
                SizedBox(height: 16.h),
                // Item Title
                Text(
                  widget.itemType == 'car'
                      ? '${carDetails!.brand} ${carDetails!.model}'
                      : productDetails!.name,
                  style: TextStyle(
                    fontSize: 24.sp,
                    fontWeight: FontWeight.bold,
                    color: theme.textTheme.titleLarge!.color,
                  ),
                ),
                SizedBox(height: 12.h),
                // Stats Row
                Row(
                  children: [
                    _buildStatCard(
                      widget.itemType == 'car' ? 'السعر' : 'السعر',
                      widget.itemType == 'car'
                          ? '${carDetails!.pricePerHour} ريال/ساعة'
                          : '${productDetails!.displayPrice} ريال',
                      theme,
                      accentColor,
                    ),
                    if (widget.itemType == 'car')
                      _buildStatCard(
                        'اللون',
                        carDetails!.color,
                        theme,
                        accentColor,
                      ),
                    if (widget.itemType == 'product')
                      _buildStatCard(
                        'المخزون',
                        productDetails!.stock.toString(),
                        theme,
                        accentColor,
                      ),
                  ],
                ),
                SizedBox(height: 16.h),
                // Description or Additional Info
                Text(
                  widget.itemType == 'car' ? 'الوصف' : 'الوصف',
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  widget.itemType == 'car'
                      ? 'سيارة ${carDetails!.brand} ${carDetails!.model} توفر أداءً ممتازًا وراحة عالية.'
                      : productDetails!.description,
                  style: TextStyle(fontSize: 16.sp, height: 1.5),
                ),
                if (widget.itemType == 'car' && carDetails!.availableSlots != null)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 16.h),
                      Text(
                        'الفترات المتاحة',
                        style: TextStyle(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 8.h),
                      ...carDetails!.availableSlots!.map<Widget>(
                            (slot) => Padding(
                          padding: EdgeInsets.symmetric(vertical: 4.h),
                          child: Text(
                            '${slot['start_time']} - ${slot['end_time']}',
                            style: TextStyle(fontSize: 14.sp),
                          ),
                        ),
                      ),
                    ],
                  ),
                SizedBox(height: 16.h),
                // Provider Info
                Text(
                  'معلومات المزود',
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8.h),
                providerDetails == null
                    ? const Center(child: CircularProgressIndicator())
                    : providerDetails!.isEmpty
                    ? const Center(
                  child: Text(
                    'لا توجد معلومات عن المزود',
                    style: TextStyle(fontFamily: 'Tajawal', fontSize: 16),
                  ),
                )
                    : Container(
                  padding: EdgeInsets.all(12.w),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16.r),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        accentColor.withOpacity(0.05),
                        accentColor.withOpacity(0.15),
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: accentColor.withOpacity(0.1),
                        blurRadius: 6.r,
                        offset: Offset(0, 2.h),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'الاسم: ${providerDetails!['name'] ?? 'غير متوفر'}',
                        style: TextStyle(fontSize: 16.sp),
                      ),
                      Text(
                        'الهاتف: ${providerDetails!['phone'] ?? 'غير متوفر'}',
                        style: TextStyle(fontSize: 16.sp),
                      ),
                      Text(
                        'البريد الإلكتروني: ${providerDetails!['email'] ?? 'غير متوفر'}',
                        style: TextStyle(fontSize: 16.sp),
                      ),
                      SizedBox(height: 12.h),
                      if (providerDetails!['phone'] != null &&
                          providerDetails!['phone'].isNotEmpty)
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () async {
                              final url = 'tel:${providerDetails!['phone']}';
                              if (await canLaunchUrl(Uri.parse(url))) {
                                await launchUrl(Uri.parse(url));
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('تعذر إجراء المكالمة')),
                                );
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              padding: EdgeInsets.symmetric(vertical: 12.h),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              backgroundColor: accentColor,
                            ),
                            child: Text(
                              'الاتصال بالمزود',
                              style: TextStyle(
                                fontSize: 16.sp,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, ThemeData theme, Color accentColor) {
    return Expanded(
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 6.w),
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16.r),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              accentColor.withOpacity(0.1),
              accentColor.withOpacity(0.3),
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: accentColor.withOpacity(0.2),
              blurRadius: 6.r,
              offset: Offset(0, 2.h),
            ),
          ],
        ),
        child: Column(
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 13.sp,
                color: theme.textTheme.bodyMedium!.color,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 6.h),
            Text(
              value,
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.bold,
                color: accentColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:animate_do/animate_do.dart';
import 'package:shimmer/shimmer.dart';
import '../Features/car/cubit/CarCubit.dart';
import '../Features/car/cubit/CarState.dart';
import '../Features/online_store/cubit/StoreCubit.dart';
import '../Features/online_store/cubit/StoreState.dart';
import '../widgets/CustomAppBar.dart';
import 'ItemDetailsScreen.dart';
import 'dart:developer' as developer;

class AvailableItemsScreen extends StatefulWidget {
  final int serviceId;
  final String serviceName;

  const AvailableItemsScreen({
    Key? key,
    required this.serviceId,
    required this.serviceName,
  }) : super(key: key);

  @override
  State<AvailableItemsScreen> createState() => _AvailableItemsScreenState();
}

class _AvailableItemsScreenState extends State<AvailableItemsScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Load data when the screen is first initialized
    _loadData();
    developer.log('initState called for serviceId: ${widget.serviceId}', name: 'AvailableItemsScreen');
  }

  void _loadData() {
    developer.log('Loading data for serviceId: ${widget.serviceId}', name: 'AvailableItemsScreen');
    if (widget.serviceId == 4 || widget.serviceId == 3) {
      final carCubit = context.read<CarCubit>();
      if (carCubit != null) {
        carCubit.loadCars();
      } else {
        developer.log('Error: CarCubit not found in widget tree', name: 'AvailableItemsScreen');
      }
    } else if (widget.serviceId == 2 || widget.serviceId == 6) {
      final productCubit = context.read<ProductCubit>();
      if (productCubit != null) {
        productCubit.loadProducts();
      } else {
        developer.log('Error: ProductCubit not found in widget tree', name: 'AvailableItemsScreen');
      }
    } else {
      developer.log('Invalid serviceId: ${widget.serviceId}', name: 'AvailableItemsScreen');
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    developer.log('Disposing AvailableItemsScreen', name: 'AvailableItemsScreen');
    super.dispose();
  }

  List<dynamic> _applySearchFilter(List<dynamic> items) {
    if (_searchController.text.isEmpty) return items;
    final query = _searchController.text.toLowerCase();
    return items.where((item) {
      final title = (widget.serviceId == 4 || widget.serviceId == 3)
          ? '${item.brand} ${item.model}'.toLowerCase()
          : item.name.toLowerCase();
      return title.contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: widget.serviceName,
        actions: [],
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: RefreshIndicator(
          onRefresh: () async {
            developer.log('Refresh triggered for serviceId: ${widget.serviceId}', name: 'AvailableItemsScreen');
            _loadData();
          },
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'بحث ...',
                    hintStyle: const TextStyle(fontFamily: 'Tajawal'),
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    filled: true,
                    fillColor: Theme.of(context).colorScheme.surface,
                  ),
                  onChanged: (value) {
                    setState(() {});
                    developer.log('Search query changed: $value', name: 'AvailableItemsScreen');
                  },
                ),
              ),
              Expanded(
                child: (widget.serviceId == 4 || widget.serviceId == 3)
                    ? BlocBuilder<CarCubit, CarState>(
                  builder: (context, state) {
                    developer.log('CarCubit state: ${state.runtimeType}', name: 'AvailableItemsScreen');
                    if (state is CarLoading) {
                      return _buildShimmerGrid();
                    } else if (state is CarLoaded) {
                      final filteredCars = _applySearchFilter(state.cars);
                      return _buildStaggeredGrid(context, filteredCars, 'car');
                    } else if (state is CarError) {
                      return _buildErrorState(context, state.message);
                    } else if (state is CarDetailsLoaded) {
                      // Handle CarDetailsLoaded by reloading cars
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        _loadData();
                      });
                      return const Center(child: CircularProgressIndicator());
                    }
                    return const Center(
                      child: Text(
                        'لا توجد سيارات متاحة',
                        style: TextStyle(fontFamily: 'Tajawal'),
                      ),
                    );
                  },
                )
                    : (widget.serviceId == 2 || widget.serviceId == 6)
                    ? BlocBuilder<ProductCubit, ProductState>(
                  builder: (context, state) {
                    developer.log('ProductCubit state: ${state.runtimeType}', name: 'AvailableItemsScreen');
                    if (state is ProductLoading) {
                      return _buildShimmerGrid();
                    } else if (state is ProductLoaded) {
                      final filteredProducts = _applySearchFilter(state.products);
                      return _buildStaggeredGrid(context, filteredProducts, 'product');
                    } else if (state is ProductError) {
                      return _buildErrorState(context, state.message);
                    } else if (state is ProductDetailsLoaded) {
                      // Handle ProductDetailsLoaded by reloading products
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        _loadData();
                      });
                      return const Center(child: CircularProgressIndicator());
                    }
                    return const Center(
                      child: Text(
                        'لا توجد منتجات متاحة',
                        style: TextStyle(fontFamily: 'Tajawal'),
                      ),
                    );
                  },
                )
                    : const Center(
                  child: Text(
                    'معرف الخدمة غير صالح',
                    style: TextStyle(fontFamily: 'Tajawal'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildShimmerGrid() {
    return StaggeredGrid.count(
      crossAxisCount: 2,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      children: List.generate(6, (index) => _buildShimmerCard()),
    );
  }

  Widget _buildShimmerCard() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        height: 220,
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
            onPressed: () {
              developer.log('Retry button pressed for serviceId: ${widget.serviceId}', name: 'AvailableItemsScreen');
              _loadData();
            },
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

  Widget _buildStaggeredGrid(BuildContext context, List<dynamic> items, String itemType) {
    developer.log('Building staggered grid with ${items.length} $itemType items', name: 'AvailableItemsScreen');
    return StaggeredGrid.count(
      crossAxisCount: 2,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      children: items.asMap().entries.map((entry) {
        final index = entry.key;
        final item = entry.value;

        final imageUrl = itemType == 'car'
            ? item.image
            : (item.images?.isNotEmpty ?? false ? item.images!.first : null);

        final title = itemType == 'car'
            ? '${item.brand} ${item.model}'
            : item.name;

        final price = itemType == 'car'
            ? '${item.pricePerHour} ريال/ساعة'
            : '${item.displayPrice} ريال';

        return FadeInUp(
          delay: Duration(milliseconds: index * 100),
          child: InkWell(
            onTap: () {
              developer.log('Navigating to ItemDetailsScreen for $itemType ID: ${item.id}', name: 'AvailableItemsScreen');
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ItemDetailsScreen(
                    serviceId: widget.serviceId,
                    itemId: item.id,
                    itemType: itemType,
                  ),
                ),
              ).then((_) {
                // Reload data when returning from ItemDetailsScreen
                developer.log('Returned from ItemDetailsScreen, reloading data', name: 'AvailableItemsScreen');
                _loadData();
              });
            },
            borderRadius: BorderRadius.circular(16),
            child: Hero(
              tag: 'item_${item.id}_$itemType',
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                  color: Theme.of(context).colorScheme.surface,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                      child: Stack(
                        children: [
                          imageUrl != null
                              ? Image.network(
                            imageUrl,
                            height: 160,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              developer.log('Image load error for $itemType ID: ${item.id}: $error', name: 'AvailableItemsScreen');
                              return Container(
                                height: 160,
                                color: Colors.grey[200],
                                child: const Center(child: Icon(Icons.broken_image, size: 40)),
                              );
                            },
                          )
                              : Container(
                            height: 160,
                            color: Colors.grey[200],
                            child: const Center(child: Icon(Icons.image_not_supported, size: 40)),
                          ),
                          Positioned(
                            bottom: 0,
                            left: 0,
                            right: 0,
                            child: Container(
                              height: 50,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.black.withOpacity(0.5),
                                    Colors.transparent,
                                  ],
                                  begin: Alignment.bottomCenter,
                                  end: Alignment.topCenter,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Tajawal',
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            price,
                            style: TextStyle(
                              fontSize: 14,
                              color: Theme.of(context).colorScheme.secondary,
                              fontFamily: 'Tajawal',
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
      }).toList(),
    );
  }
}
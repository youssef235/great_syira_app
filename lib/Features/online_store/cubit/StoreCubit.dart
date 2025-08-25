import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/StoreProductModel.dart';
import '../services/StoreApiService.dart';
import 'StoreState.dart';



import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/StoreProductModel.dart';
import '../services/StoreApiService.dart';
import 'StoreState.dart';
import 'dart:developer' as developer; // For logging

class ProductCubit extends Cubit<ProductState> {
  final ProductApiService productService;

  ProductCubit(this.productService) : super(ProductInitial());

  Future<void> loadProducts() async {
    developer.log('Starting loadProducts', name: 'ProductCubit');
    emit(ProductLoading());
    try {
      final products = await productService.getProducts();
      developer.log('Loaded ${products.length} products', name: 'ProductCubit');
      emit(ProductLoaded(products));
    } catch (e, stackTrace) {
      developer.log('Error loading products: $e', name: 'ProductCubit', error: e, stackTrace: stackTrace);
      emit(ProductError(e.toString()));
    }
  }

  Future<void> addProduct(ProductModel product, {File? image}) async {
    developer.log('Adding product', name: 'ProductCubit');
    emit(ProductLoading());
    try {
      // الخطوة 1: إنشاء المنتج
      final createdProduct = await productService.createProduct(product);
      developer.log('Product added successfully with ID: ${createdProduct.id}', name: 'ProductCubit');

      // الخطوة 2: رفع الصورة إذا كانت موجودة
      if (image != null) {
        developer.log('Uploading image for product ID: ${createdProduct.id}', name: 'ProductCubit');
        await productService.uploadProductImage(createdProduct.id, image);
        developer.log('Image uploaded successfully', name: 'ProductCubit');
      }

      // الخطوة 3: تحديث قائمة المنتجات
      await loadProducts();
    } catch (e, stackTrace) {
      developer.log('Error adding product or uploading image: $e', name: 'ProductCubit', error: e, stackTrace: stackTrace);
      emit(ProductError('فشل في إضافة المنتج أو رفع الصورة: $e'));
    }
  }

  Future<void> updateProduct(int id, ProductModel product) async {
    developer.log('Updating product ID: $id', name: 'ProductCubit');
    emit(ProductLoading());
    try {
      await productService.updateProduct(id, product);
      await loadProducts(); // Refresh list
      developer.log('Product updated successfully', name: 'ProductCubit');
    } catch (e, stackTrace) {
      developer.log('Error updating product: $e', name: 'ProductCubit', error: e, stackTrace: stackTrace);
      emit(ProductError(e.toString()));
    }
  }

  Future<void> deleteProduct(int id) async {
    developer.log('Deleting product ID: $id', name: 'ProductCubit');
    emit(ProductLoading());
    try {
      await productService.deleteProduct(id);
      await loadProducts(); // Refresh list
      developer.log('Product deleted successfully', name: 'ProductCubit');
    } catch (e, stackTrace) {
      developer.log('Error deleting product: $e', name: 'ProductCubit', error: e, stackTrace: stackTrace);
      emit(ProductError(e.toString()));
    }
  }

  Future<void> fetchProductDetails(int productId) async {
    developer.log('Fetching product details for ID: $productId', name: 'ProductCubit');
    emit(ProductLoading());
    try {
      final productDetails = await productService.getProductDetails(productId);
      developer.log('Product details loaded successfully', name: 'ProductCubit');
      emit(ProductDetailsLoaded(productDetails));
    } catch (e, stackTrace) {
      developer.log('Error fetching product details: $e', name: 'ProductCubit', error: e, stackTrace: stackTrace);
      emit(ProductError(e.toString()));
    }
  }
}
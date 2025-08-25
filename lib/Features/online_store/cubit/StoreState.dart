import '../models/StoreProductModel.dart';

abstract class ProductState {}

class ProductInitial extends ProductState {}

class ProductLoading extends ProductState {}

class ProductLoaded extends ProductState {
  final List<ProductModel> products;

  ProductLoaded(this.products);
}

class ProductDetailsLoaded extends ProductState {
  final ProductModel productDetails;

  ProductDetailsLoaded(this.productDetails);
}

class ProductError extends ProductState {
  final String message;

  ProductError(this.message);
}
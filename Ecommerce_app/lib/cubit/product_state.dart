part of 'product_cubit.dart';

abstract class ProductState {}

class ProductInitial extends ProductState {}

class ProductLoading extends ProductState {}

class ProductLoaded extends ProductState {
  final List<ProductModel> products;

  ProductLoaded(this.products);
}

class ProductSuccess extends ProductState {}

class ProductError extends ProductState {
  final String message;

  ProductError({required this.message});
}

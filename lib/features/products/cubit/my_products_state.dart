import 'package:souqna/features/products/data/models/product_model.dart';

sealed class MyProductsState {}

//class MyProductsInitial extends MyProductsState {}

class MyProductsLoading extends MyProductsState {}

class MyProductsLoaded extends MyProductsState {
  final List<ProductModel> products;
  MyProductsLoaded({required this.products});
}

class MyProductsEmpty extends MyProductsState {}

class MyProductsError extends MyProductsState {
  final String message;
  MyProductsError({required this.message});
}

class MyProductsDeleteFailed extends MyProductsLoaded {
  final String message;
  MyProductsDeleteFailed({required super.products, required this.message});
}

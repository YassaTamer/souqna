import 'package:bloc/bloc.dart';
import 'package:souqna/features/products/cubit/my_products_state.dart';
import 'package:souqna/features/products/data/repositories/product_repository.dart';

class MyProductsCubit extends Cubit<MyProductsState> {
  final ProductRepository _repo;
  MyProductsCubit(this._repo) : super(MyProductsLoading());
  Future<void> fetchMyProducts() async {
    emit(MyProductsLoading());
    try {
      final products = await _repo.getMyProducts();
      if (products.isEmpty) {
        emit(MyProductsEmpty());
      } else {
        emit(MyProductsLoaded(products: products));
      }
    } catch (e) {
      emit(MyProductsError(message: e.toString()));
    }
  }

  Future<void> deleteProduct(String id) async {
    try {
      await _repo.deleteProduct(id);
      final currentState = state;
      if (currentState is MyProductsLoaded) {
        final updatedProduct = currentState.products
            .where((product) => product.id != id)
            .toList();
        if (updatedProduct.isEmpty) {
          emit(MyProductsEmpty());
        } else {
          emit(MyProductsLoaded(products: updatedProduct));
        }
      }
    } catch (e) {
      final currentState = state;
      if (currentState is MyProductsLoaded) {
        emit(
          MyProductsDeleteFailed(
            products: currentState.products,
            message: 'Can not delete the product',
          ),
        );
      }
    }
  }
}

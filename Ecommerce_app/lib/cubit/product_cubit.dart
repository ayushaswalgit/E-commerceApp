import 'package:bloc/bloc.dart';
import 'package:ecommerce_app/models/product_model.dart';
import 'package:ecommerce_app/services/firestore_api.dart';

part 'product_state.dart';

class ProductCubit extends Cubit<ProductState> {
  ProductCubit() : super(ProductInitial());

  Future<void> addProduct(ProductModel product) async {
    emit(ProductLoading());
    try {
      await FirestoreApi.addProduct(product);

      emit(ProductSuccess());
    } catch (e) {
      emit(ProductError(message: e.toString()));
    }
  }

  Future<void> fetchProduct(String sellerId) async {
    print(" fetchProduct called with $sellerId");
    try {
      emit(ProductLoading());

      final products = await FirestoreApi.fetchProducts(sellerId);
      print(" Products fetched: ${products.length}");

      emit(ProductLoaded(products));
    } catch (e) {
      print(" Error in fetchProduct: $e");
      emit(ProductError(message: e.toString()));
    }
  }

  Future<void> fetchAllProducts() async {
    try {
      emit(ProductLoading());

      final products = await FirestoreApi.fetchAllProducts();
      emit(ProductLoaded(products));
    } catch (e) {
      emit(ProductError(message: e.toString()));
    }
  }
}

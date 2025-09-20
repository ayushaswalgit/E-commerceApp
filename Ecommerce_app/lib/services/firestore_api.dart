import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ecommerce_app/models/cart_model.dart';
import 'package:ecommerce_app/models/order_model.dart';
import 'package:ecommerce_app/models/product_model.dart';
import 'package:ecommerce_app/models/user_model.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../constants/enums/order_status_enum.dart';
import '../constants/string_manager.dart';

class FirestoreApi {
  static final users = FirebaseFirestore.instance.collection('users');

  static final _product = FirebaseFirestore.instance.collection('products');
  static final _cart = FirebaseFirestore.instance.collection('cart');
  static final _order = FirebaseFirestore.instance.collection('order');

  static final analytics = FirebaseAnalytics.instance;

  static final _user = FirebaseAuth.instance.currentUser?.uid;

  static String? getUserId() {
    if (_user != null) {
      return _user;
    }
  }

  static Future<void> logout() async {
    await FirebaseAuth.instance.signOut();
  }

  static Future<void> addcart(CartModel cart) async {
    try {
      await _cart.doc().set(cart.toMap());
    } catch (e) {
      throw Exception("Failed to add Cart: $e");
    }
  }

  static Future<void> addOrders(List<CartModel> items) async {
    try {
      final total = items.fold<double>(
        0,
        (sum, item) => sum + (item.product.price * item.quantity),
      );
      final order = OrderModel(
        id: '',
        userId: FirestoreApi.getUserId()!,
        items: items,
        totalPrice: total,
        createdAt: DateTime.now(),
        status: OrderStatus.Pending,
      );

      await _order.doc().set(order.toMap());
      print(" ${order.toMap()}");
    } catch (e) {
      print(" Firestore addOrders error: $e");
      throw Exception("Failed to addOrders: $e");
    }
  }

  static Future<List<OrderModel>> fetchOrder(String userId) async {
    try {
      final order = await _order.where('userId', isEqualTo: userId).get();
      if (order.docs.isNotEmpty) {
        print('empty tho nhi hai bhai ');
        final orderList =
            order.docs
                .map((order) => OrderModel.fromMap(order.data(), order.id))
                .toList();

        print('ye hai list ${orderList}');
        return orderList;
      }
      print('empty hai yr ');
      return [];
    } catch (e) {
      print('error was $e');

      return [];
    }
  }

  static Future<List<CartModel>> fetchCart(String userId) async {
    try {
      final cartUser =
          await _cart.where(StringManager.Userid, isEqualTo: userId).get();

      if (cartUser.docs.isNotEmpty) {
        final cartItems =
            cartUser.docs
                .map((doc) => CartModel.fromMap(doc.data(), doc.id))
                .toList();
        return cartItems;
      } else {
        return [];
      }
    } catch (e) {
      print('error was $e');

      return [];
    }
  }

  static Future<List<CartModel>> getCartItems(userId) async {
    final snapshot = await _cart.where('userId', isEqualTo: userId).get();
    return snapshot.docs
        .map((doc) => CartModel.fromMap(doc.data(), doc.id))
        .toList();
  }

  static Future<void> removeFromCart(cartId) async {
    try {
      print("Deleting cartId: ${(cartId)}");
      await _cart.doc(cartId).delete();
    } catch (e) {
      throw Exception("Failed to remove from cart: $e");
    }
  }

  static Future<void> clearCart(userId) async {
    final snapshot = await _cart.where('userId', isEqualTo: userId).get();

    for (var doc in snapshot.docs) {
      await doc.reference.delete();
    }
  }

  static Future<void> userRagister(
    UserCredential userCread,
    selectedRole,
  ) async {
    try {
      final user = userCread.user;
      if (user != null) {
        final userModel = UserModel(
          uid: user.uid,
          role: selectedRole!,
          email: user.email ?? "",
          createdAt: DateTime.now(),
        );

        await users.doc(user.uid).set(userModel.toMap());
        await analytics.logEvent(
          name: 'user_registered',
          parameters: {
            'uid': user.uid,
            'role': selectedRole,
            'email': user.email,
          },
        );
      }
    } catch (e) {
      throw Exception("Failed to Register: $e");
    }
  }

  static Future<void> addProduct(ProductModel product) async {
    try {
      await _product.doc(product.id).set(product.toMap());
    } catch (e) {
      throw Exception("Failed to add product: $e");
    }
  }

  static Future<List<ProductModel>> fetchProducts(String sellerId) async {
    try {
      final snapshot =
          await _product.where('createdBy', isEqualTo: sellerId).get();
      final products =
          snapshot.docs
              .map((doc) => ProductModel.fromMap(doc.data(), doc.id))
              .toList();

      return products;
    } catch (e) {
      throw Exception("Failed to fetch products: $e");
    }
  }

  static Future<List<ProductModel>> fetchAllProducts() async {
    try {
      final snapshot = await _product.get();

      final products =
          snapshot.docs
              .map((doc) => ProductModel.fromMap(doc.data(), doc.id))
              .toList();
      return products;
    } catch (e) {
      throw Exception("Failed to fetch products: $e");
    }
  }
}

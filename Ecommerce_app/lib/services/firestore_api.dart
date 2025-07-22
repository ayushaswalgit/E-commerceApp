import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ecommerce_app/models/product_model.dart';
import 'package:ecommerce_app/models/user_model.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirestoreApi {
  static final _user = FirebaseFirestore.instance.collection('users');

  static final _product = FirebaseFirestore.instance.collection('products');
  static final  analytics = FirebaseAnalytics.instance;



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

        await _user.doc(user.uid).set(userModel.toMap());
        await analytics.logEvent(name: 'user_registered',parameters: {
        'uid': user.uid,
        'role': selectedRole,
        'email': user.email,

        });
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


  static Future<List<ProductModel>> fetchProducts(String sellerId)async{
    try{

      final snapshot = await _product.where('createdBy', isEqualTo: sellerId ).get();
      final products = snapshot.docs
          .map((doc) => ProductModel.fromMap(doc.data(), doc.id))
          .toList();

      return products;




    }catch(e){ throw Exception("Failed to fetch products: $e");


    }


  }


}

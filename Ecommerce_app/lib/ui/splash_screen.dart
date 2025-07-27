import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ecommerce_app/services/firestore_api.dart';
import 'package:ecommerce_app/ui/buyer_screens/buyer_home_screen.dart';
import 'package:ecommerce_app/ui/register_screen.dart';
import 'package:ecommerce_app/ui/seller_screens/seller_dashboard_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override


  fireEvent()async {


    await FirestoreApi.analytics.logScreenView(screenName: 'Splash_Screen');
  }
  void initState() {
    // TODO: implement initState
    super.initState();
    fireEvent();
    _navgateToNext();
  }

  Future<void> _navgateToNext() async {
    await Future.delayed(Duration(seconds: 3));

    final user = FirebaseAuth.instance.currentUser;

    if (user != null)
      try {
        final doc =
            await FirebaseFirestore.instance
                .collection('user')
                .doc(user.uid)
                .get();
        if (doc.exists && doc.data() != null) {
          final data = doc.data()!;
          final role = doc['role'];
          if (role == 'buyer') {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => BuyerHomeScreen()),
            );
          } else if (role == 'seller') {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => SellerDashboardScreen()),
            );
          } else {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => RegisterScreen()),
            );
          }
        } else {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => RegisterScreen()),
          );
        }
      } catch (e) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => RegisterScreen()),
        );
      }
    else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => RegisterScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(child: Text('Welcome to my E-Commerce App 🛒')),
    );
  }
}

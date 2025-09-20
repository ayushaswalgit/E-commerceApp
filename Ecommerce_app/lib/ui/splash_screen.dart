import 'package:ecommerce_app/services/custom_hive_storage.dart';
import 'package:ecommerce_app/services/firestore_api.dart';
import 'package:ecommerce_app/ui/register_screen.dart';
import 'package:ecommerce_app/ui/widget/app_bottom_bar.dart';
import 'package:flutter/material.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  fireEvent() async {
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

    final user = CustomHiveStorage.getUser();



    if (!mounted) return;


    if (user != null)  {
      try {


        print("null nhi hai ");
      print('User Role: ${user.role}');

      final role = user.role.trim();



      if (role == 'buyer') {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => AppBottomBar(role: 'buyer'),
            ),
          );
        } else if (role == 'seller')  {



          Navigator.pushReplacement(
            context,
          await  MaterialPageRoute(
              builder: (context) => AppBottomBar(role: 'seller'),
            ),
          );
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
    } else {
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

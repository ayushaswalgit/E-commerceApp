import 'package:ecommerce_app/ui/login_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class BuyerHomeScreen extends StatefulWidget {
  const BuyerHomeScreen({super.key});

  @override
  State<BuyerHomeScreen> createState() => _BuyerHomeScreenState();
}

class _BuyerHomeScreenState extends State<BuyerHomeScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;



  @override
  Widget build(BuildContext context) {


    return Scaffold(appBar: AppBar(title: Text('Buyer screen '),
    actions: [

      IconButton(
        onPressed: () {
          _auth.signOut();
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (context)=>LoginScreen()));


    },
      icon: Icon(Icons.logout),
    )



      ],
    ));
  }
}

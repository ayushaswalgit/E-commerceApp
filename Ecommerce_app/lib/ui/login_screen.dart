import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ecommerce_app/models/user_model.dart';
import 'package:ecommerce_app/services/firestore_api.dart';
import 'package:ecommerce_app/ui/buyer_screens/buyer_home_screen.dart';
import 'package:ecommerce_app/ui/register_screen.dart';
import 'package:ecommerce_app/ui/seller_screens/seller_dashboard_screen.dart';
import 'package:ecommerce_app/ui/widget/app_bottom_bar.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final FirebaseAuth auth = FirebaseAuth.instance;
  final _formkey = GlobalKey<FormState>();

  final isVisible = false;

  final emailController = TextEditingController();

  final passwordController = TextEditingController();

  void loginUser() async {


    if (_formkey.currentState!.validate()) {
      try {
        final userCredential = await auth.signInWithEmailAndPassword(
          email: emailController.text,
          password: passwordController.text,
        );

        final user = userCredential.user;

        final uid = user!.uid;

        final finaluser =
            await FirebaseFirestore.instance.collection('users').doc(uid).get();

        final role = finaluser['role'];

        if (user != null) {

          final userDoc =
              await FirebaseFirestore.instance
                  .collection('users')
                  .doc(uid)
                  .get();
          final userData = userDoc.data();

          if (userData != null) {
            final user = UserModel(
              uid: uid,
              role: userData['role'],
              email: userData['email'],
            );

            await FirestoreApi.analytics.logEvent(
              name: 'user_login',
              parameters: {
                'email': emailController.text,
                'role': role,
              },
            );


            final Box = Hive.box<UserModel>('userBox');
            Box.put('currentUser', user);
          }
        }

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Welcome')));

        if (role == 'buyer') {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => AppBottomBar(role:'buyer' ,)),
          );
        } else {


          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => AppBottomBar(role:'seller' ,)),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Login')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Form(
              key: _formkey,
              child: Column(
                children: [
                  TextFormField(
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter email';
                      } else if (!value.contains('@')) {
                        return 'Enter a valid email';
                      } else {
                        return null;
                      }
                    },

                    controller: emailController,
                    decoration: InputDecoration(
                      labelText: 'Email',
                      prefixIcon: Icon(Icons.email),
                    ),
                    keyboardType: TextInputType.emailAddress,
                  ),
                  SizedBox(height: 16),

                  // Password
                  TextFormField(
                    controller: passwordController,
                    decoration: InputDecoration(
                      labelText: 'Password',
                      prefixIcon: Icon(Icons.lock),
                    ),

                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Enter Password ';
                      }
                    },
                    obscureText: true,
                  ),
                ],
              ),
            ),

            SizedBox(height: 24),

            // Login Button
            ElevatedButton(
              onPressed: () {
                loginUser();
              },
              child: Text('Login'),
            ),

            SizedBox(height: 16),

            // Go to Register
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text("Don't have an account?"),
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      (MaterialPageRoute(
                        builder: (context) => RegisterScreen(),
                      )),
                    );
                  },
                  child: Text("Register here"),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

//Don't have an account?

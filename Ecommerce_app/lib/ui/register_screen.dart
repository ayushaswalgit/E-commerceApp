import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ecommerce_app/models/user_model.dart';
import 'package:ecommerce_app/services/firestore_api.dart';
import 'package:ecommerce_app/ui/login_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  
  bool hidePassword= false ;
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final FirebaseAuth auth = FirebaseAuth.instance;
  final _formkey = GlobalKey<FormState>();

  final emailController = TextEditingController();

  final passwordController = TextEditingController();

  String? selectedRole;

  void registerUser() async {
    try {
      if (selectedRole == null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Select your role ')));
        return;
      }

      if (_formkey.currentState!.validate()) {
        UserCredential userCred = await auth.createUserWithEmailAndPassword(
          email: emailController.text,
          password: passwordController.text,
        );

        FirestoreApi.userRagister(userCred, selectedRole,);
      }

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Registration Successful!")));

      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => LoginScreen()),
      );
    } on FirebaseAuthException catch (e) {
      String errorMessage = '';

      if (e.code == 'weak-password') {
        errorMessage = 'Password is too weak.';
      } else if (e.code == 'email-already-in-use') {
        errorMessage = 'Email is already registered.';
      } else if (e.code == 'invalid-email') {
        errorMessage = 'Invalid email format.';
      } else {
        errorMessage = 'Something went wrong: ${e.message}';
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(errorMessage)));
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Register')),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            children: [
              Form(
                key: _formkey,
                child: Column(
                  children: [
                    DropdownButtonFormField<String>(
                      decoration: InputDecoration(
                        labelText: 'Select Your Role',
                        prefixIcon: Icon(Icons.person),
                      ),
                      value: selectedRole,
                      items: [
                        DropdownMenuItem(child: Text('Buyer'), value: 'buyer'),
                        DropdownMenuItem(
                          child: Text('Seller'),
                          value: ' seller',
                        ),
                      ],
                      onChanged: (value) {
                        setState(() {
                          selectedRole = value;
                        });
                      },
                    ),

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
                        suffix: IconButton(onPressed: (){


                         setState(() {
                           hidePassword = !hidePassword;
                         });
                        }, icon: hidePassword?Icon(Icons.visibility_off):Icon(Icons.visibility)
                        )
                        
                        
                      ),

                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Enter Password ';
                        }
                      },
                      obscureText: hidePassword,
                    ),
                  ],
                ),
              ),

              SizedBox(height: 24),

              // Login Button
              ElevatedButton(
                onPressed: () {
                  if (_formkey.currentState!.validate()) {
                    registerUser();
                  }


                },
                child: Text('Register'),
              ),

              SizedBox(height: 16),

              // Go to Register
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("Already have an account?"),
                  TextButton(
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        (MaterialPageRoute(
                          builder: (context) => LoginScreen(),
                        )),
                      );
                    },
                    child: Text("Login"),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

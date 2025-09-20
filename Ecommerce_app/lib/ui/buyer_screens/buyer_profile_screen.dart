import 'dart:io';

import 'package:ecommerce_app/ui/buyer_screens/order_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../services/firestore_api.dart';
import '../edit_profile_screen.dart';
import '../login_screen.dart';
import '../seller_screens/products_screen.dart';

class BuyerProfileScreen extends StatefulWidget {
  const BuyerProfileScreen({super.key});

  @override
  State<BuyerProfileScreen> createState() => _BuyerProfileScreenState();
}

class _BuyerProfileScreenState extends State<BuyerProfileScreen> {
  final user = FirebaseAuth.instance.currentUser;

  File? _profileImage;

  Future<void> _pickimage(ImageSource source) async {
    Navigator.pop(context);
    final _pickedimage = await ImagePicker().pickImage(source: source);

    if (_pickedimage != null) {
      setState(() {
        _profileImage = File(_pickedimage.path);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Your Profile'),
        backgroundColor: Colors.blue,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await FirestoreApi.logout();
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => LoginScreen()),
                    (route) => false,
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Center(
                child: Stack(
                  children: [
                    GestureDetector(
                      onTap: () {
                        showModalBottomSheet(
                          context: context,
                          builder: (context) {
                            return SafeArea(
                              child: Wrap(
                                children: [
                                  ListTile(
                                    leading: Icon(Icons.image),
                                    title: const Text('Pick from gallery'),
                                    onTap: () => _pickimage(ImageSource.gallery),
                                  ),
                                  ListTile(
                                    leading: Icon(Icons.camera_alt),
                                    title: const Text('Take a photo'),
                                    onTap: () => _pickimage(ImageSource.camera),
                                  ),
                                ],
                              ),
                            );
                          },
                        );
                      },
                      child: CircleAvatar(
                        radius: 50,
                        backgroundImage:
                        _profileImage != null
                            ? FileImage(_profileImage!)
                            : AssetImage('assets/default.jpg'),
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: CircleAvatar(
                        radius: 18,
                        backgroundColor: Colors.blue,
                        child: IconButton(
                          icon: const Icon(
                            Icons.edit,
                            size: 16,
                            color: Colors.white,
                          ),
                          onPressed: () {
                            // Edit profile picture
                          },
                        ),
                      ),
                    ),
        
                    if (_profileImage != null)
                      Positioned(
                        top: 0,
                        right: 0,
                        child: CircleAvatar(
                          radius: 18,
                          backgroundColor: Colors.orange,
                          child: IconButton(
                            icon: const Icon(
                              Icons.close,
                              size: 16,
                              color: Colors.white,
                            ),
                            onPressed: () {
                              setState(() {
                                _profileImage = null;
                              });
                            },
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              SizedBox(height: 20),
        
              Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      _buildProfileRow('Name', user?.displayName ?? 'Seller'),
                      const Divider(),
                      _buildProfileRow(
                        'Email',
                        user?.email ?? 'example@gmail.com',
                      ),
                      const Divider(),
                      _buildProfileRow('Phone', user?.phoneNumber ?? 'Not Added'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
        
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder:
                          (context) => EditProfileScreen(
                        currentName: user?.displayName ?? '',
                        currentEmail: user?.email ?? '',
                        currentPhone: user?.phoneNumber ?? '',
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.edit),
                label: const Text('Edit Profile'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  minimumSize: const Size(double.infinity, 48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
        
              SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => OrderScreen()),
                  );
                },
                icon: const Icon(Icons.add_business_outlined),
                label: const Text('Yours Orders'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  minimumSize: const Size(double.infinity, 48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
             /* SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.book_outlined),
                label: const Text('Yours Orders'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  minimumSize: const Size(double.infinity, 48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),*/
              SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        Text(value, style: const TextStyle(color: Colors.black54)),
      ],
    );
  }
}

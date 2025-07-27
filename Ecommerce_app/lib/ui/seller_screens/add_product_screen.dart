import 'dart:io';

import 'package:ecommerce_app/cubit/product_cubit.dart';
import 'package:ecommerce_app/models/product_model.dart';
import 'package:ecommerce_app/services/supabase_api.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart' show BlocConsumer, ReadContext;
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final FirebaseAuth auth = FirebaseAuth.instance;
  final TextEditingController nameController = TextEditingController();
  final TextEditingController descController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  final TextEditingController stockController = TextEditingController();
  String selectedCategory = 'Electronics';
  File? _selectedImage;

  final List<String> categories = [
    'Electronics',
    'Clothing',
    'Books',
    'Footwear',
    'Home',
    'others',
  ];

  Future<void> _pickImage(ImageSource source) async {
    Navigator.pop(context);

    final _pickedfile = await ImagePicker().pickImage(source: source);

    if (_pickedfile != null) {
      setState(() {
        _selectedImage = File(_pickedfile.path);
      });
    }
  }

  Future<void> _submitProduct() async {
    final name = nameController.text.trim();
    final desc = descController.text.trim();
    final price = int.tryParse(priceController.text.trim()) ?? 0;
    final stock = int.tryParse(stockController.text.trim()) ?? 0;

    if (name.isEmpty || desc.isEmpty || price <= 0 || stock <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all fields properly")),
      );
      return;
    }

    String? imageUrl;
    if (_selectedImage != null) {
      imageUrl = await SupabaseApi.uploadImageToSupabase(_selectedImage!, name);
    } else {
      imageUrl =
          'https://unsplash.com/photos/a-purple-plastic-container-sitting-on-top-of-a-cell-phone-pP6UTt8CHGE';
    }

    final product = ProductModel(
      id: Uuid().v4(),
      name: name,
      description: desc,
      price: price,
      stock: stock,
      category: selectedCategory,
      createdBy: auth.currentUser?.uid ?? '',
      images: [imageUrl!],
      isFeatured: false,
      timestamp: DateTime.now(),
    );

    context.read<ProductCubit>().addProduct(product);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProductCubit , ProductState>(
      listener: (context, state) {
        if (state is ProductSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Product added successfully!')),
          );

          Navigator.pop(context);
        } else if (state is ProductError) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text("Error: ${state.message}")));
        }
      },
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(title: Text('Add Product')),

          body: Padding(
            padding: EdgeInsets.all(10),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  Center(
                    child: GestureDetector(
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
                                    onTap:
                                        () => _pickImage(ImageSource.gallery),
                                  ),
                                  ListTile(
                                    leading: const Icon(Icons.camera_alt),
                                    title: const Text('Take a photo'),
                                    onTap: () => _pickImage(ImageSource.camera),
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
                            _selectedImage != null
                                ? FileImage(_selectedImage!)
                                : AssetImage('assets/placeholder.png')
                                    as ImageProvider,
                        child:
                            _selectedImage != null
                                ? null
                                : Icon(Icons.add_a_photo, color: Colors.white),
                      ),
                    ),
                  ),

                  DropdownButtonFormField<String>(
                    onChanged: (val) {
                      if (val != null) {
                        setState(() {
                          selectedCategory = val;
                        });
                      }
                    },

                    value: selectedCategory,
                    items:
                        categories.map((cat) {
                          return DropdownMenuItem(child: Text(cat), value: cat);
                        }).toList(),
                  ),

                  TextFormField(
                    controller: nameController,
                    decoration: InputDecoration(
                      hintText: 'Product Name',
                      border: OutlineInputBorder(),
                    ),
                  ),

                  SizedBox(height: 12),
                  TextFormField(
                    controller: descController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: 'Description',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  SizedBox(height: 12),
                  TextFormField(
                    controller: priceController,
                    keyboardType: TextInputType.numberWithOptions(),

                    decoration: InputDecoration(
                      hintText: 'Price',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  SizedBox(height: 12),
                  TextFormField(
                    controller: stockController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Stock',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  SizedBox(height: 20),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed:
                          state is ProductLoading ? null : _submitProduct,
                      child:
                          state is ProductLoading
                              ? CircularProgressIndicator(color: Colors.white)
                              : Text('Add Product'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

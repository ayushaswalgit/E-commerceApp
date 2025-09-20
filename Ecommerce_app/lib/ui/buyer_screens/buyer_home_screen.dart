import 'package:ecommerce_app/cubit/product_cubit.dart';
import 'package:ecommerce_app/ui/buyer_screens/product_details_screen.dart';
import 'package:ecommerce_app/ui/login_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../constants/enums/categories_enums.dart';

class BuyerHomeScreen extends StatefulWidget {
  const BuyerHomeScreen({super.key});

  @override
  State<BuyerHomeScreen> createState() => _BuyerHomeScreenState();
}

class _BuyerHomeScreenState extends State<BuyerHomeScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final searchController = TextEditingController();
  final String search = "";
  String? selectedCategory;

  @override
  void initState() {
    context.read<ProductCubit>().fetchAllProducts();

    searchController.addListener(() {
      setState(() {});
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Buyer Home'),
        actions: [
          IconButton(
            onPressed: () async {
              await _auth.signOut();
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              );
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Search Bar
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: TextField(
                  controller: searchController,
                  decoration: InputDecoration(
                    hintText: 'Search products...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12.0,
                  vertical: 8,
                ),
                child: const Text(
                  'Categories',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              SizedBox(
                height: 90,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    categoryCard(Category.electronics, Icons.devices),
                    categoryCard(Category.clothes, Icons.checkroom),
                    categoryCard(Category.shoes, Icons.snowshoeing),
                    categoryCard(Category.beauty, Icons.brush),
                    categoryCard(
                      Category.stationary,
                      Icons.add_business_outlined,
                    ),
                    categoryCard(Category.books, Icons.menu_book_sharp),
                  ],
                ),
              ),

              // Featured Products
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12.0,
                  vertical: 8,
                ),
                child: const Text(
                  'Products',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              BlocBuilder<ProductCubit, ProductState>(
                builder: (context, state) {
                  if (state is ProductLoading) {
                    return Center(child: CircularProgressIndicator());
                  }
                  if (state is ProductError) {
                    return Center(child: Text(state.message));
                  }
                  if (state is ProductLoaded) {
                    final searchText = searchController.text.toLowerCase();

                    final filterProduct =
                        state.products.where((product) {
                        final filterProductSearch =  product.name.toLowerCase().contains(
                            searchText,
                          );

                        final filterProductCategory = selectedCategory == null || product.category.toLowerCase().trim() == selectedCategory.toString().toLowerCase().trim() ;


                        return filterProductSearch &&  filterProductCategory ;
                        }).toList();

                    return GridView.builder(
                      shrinkWrap: true,
                      physics: NeverScrollableScrollPhysics(),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                        childAspectRatio: 0.75,
                      ),
                      itemCount: filterProduct.length,
                      itemBuilder: (context, index) {
                        final product = filterProduct[index];
                        print('productHai ${product.category}');
                        print('productHai ${selectedCategory}');
                        return GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder:
                                    (_) => ProductDetailsScreen(
                                      product: filterProduct[index],
                                    ),
                              ),
                            );
                          },
                          child: Card(
                            child: Column(
                              children: [
                                Expanded(
                                  child: Image.network(
                                    product.images[index],
                                    fit: BoxFit.fitHeight,
                                    loadingBuilder: (context, child, loading) {
                                      if (loading == null) return child;
                                      return CircularProgressIndicator();
                                    },

                                    errorBuilder: (context, error, stack) {
                                      return Center(
                                        child: Icon(
                                          Icons.broken_image,
                                          size: 50,
                                          color: Colors.grey,
                                        ),
                                      );
                                    },
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Text(product.name),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  "₹${product.price}",
                                  style: TextStyle(color: Colors.green),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  }
                  return Center(child: Text('No Products'));
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget categoryCard(Category name, IconData icon) {
    return GestureDetector(
      onTap: () {
        setState(() {
          if(selectedCategory == name.name){
            selectedCategory = null ;

          }else {
            selectedCategory = name.name;
          }
        });
      },
      child: Container(


        width: 80,
        margin:  EdgeInsets.symmetric(horizontal: 6),
        child: Column(
          children: [
            CircleAvatar(radius: 28, child: Icon(icon, size: 28,color: selectedCategory==name.name? Colors.blue : Colors.black)),
             SizedBox(height: 6),
            Text(
              name.name,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, fontWeight: selectedCategory == name.name? FontWeight.bold : FontWeight.normal,
                color: selectedCategory == name.name ? Colors.blue : Colors.black,),
            ),
          ],
        ),
      ),
    );
  }

  Widget productCard(String name, String price) {
    return Card(
      margin: const EdgeInsets.all(8),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.image, size: 60, color: Colors.grey),
          const SizedBox(height: 8),
          Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(price, style: const TextStyle(color: Colors.green)),
          const SizedBox(height: 8),
          ElevatedButton(onPressed: () {}, child: const Text("Buy Now")),
        ],
      ),
    );
  }
}

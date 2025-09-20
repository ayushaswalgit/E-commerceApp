import 'package:ecommerce_app/cubit/order__cubit.dart';
import 'package:ecommerce_app/services/firestore_api.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../cubit/cart_cubit.dart';
import '../../cubit/cart_state.dart';
import 'order_screen.dart';

class BuyerCartScreen extends StatefulWidget {
  const BuyerCartScreen({super.key});

  @override
  State<BuyerCartScreen> createState() => _BuyerCartScreenState();
}

class _BuyerCartScreenState extends State<BuyerCartScreen> {
  bool isDeleting = false;

  Set<String> selectedItems = {};

  @override
  void initState() {
    context.read<CartCubit>().fetchCart(FirestoreApi.getUserId()!);

    print('user id ${FirestoreApi.getUserId().toString()}');

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Cart'),
        actions: [
          if (isDeleting)
            IconButton(
              onPressed:
                  selectedItems.isNotEmpty
                      ? () {
                        print('bhai ye hai Id dekho ${selectedItems.first}');
                        for (final cartId in selectedItems) {
                          context.read<CartCubit>().removeProduct(cartId);
                        }
                        setState(() {
                          isDeleting = false;
                          selectedItems.clear();
                          context.read<CartCubit>().fetchCart(
                            FirestoreApi.getUserId().toString(),
                          );
                        });
                      }
                      : null,
              icon: Icon(Icons.delete),
            ),
        ],
      ),
      body: SafeArea(
        child: BlocBuilder<CartCubit, CartState>(
          builder: (context, state) {
            if (state is CartLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is CartError) {
              return Center(
                child: Text(
                  state.message,
                  style: const TextStyle(color: Colors.red, fontSize: 16),
                ),
              );
            }

            if (state is CartSuccess) {
              if (state.cartItems.isEmpty) {
                return const Center(
                  child: Text(
                    'Your cart is empty 🛒',
                    style: TextStyle(fontSize: 18),
                  ),
                );
              }

              final totalPrice = state.cartItems.fold<double>(
                0,
                (previousValue, item) =>
                    previousValue + (item.product.price * item.quantity),
              );

              return Column(
                children: [
                  Expanded(
                    child: ListView.builder(
                      itemCount: state.cartItems.length,
                      itemBuilder: (context, index) {
                        final item = state.cartItems[index];
                        final isSelected = selectedItems.contains(item.id);

                        return GestureDetector(
                          onLongPress: () {
                            setState(() {
                              isDeleting = true;
                            });
                          },
                          onTap: () {
                            setState(() {
                              isDeleting = false;
                            });
                          },
                          child: ListTile(
                            leading:
                                isDeleting
                                    ? Checkbox(
                                      value: isSelected,
                                      onChanged: (val) {
                                        setState(() {
                                          if (val == true) {
                                            selectedItems.add(item.id);
                                          } else {
                                            selectedItems.remove(item.id);
                                          }
                                        });
                                      },
                                    )
                                    : item.product.name != null
                                    ? Image.network(
                                      item.product.images.first,
                                      width: 50,
                                      height: 50,
                                      fit: BoxFit.cover,
                                    )
                                    : Icon(Icons.shopping_bag),
                            title: Text(item.product.name),
                            subtitle: Text('Quantity: ${item.quantity}'),
                            trailing: Text('₹${(item.product.price)}'),
                          ),
                        );
                      },
                    ),
                  ),
                  const Divider(height: 1),
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Total:',
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                        Text(
                          '₹${totalPrice.toStringAsFixed(2)}',
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(color: Colors.green[700]),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: () async {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Proceeding to checkout...'),
                            ),
                          );
                          await Future.delayed(Duration(seconds: 2));


                            context.read<OrderCubit>().addOrder(state.cartItems);

                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const OrderScreen(),
                            ),
                          );
                        },
                        child: const Text('Checkout'),
                      ),
                    ),
                  ),
                ],
              );
            }

            return const SizedBox();
          },
        ),
      ),
    );
  }
}

import 'package:ecommerce_app/ui/add_product_screen.dart';
import 'package:ecommerce_app/ui/buyer_cart_screen.dart';
import 'package:ecommerce_app/ui/buyer_home_screen.dart';
import 'package:ecommerce_app/ui/buyer_profile_screen.dart';
import 'package:ecommerce_app/ui/seller_dashboard_screen.dart';
import 'package:ecommerce_app/ui/seller_profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AppBottomBar extends StatefulWidget {
  final String role;

  const AppBottomBar({super.key, required this.role});

  @override
  State<AppBottomBar> createState() => _AppBottomBarState();
}

class _AppBottomBarState extends State<AppBottomBar> {
  int currentIndex = 0;

  List<Widget> getScreens() {
    if (widget.role == 'seller') {
      return [
        SellerDashboardScreen(),
        AddProductScreen(),
        SellerProfileScreen(),
      ];
    } else {
      return [BuyerHomeScreen(), BuyerCartScreen(), BuyerProfileScreen()];
    }
  }

  List<Map<String, dynamic>> getTabs() {
    if (widget.role == 'seller') {
      return [
        {'icon': Icons.dashboard, 'label': 'Dashboard'},
        {'icon': Icons.add_box, 'label': 'Add'},
        {'icon': Icons.person, 'label': 'Profile'},
      ];
    } else {
      return [
        {'icon': Icons.home, 'label': 'Home'},
        {'icon': Icons.shopping_cart, 'label': 'Cart'},
        {'icon': Icons.person, 'label': 'Profile'},
      ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final tabs = getTabs();
    final screens = getScreens();
    return Scaffold(body: screens[currentIndex],
   /* bottomNavigationBar: BlocBuilder(builder: (context)),*/
    );
  }
}

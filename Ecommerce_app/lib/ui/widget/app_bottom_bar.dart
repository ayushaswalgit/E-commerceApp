import 'package:animated_notch_bottom_bar/animated_notch_bottom_bar/animated_notch_bottom_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../cubit/bottom_bar_cubit.dart';
import '../seller_screens/add_product_screen.dart';
import '../buyer_screens/buyer_cart_screen.dart';
import '../buyer_screens/buyer_home_screen.dart';
import '../buyer_screens/buyer_profile_screen.dart';
import '../seller_screens/seller_dashboard_screen.dart' show SellerDashboardScreen;
import '../seller_screens/seller_profile_screen.dart';


class AppBottomBar extends StatefulWidget {
  final String role;

  const AppBottomBar({super.key, required this.role});

  @override
  State<AppBottomBar> createState() => _AppBottomBarState();
}

class _AppBottomBarState extends State<AppBottomBar> {
  final _controller = NotchBottomBarController(index: 0);
  final  _pageController = PageController();

  List<Widget> getScreens() {
    if (widget.role . toLowerCase() .trim() == 'seller') {
      return  [
        SellerDashboardScreen(),
        AddProductScreen(),
        SellerProfileScreen(),
      ];
    } else {
      return  [
        BuyerHomeScreen(),
        BuyerCartScreen(),
        BuyerProfileScreen(),
      ];
    }
  }

  List<BottomBarItem> getTabs() {
    if (widget.role . toLowerCase() .trim() == 'seller') {
      return [
        BottomBarItem(inActiveItem: const Icon(Icons.dashboard), activeItem: const Icon(Icons.dashboard), itemLabel: 'Dashboard'),
        BottomBarItem(inActiveItem: const Icon(Icons.add_box), activeItem: const Icon(Icons.add_box), itemLabel: 'Add'),
        BottomBarItem(inActiveItem: const Icon(Icons.person), activeItem: const Icon(Icons.person), itemLabel: 'Profile'),
      ];
    } else {
      return [
        BottomBarItem(inActiveItem: const Icon(Icons.home), activeItem: const Icon(Icons.home), itemLabel: 'Home'),
        BottomBarItem(inActiveItem: const Icon(Icons.shopping_cart), activeItem: const Icon(Icons.shopping_cart), itemLabel: 'Cart'),
        BottomBarItem(inActiveItem: const Icon(Icons.person), activeItem: const Icon(Icons.person), itemLabel: 'Profile'),
      ];
    }
  }


  @override
  void dispose() {
    _controller.dispose();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screens = getScreens();
    final tabs = getTabs();


    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_controller.index >= screens.length) {
        _controller.jumpTo(0);
        _pageController.jumpToPage(0);
      }
    });


    return BlocBuilder<BottomBarCubit, BottomBarState>(
      builder: (context, state) {
        if (state is BottomSuccess && tabs.length >= 2) {
          return Scaffold(
            body:
            PageView(
              key: ValueKey(widget.role),

              controller: _pageController,
              children: screens,
              onPageChanged: (index) {
                _controller.index = index;
              },
              physics: const NeverScrollableScrollPhysics(),
            ),
            extendBody: true,
            bottomNavigationBar: state.isShow
                ? AnimatedNotchBottomBar(
              notchBottomBarController: _controller,
              bottomBarItems: tabs,
              onTap: (index) {
                _pageController.animateToPage(
                  index,
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                );
              },
              color: Colors.white,
              notchColor: Colors.blue,
              showLabel: true,
              kIconSize: 24,
              kBottomRadius: 12,
            )
                : const SizedBox(),
          );
        }
        return const SizedBox();
      },
    );
  }
}

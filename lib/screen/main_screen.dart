import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mad/controllers/cart_controller.dart';
import 'package:mad/controllers/main_controller.dart';
import 'package:mad/screen/account_screen.dart';
import 'package:mad/screen/cart_screen.dart';
import 'package:mad/screen/favorite_screen.dart';
import 'package:mad/screen/home_screen.dart';

class MainScreen extends StatelessWidget {
  const MainScreen({super.key});

  static final List<Widget> screenList = [
    HomeScreen(),
    FavoriteScreen(),
    CartScreen(),
    AccountScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(MainController());
    final cartController = Get.isRegistered<CartController>()
        ? Get.find<CartController>()
        : Get.put(CartController(), permanent: true);

    return Obx(() {
      final cartCount = cartController.totalItems;
      final bottomNavItems = [
        const BottomNavigationBarItem(
          icon: Icon(Icons.home_rounded),
          label: 'ដើម',
        ),
        const BottomNavigationBarItem(
          icon: Icon(Icons.favorite_border_rounded),
          activeIcon: Icon(Icons.favorite_rounded),
          label: 'ចូលចិត្ត',
        ),
        BottomNavigationBarItem(
          icon: _CartNavIcon(
            icon: Icons.shopping_bag_outlined,
            count: cartCount,
          ),
          activeIcon: _CartNavIcon(
            icon: Icons.shopping_bag_rounded,
            count: cartCount,
            isActive: true,
          ),
          label: 'កន្ត្រក',
        ),
        const BottomNavigationBarItem(
          icon: Icon(Icons.person_outline_rounded),
          activeIcon: Icon(Icons.person_rounded),
          label: 'គណនី',
        ),
      ];

      return Scaffold(
        backgroundColor: Colors.white,
        body: IndexedStack(
          index: controller.currentIndex.value,
          children: screenList,
        ),
        bottomNavigationBar: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          items: bottomNavItems,
          currentIndex: controller.currentIndex.value,
          onTap: controller.changeTab,
          selectedFontSize: 13,
          unselectedFontSize: 12,
          selectedItemColor: const Color(0xFFE84F5F),
          unselectedItemColor: const Color(0xFF333333),
          showSelectedLabels: true,
          showUnselectedLabels: true,
          elevation: 10,
        ),
      );
    });
  }
}

class _CartNavIcon extends StatelessWidget {
  const _CartNavIcon({
    required this.icon,
    required this.count,
    this.isActive = false,
  });

  final IconData icon;
  final int count;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final displayCount = count > 99 ? '99+' : '$count';

    return Badge(
      isLabelVisible: count > 0,
      label: Text(displayCount),
      backgroundColor: const Color(0xFFE84F5F),
      textColor: Colors.white,
      textStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900),
      child: Icon(icon, size: isActive ? 25 : 24),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:get/route_manager.dart';
import 'package:truck_dropp/app_modules/cruz_home/cruz_home.dart';
import 'package:truck_dropp/utils/Themes/AppColors.dart';

import '../create_delivery/sender_screen.dart';
import '../notification/notification_screen.dart';
import '../order_detail/user_orders_screen.dart';
import '../personal_info/personal_info.dart';

class CustomBottomNavBar extends StatefulWidget {
  const CustomBottomNavBar({super.key});

  @override
  State<CustomBottomNavBar> createState() => _CustomBottomNavBarState();
}

class _CustomBottomNavBarState extends State<CustomBottomNavBar> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    CruzHome(),
    OrdersScreen(),
    NotificationScreen(),
    PersonalInfo(),
    // Center(child: Text("Alerts Screen")),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Colors.white,
        body: _screens[_selectedIndex],
        bottomNavigationBar: BottomAppBar(
          color: Colors.white,
          shape: const CircularNotchedRectangle(),
          notchMargin: 6.0,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: <Widget>[
              _buildNavItem(
                'assets/home.png',
                "",
                0,
                'assets/home_fill.png',
              ),
              _buildNavItem(
                'assets/shipping.png',
                "",
                1,
                'assets/shipping_fill.png',
              ),
              const SizedBox(width: 40), // center space for FAB
              _buildNavItem('assets/notification.png', "", 2,
                  'assets/notification_fill.png'),
              _buildNavItem(
                  'assets/profile.png', "", 3, 'assets/profile_fill.png'),
            ],
          ),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        floatingActionButton: GestureDetector(
          onTap: () {
            Get.to(() => SenderInfoScreen());
          },
          child: Image.asset(
            'assets/images/createDelivery.png',
            height: 70,
            width: 70,
          ),
        ));
  }

  Widget _buildNavItem(
    String icon,
    String label,
    int index,
    String selectedIcon,
  ) {
    final isSelected = _selectedIndex == index;
    return InkWell(
      onTap: () => _onItemTapped(index),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              isSelected ? selectedIcon : icon,
              height: 30,
              width: 30,
              //  color: isSelected ? AppColors.PRIMARY_COLOR : AppColors.GRAY,
            ),
            // Icon(icon,
            //     color: isSelected ? AppColors.PRIMARY_COLOR : Colors.grey,
            //     size: 29),
            Text(
              label,
              style: TextStyle(
                fontSize: 0,
                color: isSelected ? Colors.indigo.shade800 : Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

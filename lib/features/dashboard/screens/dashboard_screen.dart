
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../util/styles.dart';

import '../../home/screens/home_screen.dart';
import '../../notification/screens/notification_screen.dart';
import '../../profile/screens/edit_profile_screen.dart';
import '../../trip/screens/trip_screen.dart';
import '../../wallet/screens/wallet_screen.dart';

import '../controllers/bottom_menu_controller.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class DashboardNavItem {
  final String name;
  final IconData activeIcon;
  final IconData inactiveIcon;
  final Widget screen;

  DashboardNavItem({
    required this.name,
    required this.activeIcon,
    required this.inactiveIcon,
    required this.screen,
  });
}

class _DashboardScreenState extends State<DashboardScreen> {
  final PageStorageBucket bucket = PageStorageBucket();

  @override
  Widget build(BuildContext context) {
    final List<DashboardNavItem> item = [
      DashboardNavItem(
        name: 'home'.tr,
        activeIcon: Icons.home_rounded,
        inactiveIcon: Icons.home_outlined,
        screen: const HomeScreen(),
      ),
      DashboardNavItem(
        name: 'activity'.tr,
        activeIcon: Icons.directions_car_rounded,
        inactiveIcon: Icons.directions_car_outlined,
        screen: const TripScreen(fromProfile: false),
      ),
      DashboardNavItem(
        activeIcon: Icons.account_balance_wallet_rounded,
        inactiveIcon: Icons.account_balance_wallet_outlined,
        screen: const WalletScreen(), name: '',
      ),
      DashboardNavItem(
        name: 'notification'.tr,
        activeIcon: Icons.chat_bubble_rounded,
        inactiveIcon: Icons.chat_bubble_outline_rounded,
        screen: const NotificationScreen(),
      ),
      DashboardNavItem(
        name: 'profile'.tr,
        activeIcon: Icons.person_rounded,
        inactiveIcon: Icons.person_outline_rounded,
        screen: const EditProfileScreen(),
      ),
    ];

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, val) async {
        if (Get.find<BottomMenuController>().currentTab != 0) {
          Get.find<BottomMenuController>().setTabIndex(0);
        } else {
          Get.find<BottomMenuController>().exitApp();
        }
      },
      child: GetBuilder<BottomMenuController>(
        builder: (menuController) {
          return SafeArea(
            top: false,
            child: Scaffold(
              resizeToAvoidBottomInset: false,
              body: Stack(
                children: [
                  PageStorage(
                    bucket: bucket,
                    child: item[menuController.currentTab].screen,
                  ),

                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 8,
                    child: SizedBox(
                      height: 100,
                      child: Stack(
                        clipBehavior: Clip.none,
                        alignment: Alignment.topCenter,
                        children: [
                          Positioned(
                            left: 14,
                            right: 14,
                            bottom: 0,
                            height: 68,
                            child: PhysicalShape(
                              clipper: WalletNotchClipper(),
                              color: Colors.white,
                              elevation: 8,
                              shadowColor:
                              Colors.black.withValues(alpha: 0.12),
                              child: Row(
                                children: generateBottomNavigationItems(
                                  menuController,
                                  item,
                                ),
                              ),
                            ),
                          ),

                          Positioned(
                            top: -5,
                            child: InkWell(
                              onTap: () {
                                menuController.setTabIndex(2);
                              },
                              borderRadius: BorderRadius.circular(35),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  AnimatedContainer(
                                    duration:
                                    const Duration(milliseconds: 250),
                                    width: 58,
                                    height: 58,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: const LinearGradient(
                                        colors: [
                                          Color(0xFF4632B7),
                                          Color(0xFF26166F),
                                        ],
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: const Color(0xFF4632B7)
                                              .withValues(alpha: 0.28),
                                          blurRadius: 10,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: const Icon(
                                      Icons.account_balance_wallet_outlined,
                                      color: Colors.white,
                                      size: 28,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    item[2].name,
                                    style: textRegular.copyWith(
                                      fontSize: 9,
                                      color: const Color(0xFF4632B7),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  List<Widget> generateBottomNavigationItems(
      BottomMenuController menuController,
      List<DashboardNavItem> item,
      ) {
    List<Widget> items = [];

    for (int index = 0; index < item.length; index++) {
      if (index == 2) {
        items.add(
          const Expanded(
            child: SizedBox(),
          ),
        );
      } else {
        items.add(
          Expanded(
            child: CustomMenuItem(
              isSelected: menuController.currentTab == index,
              name: item[index].name,
              activeIcon: item[index].activeIcon,
              inActiveIcon: item[index].inactiveIcon,
              onTap: () => menuController.setTabIndex(index),
            ),
          ),
        );
      }
    }

    return items;
  }
}

class WalletNotchClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final double center = size.width / 2;

    final Path path = Path();

    path.moveTo(22, 0);

    path.lineTo(center - 42, 0);

    path.cubicTo(
      center - 32,
      0,
      center - 32,
      36,
      center,
      36,
    );

    path.cubicTo(
      center + 32,
      36,
      center + 32,
      0,
      center + 42,
      0,
    );

    path.lineTo(size.width - 22, 0);

    path.quadraticBezierTo(
      size.width,
      0,
      size.width,
      22,
    );

    path.lineTo(size.width, size.height - 22);

    path.quadraticBezierTo(
      size.width,
      size.height,
      size.width - 22,
      size.height,
    );

    path.lineTo(22, size.height);

    path.quadraticBezierTo(
      0,
      size.height,
      0,
      size.height - 22,
    );

    path.lineTo(0, 22);

    path.quadraticBezierTo(0, 0, 22, 0);

    path.close();

    return path;
  }

  @override
  bool shouldReclip(covariant WalletNotchClipper oldClipper) {
    return false;
  }
}

class CustomMenuItem extends StatelessWidget {
  final bool isSelected;
  final String name;
  final IconData activeIcon;
  final IconData inActiveIcon;
  final VoidCallback onTap;

  const CustomMenuItem({
    super.key,
    required this.isSelected,
    required this.name,
    required this.activeIcon,
    required this.inActiveIcon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      highlightColor: Colors.transparent,
      splashColor: Colors.transparent,
      child: Padding(
        padding: const EdgeInsets.only(top: 10, bottom: 5),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 45,
              height: 35,
              child: Center(
                child: Icon(
                  isSelected ? activeIcon : inActiveIcon,
                  size: 25,
                  color: isSelected
                      ? const Color(0xFF4632B7)
                      : Colors.grey.shade400,
                ),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textRegular.copyWith(
                fontSize: 8,
                color: isSelected
                    ? const Color(0xFF4632B7)
                    : Colors.grey.shade500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

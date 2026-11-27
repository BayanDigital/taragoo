import 'package:flutter/material.dart';

class NavigationModel {
  String name;
  IconData activeIcon;
  IconData inactiveIcon;
  Widget screen;

  NavigationModel({required this.name, required this.activeIcon, required this.inactiveIcon, required this.screen});
}
import 'package:flutter/material.dart';

enum AppDestination {
  home(path: '/home', icon: Icons.home_outlined, selectedIcon: Icons.home),
  read(
    path: '/read',
    icon: Icons.menu_book_outlined,
    selectedIcon: Icons.menu_book,
  ),
  detect(
    path: '/detect',
    icon: Icons.center_focus_strong_outlined,
    selectedIcon: Icons.center_focus_strong,
  ),
  assistant(path: '/assistant', icon: Icons.mic_none, selectedIcon: Icons.mic);

  const AppDestination({
    required this.path,
    required this.icon,
    required this.selectedIcon,
  });

  final String path;
  final IconData icon;
  final IconData selectedIcon;

  static const AppDestination initial = home;

  static List<AppDestination> get shortcuts =>
      values.where((item) => item != initial).toList(growable: false);
}

import 'package:flutter/material.dart';

class AppMenuBar extends StatelessWidget implements PreferredSizeWidget {
  const AppMenuBar({super.key, required this.title});

  final String title;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(title),
      actions: [
        PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'ml') {
              Navigator.pushNamed(context, '/ml');
            } else if (value == 'onboarding') {
              Navigator.pushNamed(context, '/onboarding');
            } else if (value == 'farm-home') {
              Navigator.pushNamed(context, '/farm-drone-home');
            } else if (value == 'history') {
              Navigator.pushNamed(context, '/history');
            }
          },
          itemBuilder: (context) => const [
            PopupMenuItem(
              value: 'ml',
              child: Text('Open ML Module'),
            ),
            PopupMenuItem(
              value: 'onboarding',
              child: Text('Onboarding Tour'),
            ),
            PopupMenuItem(
              value: 'farm-home',
              child: Text('Farm Drone Home'),
            ),
            PopupMenuItem(
              value: 'history',
              child: Text('Reports / History'),
            ),
          ],
        ),
      ],
    );
  }
}



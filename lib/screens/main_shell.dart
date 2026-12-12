import 'package:flutter/material.dart';

import 'home_screen.dart';
import 'places_screen.dart';
import 'planner_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: const [HomeScreen(), PlacesScreen(), PlannerScreen()],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.hotel), label: 'الفنادق'),
          NavigationDestination(
              icon: Icon(Icons.account_balance), label: 'الأماكن'),
          NavigationDestination(
              icon: Icon(Icons.auto_awesome), label: 'خطط رحلتي'),
        ],
      ),
    );
  }
}
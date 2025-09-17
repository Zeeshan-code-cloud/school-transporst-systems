import 'package:flutter/material.dart';
import 'admin_dashboard.dart';
import 'admin_buses_screen.dart';

class AdminHome extends StatefulWidget {
  const AdminHome({super.key});

  @override
  State<AdminHome> createState() => _AdminHomeState();
}

class _AdminHomeState extends State<AdminHome> {
  int _selectedIndex = 0;

  final List<Widget> _screens = const [
    AdminDashboard(),
    AdminBusesScreen(),
  ];

  final List<String> _titles = [
    "Children Management",
    "Bus Management",
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.group),
            label: "Children",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.directions_bus),
            label: "Buses",
          ),
        ],
      ),
    );
  }
}

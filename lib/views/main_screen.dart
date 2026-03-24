import 'package:flutter/material.dart';
import 'package:sale_hunter_app/views/profile_screen.dart';
import 'package:sale_hunter_app/views/statistic_screen.dart'; // Đổi lại đường dẫn của bạn nếu cần
import 'shopping_list_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const ShoppingListScreen(),
    const StatisticsScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        indicatorColor: Colors.red.withOpacity(0.2),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.list_alt_outlined),
            selectedIcon: Icon(Icons.list_alt, color: Colors.red),
            label: 'Danh sách',
          ),
          NavigationDestination(
            icon: Icon(Icons.pie_chart_outline),
            selectedIcon: Icon(Icons.pie_chart, color: Colors.red),
            label: 'Thống kê',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_accessibility_outlined),
            selectedIcon: Icon(Icons.settings, color: Colors.red),
            label: 'Hồ sơ',
          ),
        ],
      ),
    );
  }
}
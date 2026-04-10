// lib/screen.dart
import 'package:flutter/material.dart';
import 'home_screen.dart';
import 'category_page.dart';
import 'bot_page.dart';
import 'order_screen.dart';

class MainNav extends StatefulWidget {
  const MainNav({super.key});

  @override
  State<MainNav> createState() => _MainNavState();
}

class _MainNavState extends State<MainNav> {
  int currentIndex = 0;

  static const Color gold   = Color(0xFFFFD54F);
  static const Color darkBg = Color(0xFF0F0F0F);

  // ✅ removed 'const' from list — fixes "values must be constants" error
  final List<Widget> pages = [
    const HomePage(),
    const CategoryPage(),
    const BotChatScreen(),
    const OrderScreen(),   // ✅ make sure order_screen.dart has: class OrderScreen
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: darkBg,
      body: pages[currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        backgroundColor: Colors.black,
        selectedItemColor: gold,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        onTap: (index) => setState(() => currentIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home),         label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.category),     label: 'Categories'),
          BottomNavigationBarItem(icon: Icon(Icons.smart_toy),    label: 'Bot'),
          BottomNavigationBarItem(icon: Icon(Icons.receipt_long), label: 'Orders'),
        ],
      ),
    );
  }
}
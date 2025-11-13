import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'home.dart';
import 'wallet.dart';
import 'note.dart';
import 'profile.dart';
import 'weather.dart';
import 'user_model.dart';
import 'categories.dart';  // Import the CategoriesScreen

class HomeScreen extends StatefulWidget {
  final User user;
  const HomeScreen({Key? key, required this.user}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedIndex = 0;
  final GlobalKey<HomeTabContentState> homeTabKey = GlobalKey<HomeTabContentState>();

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      HomeTabContent(key: homeTabKey, user: widget.user),
      WalletScreen(user: widget.user, homeTabKey: homeTabKey),
      const NotesScreen(),
      const WeatherScreen(),
      ProfileScreen(user: widget.user),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FF),
      body: SafeArea(child: pages[selectedIndex]),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        onTap: (index) => setState(() => selectedIndex = index),
        type: BottomNavigationBarType.fixed,
        backgroundColor: const Color(0xFF0A1A4F),
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.white70,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.wallet), label: "Wallet"),
          BottomNavigationBarItem(icon: Icon(Icons.notes), label: "Notes"),
          BottomNavigationBarItem(icon: Icon(Icons.cloud), label: "Weather"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
        ],
      ),
      floatingActionButton: selectedIndex == 0
          ? FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => CategoriesScreen(
                username: widget.user.username,
                onExpenseAdded: () {
                  // Reload HomeTabContent when a new category or expense is added
                  homeTabKey.currentState?.reloadExpenses();
                },
              ),
            ),
          );
        },
        backgroundColor: const Color(0xFF0A1A4F),
        child: const Icon(Icons.add),
      )
          : null,
    );
  }
}

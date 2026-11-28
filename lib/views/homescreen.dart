import 'package:flutter/material.dart';
import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:acs314_project/views/dashboard.dart';
import 'package:acs314_project/views/add.dart';
import 'package:acs314_project/views/list.dart';
import 'package:acs314_project/views/savings.dart';
import 'package:acs314_project/views/profile.dart';

class Homescreen extends StatefulWidget {
  const Homescreen({super.key});

  @override
  State<Homescreen> createState() => _HomescreenState();
}

class _HomescreenState extends State<Homescreen> {
  int _currentIndex = 0;
  final GlobalKey<CurvedNavigationBarState> _navKey = GlobalKey();

  final List<String> _titles = const [
    'Home',
    'Add Expense',
    'Your Expenses',
    'Amount Saved',
    'Profile',
  ];

  // A getter, so the Add tab can jump to the List tab after saving
  List<Widget> get _pages => [
    const DashboardPage(),
    AddExpenseScreen(onSaved: () => _navKey.currentState?.setPage(2)),
    const ListPage(),
    const SavingsPage(embedded: true),
    const ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_currentIndex]),
        backgroundColor: Colors.blueAccent,
        centerTitle: true,
      ),
      body: _pages[_currentIndex],
      bottomNavigationBar: CurvedNavigationBar(
        key: _navKey,
        index: _currentIndex,
        backgroundColor: Colors.blueAccent,
        items: const <Widget>[
          Icon(Icons.home, size: 30),
          Icon(Icons.add, size: 30),
          Icon(Icons.list, size: 30),
          Icon(Icons.savings, size: 30),
          Icon(Icons.person, size: 30),
        ],
        onTap: (index) => setState(() => _currentIndex = index),
      ),
    );
  }
}
import 'package:bottom_bar/bottom_bar.dart';
import 'package:flutter/material.dart';


import 'SignUP.dart';
import 'homepage.dart';


class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    Home_page(),
    SignUP(),

  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomBar(
        selectedIndex: _currentIndex,
        onTap: (int index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomBarItem(icon: Icon(Icons.home), title: Text('Accueil'), activeColor: Colors.deepPurple),
          BottomBarItem(icon: Icon(Icons.assignment_ind), title: Text('Inscription'), activeColor: Colors.deepPurple),
          BottomBarItem(icon: Icon(Icons.settings), title: Text('Settings'), activeColor: Colors.blueAccent),
        ],
        backgroundColor: Colors.blueGrey,
      ),
    );
  }
}
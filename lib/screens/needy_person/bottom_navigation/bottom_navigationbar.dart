import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:food_cycle/screens/needy_person/complete_donation/complete_donation_screen.dart';
import 'package:food_cycle/screens/needy_person/needy_chat_screen/chat_list_screen.dart';

import 'package:food_cycle/screens/needy_person/needy_active_donation.dart';
import 'package:food_cycle/screens/needy_person/needy_home_screen.dart';
import 'package:food_cycle/screens/needy_person/profile_screen.dart';
import 'package:awesome_bottom_bar/awesome_bottom_bar.dart';

class CustomBottomBar extends StatefulWidget {
  const CustomBottomBar({super.key});

  @override
  _CustomBottomBarState createState() => _CustomBottomBarState();
}

class _CustomBottomBarState extends State<CustomBottomBar> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const NeedyHomeScreen(),
    const NeedyActiveDonation(),
    const CompleteDonationScreen(),
    const ChatListScreen(),
    const NeedyProfileScreen(),
  ];

  final List<TabItem> _navBarsItems = [
    const TabItem(
      icon: Icons.home,
      title: 'Home',
    ),
    const TabItem(
      icon: FontAwesomeIcons.handshakeAngle,
      title: 'Active',
    ),
    const TabItem(
      icon: FontAwesomeIcons.check,
      title: 'Complete',
    ),
    const TabItem(
      icon: Icons.chat,
      title: 'Chat',
    ),
    const TabItem(
      icon: Icons.person,
      title: 'Account',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.only(left: 12.0, right: 12.0, bottom: 10.0),
        child: BottomBarFloating(
          borderRadius: BorderRadius.circular(30.0),
          items: _navBarsItems,
          backgroundColor: const Color.fromARGB(255, 12, 131, 16),
          color: Colors.white,
          colorSelected: Colors.amber,
          indexSelected: _currentIndex,
          onTap: (int index) => setState(() {
            _currentIndex = index;
          }),
        ),
      ),
    );
  }
}

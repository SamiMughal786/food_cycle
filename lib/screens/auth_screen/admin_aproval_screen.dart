import 'package:flutter/material.dart';
import 'package:food_cycle/resources/constants/app_textstyle.dart';
import 'package:food_cycle/screens/auth_screen/login_screen.dart';

class AdminAprovalScreen extends StatefulWidget {
  const AdminAprovalScreen({super.key});

  @override
  State<AdminAprovalScreen> createState() => _AdminAprovalScreenState();
}

class _AdminAprovalScreenState extends State<AdminAprovalScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Center(
            child: Text(
              "Waiting For Admin Approval",
              style: AppTextstyle().commontextstylebalckcolor,
            ),
          ),
          BackButton(
            color: Colors.white,
            onPressed: () => Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (context) => const LoginScreen()),
              (route) => false,
            ),
            style: const ButtonStyle(
              backgroundColor: WidgetStatePropertyAll(Colors.green),
            ),
          )
        ],
      ),
    );
  }
}

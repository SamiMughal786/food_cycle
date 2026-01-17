import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:food_cycle/resources/componets/custom_button/custom_button.dart';
import 'package:food_cycle/resources/componets/loading_widget/loading_widget.dart';
import 'package:food_cycle/resources/toast_ms/toast_msg.dart';
import 'package:food_cycle/screens/auth_screen/admin_aproval_screen.dart';
import 'package:food_cycle/screens/auth_screen/forget_password_screen.dart';
import 'package:food_cycle/screens/auth_screen/location_screen.dart';
import 'package:food_cycle/screens/auth_screen/register_screen.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final FocusNode emailFocus = FocusNode();
  final FocusNode passwordFocus = FocusNode();
  final _auth = FirebaseAuth.instance;
  final _formKey = GlobalKey<FormState>();

  bool obsecure = true;
  bool isloading = false;

  Future<void> loginFun() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() => isloading = true);

    try {
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      DocumentSnapshot userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(userCredential.user!.uid)
          .get();
      if (userDoc.exists) {
        String status = userDoc['userstatus'] ?? '';
        String role = userDoc['role'] ?? '';

        if (status == "Pending") {
          Navigator.push(
              // ignore: use_build_context_synchronously
              context,
              MaterialPageRoute(
                  builder: (context) => const AdminAprovalScreen()));
        } else if (role == 'Needy' || role == 'Donater') {
          Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                  builder: (context) => LocationScreen(role: role)));
        } else {
          ToastMsg().showToast("Invalid role, please contact support.");
        }
      } else {
        ToastMsg().showToast("User data not found.");
      }
    } on FirebaseAuthException catch (e) {
      ToastMsg().showToast(e.message ?? "An unexpected error occurred");
    }

    setState(() => isloading = false);
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;
    final width = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.white,
      body: ModalProgressHUD(
        inAsyncCall: isloading,
        progressIndicator: const Center(child: LoadingBar()),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 40.0),
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Image.asset(
                    'assets/images/1.png',
                    height: height * 0.2,
                    width: width * 0.7,
                  ),
                  const SizedBox(height: 30.0),
                  TextFormField(
                    controller: emailController,
                    focusNode: emailFocus,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    decoration: _inputDecoration("Enter Email"),
                    onFieldSubmitted: (_) =>
                        FocusScope.of(context).requestFocus(passwordFocus),
                  ),
                  const SizedBox(height: 15.0),
                  TextFormField(
                    controller: passwordController,
                    focusNode: passwordFocus,
                    obscureText: obsecure,
                    decoration: _inputDecoration("Enter Password").copyWith(
                      suffixIcon: IconButton(
                        icon: Icon(
                            obsecure ? Icons.visibility_off : Icons.visibility,
                            color: Colors.green),
                        onPressed: () => setState(() => obsecure = !obsecure),
                      ),
                    ),
                    validator: _passwordValidator,
                    onFieldSubmitted: (_) async => await loginFun(),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                          onPressed: () {
                            Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) =>
                                        const ForgetPasswordScreen()));
                          },
                          child: const Text(
                            'Forget Password',
                            style: TextStyle(color: Colors.green),
                          ))
                    ],
                  ),
                  CustomButton(
                    text: 'Login',
                    color: Colors.green,
                    onTap: () async => await loginFun(),
                  ),
                  const SizedBox(height: 30),
                  const Divider(thickness: 1.5),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text("Not a member?",
                          style: TextStyle(fontSize: 16)),
                      TextButton(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => RegisterScreen()),
                        ),
                        child: const Text(
                          "Create an account",
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.green),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      focusColor: Colors.green,
      focusedBorder: OutlineInputBorder(
          borderSide:
              const BorderSide(style: BorderStyle.solid, color: Colors.green),
          borderRadius: BorderRadius.circular(10.0)),
      fillColor: Colors.green.shade100,
      filled: true,
      hintText: hint,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10.0)),
    );
  }

  String? _passwordValidator(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (value.length < 6) return 'Password must be at least 6 characters long';
    return null;
  }
}

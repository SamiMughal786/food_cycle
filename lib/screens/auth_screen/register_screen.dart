import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:food_cycle/resources/componets/custom_button/custom_button.dart';
import 'package:food_cycle/resources/componets/loading_widget/loading_widget.dart';
import 'package:food_cycle/resources/toast_ms/toast_msg.dart';
import 'package:food_cycle/screens/auth_screen/admin_aproval_screen.dart';
import 'package:food_cycle/screens/auth_screen/location_screen.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  _RegisterScreenState createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  bool isloading = false;
  String? _selectedRole;

  Future<void> _registerUser() async {
    if (_formKey.currentState!.validate()) {
      try {
        setState(() {
          isloading = true;
        });

    UserCredential userCredential =
          await _auth.createUserWithfirstnameAndlastname(
          firstName: _firstNameController.text.trim(),
          lastName: _lastNameController.text.trim(),
            );
        
        UserCredential userCredential =
          await _auth.createUserWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );

        FocusScope.of(context).unfocus();
        String uid = userCredential.user!.uid;

        String? donatorId;
        String? needyId;
        if (_selectedRole == 'Needy') {
          needyId = uid;
        } else if (_selectedRole == 'Donater') {
          donatorId = uid;
        }

        // Save user data to Firestore
        await _firestore.collection('users').doc(uid).set({
          'uid': uid,
          'email': _emailController.text.trim(),
          'firstName': _firstNameController.text.trim(),
          'lastName': _lastNameController.text.trim(),
          'phone': _phoneController.text.trim(),
          'role': _selectedRole,
          'donatorId': donatorId ?? '',
          'needyId': needyId ?? '',
          'createdAt': DateTime.now(),
          'userstatus': "Pending",
          'location': "",
          'image': "",
          'rating': 0, // Initial rating value (can be updated later)
        });

        // Check user status
        DocumentSnapshot userDoc =
            await _firestore.collection('users').doc(uid).get();
        String userStatus = userDoc.get('userstatus');

        setState(() {
          isloading = false;
        });

        if (userStatus == "Active") {
          ToastMsg().showToast("Registered Successfully");
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
              builder: (context) => LocationScreen(role: _selectedRole!),
            ),
            (route) => false,
          );
        } else {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => const AdminAprovalScreen()),
            (route) => false,
          );
          ToastMsg().showToast(
              "Your account is pending approval. Please wait for admin approval.");
        }
      } catch (e) {
        setState(() {
          isloading = false;
        });
        ToastMsg().showToast(e.toString());
      }
    }
  }

  InputDecoration _buildInputDecoration(String hintText) {
    return InputDecoration(
      focusColor: Colors.green,
      focusedBorder: OutlineInputBorder(
          borderSide:
              const BorderSide(style: BorderStyle.solid, color: Colors.green),
          borderRadius: BorderRadius.circular(10.0)),
      fillColor: Colors.green.shade100,
      hintText: hintText,
      filled: true,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10.0),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: ModalProgressHUD(
        inAsyncCall: isloading,
        progressIndicator: const Center(child: LoadingBar()),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: ListView(
              children: [
                const Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    BackButton(
                      color: Colors.white,
                      style: ButtonStyle(
                          backgroundColor:
                              WidgetStatePropertyAll(Colors.green)),
                    )
                  ],
                ),
                const Padding(
                  padding: EdgeInsets.all(20.0),
                  child: Center(
                    child: Text(
                      "Set Up Your Account",
                      style: TextStyle(
                          fontSize: 25.0, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                // First Name Field
                TextFormField(
                  controller: _firstNameController,
                  decoration: _buildInputDecoration("Enter First Name"),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Please enter your first name";
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 10),
                // Last Name Field
                TextFormField(
                  controller: _lastNameController,
                  decoration: _buildInputDecoration("Enter Last Name"),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Please enter your last name";
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 10),
                // Email Field
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: _buildInputDecoration("Enter Email"),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Please enter your email address";
                    } else if (!RegExp(
                            r"^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$")
                        .hasMatch(value)) {
                      return "Please enter a valid email address";
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 10),
                // Password Field
                TextFormField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: _buildInputDecoration("Enter Password"),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Please enter your password";
                    } else if (value.length < 6) {
                      return "Password must be at least 6 characters";
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 10),
                // Phone Number Field

                IntlPhoneField(
                  controller: _phoneController,
                  decoration: InputDecoration(
                    focusColor: Colors.green,
                    focusedBorder: OutlineInputBorder(
                        borderSide: const BorderSide(
                            style: BorderStyle.solid, color: Colors.green),
                        borderRadius: BorderRadius.circular(10.0)),
                    filled: true,
                    fillColor: Colors.green.shade100,
                    hintText: 'Phone Number',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.0),
                    ),
                  ),
                  initialCountryCode: 'PK',
                  onChanged: (phone) {},
                ),

                const SizedBox(height: 10),
                // Role Selection Dropdown
                DropdownButtonFormField<String>(
                  value: _selectedRole,
                  items: const [
                    DropdownMenuItem(value: 'Needy', child: Text('Needy')),
                    DropdownMenuItem(value: 'Donater', child: Text('Donater')),
                  ],
                  decoration: _buildInputDecoration("Select Role"),
                  onChanged: (value) {
                    setState(() {
                      _selectedRole = value;
                    });
                  },
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Please select a role";
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                // Register Button
                CustomButton(
                  text: "Register",
                  color: Colors.green,
                  onTap: _registerUser,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

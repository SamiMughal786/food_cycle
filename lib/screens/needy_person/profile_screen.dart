import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:food_cycle/resources/componets/loading_widget/loading_widget.dart';
import 'package:food_cycle/screens/auth_screen/login_screen.dart';
import 'package:food_cycle/screens/needy_person/needy_profile_update.dart';
import 'package:geocoding/geocoding.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';

class NeedyProfileScreen extends StatefulWidget {
  const NeedyProfileScreen({super.key});

  @override
  State<NeedyProfileScreen> createState() => _NeedyProfileScreenState();
}

class _NeedyProfileScreenState extends State<NeedyProfileScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  String address = "Loading address...";
  bool isloading = false;

  @override
  void initState() {
    super.initState();
    _getAddressFromLatLng();
  }

  Future<void> _getAddressFromLatLng() async {
    final String uid = _auth.currentUser?.uid ?? '';
    final userData = await _firestore.collection('users').doc(uid).get();

    if (userData.exists) {
      // Extract location data from Firestore JSON object
      final Map<String, dynamic> location = userData['location'] ?? {};
      double latitude = location['latitude'] ?? 0.0;
      double longitude = location['longitude'] ?? 0.0;

      // Check if latitude and longitude are valid
      if (latitude != 0.0 && longitude != 0.0) {
        try {
          // Perform reverse geocoding
          List<Placemark> placemarks =
              await placemarkFromCoordinates(latitude, longitude);
          if (placemarks.isNotEmpty) {
            Placemark place = placemarks[0];
            setState(() {
              address =
                  "${place.street}, ${place.locality}, ${place.administrativeArea}, ${place.country}";
            });
          } else {
            setState(() {
              address = "No address found";
            });
          }
        } catch (e) {
          setState(() {
            address = "Failed to get address";
          });
          print("Error in reverse geocoding: $e");
        }
      } else {
        setState(() {
          address = "Invalid coordinates";
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final User? currentUser = _auth.currentUser;
    final String uid = currentUser?.uid ?? '';

    // Immediate redirect if UID is empty
    if (uid.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const LoginScreen()),
          (route) => false,
        );
      });
      return const SizedBox.shrink(); // Return empty widget while redirecting
    }

    return ModalProgressHUD(
      inAsyncCall: isloading,
      progressIndicator: const LoadingBar(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            "Profile Screen",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          backgroundColor: Colors.green,
        ),
        body: StreamBuilder<DocumentSnapshot>(
          stream: _firestore.collection('users').doc(uid).snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                  child: CircularProgressIndicator(
                color: Colors.green,
              ));
            }

            if (snapshot.hasError) {
              return const Center(child: Text("An error occurred"));
            }

            if (!snapshot.hasData || !snapshot.data!.exists) {
              return const Center(child: Text("User data not found"));
            }

            final userData = snapshot.data!;
            final String firstName = userData['firstName'] ?? '';
            final String lastName = userData['lastName'] ?? '';
            final String email = userData['email'] ?? '';
            final String phone = userData['phone'] ?? '';
            final String role = userData['role'] ?? '';

            final String imageUrl = userData['image'] ?? '';

            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundImage: imageUrl.isNotEmpty
                        ? NetworkImage(imageUrl)
                        : const NetworkImage(
                            "https://cdn4.iconfinder.com/data/icons/evil-icons-user-interface/64/avatar-512.png"),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    "$firstName $lastName",
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    email,
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "+92$phone",
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Expanded(
                    child: ListView(
                      children: [
                        ListTile(
                          leading: const Icon(
                            Icons.location_on,
                            color: Colors.green,
                          ),
                          title: const Text(
                            "Address",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Text(address),
                        ),
                        ListTile(
                          onTap: () {
                            Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) => NeedyProfileUpdate(
                                          uid: uid,
                                        )));
                          },
                          leading: const Icon(
                            Icons.edit_square,
                            color: Colors.green,
                          ),
                          title: const Text("Update Profile",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                              )),
                        ),
                        ListTile(
                          leading: const Icon(
                            Icons.type_specimen,
                            color: Colors.green,
                          ),
                          title: const Text("Account Type",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                              )),
                          subtitle: Text(role),
                        ),
                        ListTile(
                          leading: const Icon(
                            Icons.logout,
                            color: Colors.green,
                          ),
                          title: const Text("Log Out",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                              )),
                          onTap: () async {
                            await _auth.signOut();
                            Navigator.of(context).pop();
                            Navigator.pushAndRemoveUntil(
                                context,
                                MaterialPageRoute(
                                    builder: (context) => const LoginScreen()),
                                (route) => false);
                          },
                        ),
                        ListTile(
                            leading: const Icon(
                              Icons.delete,
                              color: Colors.red,
                            ),
                            title: const Text("Delete Account",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.red,
                                )),
                            onTap: () async {
                              showDialog(
                                  context: context,
                                  builder: (context) => AlertDialog(
                                        backgroundColor: Colors.black,
                                        title: const Text(
                                          "Confirm Delete",
                                          style: TextStyle(color: Colors.white),
                                        ),
                                        content: const Text(
                                          "Are you sure you want to delete your account?",
                                          style: TextStyle(color: Colors.white),
                                        ),
                                        actions: [
                                          TextButton(
                                            style: TextButton.styleFrom(
                                                foregroundColor: Colors.green,
                                                overlayColor: Colors.green),
                                            onPressed: () {
                                              Navigator.pop(
                                                  context); // Close dialog
                                            },
                                            child: const Text(
                                              "Cancel",
                                              style: TextStyle(
                                                  color: Colors.green),
                                            ),
                                          ),
                                          TextButton(
                                            style: TextButton.styleFrom(
                                              foregroundColor: Colors.red,
                                              overlayColor:
                                                  Colors.red.withOpacity(0.2),
                                            ),
                                            onPressed: () async {
                                              Navigator.pop(
                                                  context); // Close dialog

                                              try {
                                                await deleteUserAndData(
                                                    uid, context);
                                              } catch (e) {
                                                setState(() {
                                                  isloading = false;
                                                });
                                                ScaffoldMessenger.of(context)
                                                    .showSnackBar(
                                                  SnackBar(
                                                      content: Text(
                                                          "Failed to delete account: $e")),
                                                );
                                              }
                                            },
                                            child: const Text(
                                              "OK",
                                              style:
                                                  TextStyle(color: Colors.red),
                                            ),
                                          ),
                                        ],
                                      ));
                            }),
                        const SizedBox(height: 20.0),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> deleteUserAndData(String uid, BuildContext context) async {
    try {
      setState(() {
        isloading = true;
      });

      await FirebaseFirestore.instance.collection('users').doc(uid).delete();
      await FirebaseAuth.instance.currentUser?.delete();

      setState(() {
        isloading = false;
      });
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    } catch (e) {
      setState(() {
        isloading = false;
      });
      rethrow;
    }
  }
}

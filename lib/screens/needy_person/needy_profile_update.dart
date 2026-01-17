import 'dart:convert';
import 'dart:io';
import 'package:food_cycle/resources/componets/loading_widget/loading_widget.dart';
import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:food_cycle/resources/componets/custom_button/custom_button.dart';
import 'package:image_picker/image_picker.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';

class NeedyProfileUpdate extends StatefulWidget {
  final String uid;

  const NeedyProfileUpdate({super.key, required this.uid});

  @override
  State<NeedyProfileUpdate> createState() => _NeedyProfileUpdateState();
}

class _NeedyProfileUpdateState extends State<NeedyProfileUpdate> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _mobile = TextEditingController();
  bool isloading = false;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  File? _selectedImage;
  String? _uploadedImageUrl;
  String? _existingImageUrl;

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _fetchUserData();
  }

  // Fetch existing user data from Firestore
  Future<void> _fetchUserData() async {
    try {
      final userDoc =
          await _firestore.collection('users').doc(widget.uid).get();

      if (userDoc.exists) {
        final data = userDoc.data();
        if (data != null) {
          _nameController.text = data['firstName'] ?? '';
          _lastNameController.text = data['lastName'] ?? '';
          _existingImageUrl = data['image'] ?? '';
          _mobile.text = data['phone'] ?? '';
          setState(() {}); // Update the UI
        }
      }
    } catch (e) {
      print("Error fetching user data: $e");
    }
  }

  // ImageKit upload function (same as before)
  Future<String?> uploadFileToImageKit(File file, String fileName) async {
    const String imageKitUrl = "https://upload.imagekit.io/api/v1/files/upload";
    const String publicApiKey =
        "private_54sywIDgv2WQFF01+kWU5HIRkpc="; // Replace with your key.

    try {
      final request = http.MultipartRequest("POST", Uri.parse(imageKitUrl));
      request.fields['fileName'] = fileName;
      request.fields['folder'] = "/uploads";
      request.fields['useUniqueFileName'] = "true";
      request.headers['Authorization'] =
          'Basic ${base64Encode(utf8.encode("$publicApiKey:"))}';

      request.files.add(await http.MultipartFile.fromPath('file', file.path));

      final response = await request.send();
      if (response.statusCode == 200) {
        final responseBody = await response.stream.bytesToString();
        final decodedResponse = json.decode(responseBody);
        return decodedResponse['url'];
      } else {
        throw Exception("Failed to upload file: ${response.reasonPhrase}");
      }
    } catch (e) {
      print("ImageKit Upload Error: $e");
      return null;
    }
  }

  // Select image
  Future<void> _pickImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path);
      });
    }
  }

  // Update Firestore profile
  Future<void> _updateProfile() async {
    try {
      setState(() {
        isloading = true;
      });

      // Upload the image if selected
      if (_selectedImage != null) {
        _uploadedImageUrl =
            await uploadFileToImageKit(_selectedImage!, "profile_image");
      }

      // Update Firestore
      await _firestore.collection('users').doc(widget.uid).update(
        {
          'firstName': _nameController.text.trim(),
          'lastName': _lastNameController.text.trim(),
          'image': _uploadedImageUrl ?? _existingImageUrl ?? "",
          'phone': _mobile.text.trim(),
        },
      );

      _nameController.clear();
      _lastNameController.clear();
      _mobile.clear();

      setState(() {
        _selectedImage = null;
        isloading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Profile updated!")),
      );
    } catch (e) {
      setState(() {
        isloading = false;
      });
      print("Error updating profile: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to update profile.")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ModalProgressHUD(
      inAsyncCall: isloading,
      progressIndicator: const LoadingBar(),
      child: Scaffold(
        bottomSheet: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Container(
            decoration:
                BoxDecoration(borderRadius: BorderRadius.circular(10.0)),
            height: 60,
            child: CustomButton(
              text: "Update Profile",
              color: Colors.green,
              onTap: _updateProfile,
            ),
          ),
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    BackButton(
                      color: Colors.white,
                      onPressed: () => Navigator.pop(context),
                      style: const ButtonStyle(
                        backgroundColor: WidgetStatePropertyAll(Colors.green),
                      ),
                    )
                  ],
                ),
                GestureDetector(
                  onTap: _pickImage,
                  child: CircleAvatar(
                    backgroundColor: Colors.green.shade100,
                    radius: 70,
                    backgroundImage: _selectedImage != null
                        ? FileImage(_selectedImage!)
                        : (_existingImageUrl != null &&
                                _existingImageUrl!.isNotEmpty
                            ? NetworkImage(_existingImageUrl!)
                            : null),
                    child: (_selectedImage == null &&
                            (_existingImageUrl == null ||
                                _existingImageUrl!.isEmpty))
                        ? const Icon(
                            Icons.camera_alt,
                            color: Colors.green,
                            size: 35,
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: 10.0),
                TextFormField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    focusColor: Colors.green,
                    focusedBorder: OutlineInputBorder(
                        borderSide: const BorderSide(
                            style: BorderStyle.solid, color: Colors.green),
                        borderRadius: BorderRadius.circular(10.0)),
                    fillColor: Colors.green.shade100,
                    hintText: 'Enter First Name',
                    filled: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.0),
                    ),
                  ),
                ),
                const SizedBox(height: 10.0),
                TextFormField(
                  controller: _lastNameController,
                  decoration: InputDecoration(
                    focusColor: Colors.green,
                    focusedBorder: OutlineInputBorder(
                        borderSide: const BorderSide(
                            style: BorderStyle.solid, color: Colors.green),
                        borderRadius: BorderRadius.circular(10.0)),
                    fillColor: Colors.green.shade100,
                    hintText: 'Enter Last Name',
                    filled: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.0),
                    ),
                  ),
                ),
                const SizedBox(height: 10.0),
                TextFormField(
                  controller: _mobile,
                  decoration: InputDecoration(
                    focusColor: Colors.green,
                    focusedBorder: OutlineInputBorder(
                        borderSide: const BorderSide(
                            style: BorderStyle.solid, color: Colors.green),
                        borderRadius: BorderRadius.circular(10.0)),
                    fillColor: Colors.green.shade100,
                    hintText: 'Enter Mobile Number',
                    filled: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.0),
                    ),
                  ),
                ),
                const SizedBox(height: 10.0),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

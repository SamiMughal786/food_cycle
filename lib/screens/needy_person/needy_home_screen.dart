import 'package:carousel_slider/carousel_slider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:food_cycle/resources/constants/appimages.dart';
import 'package:food_cycle/screens/needy_person/filteration/filter_screen.dart';
import 'package:food_cycle/screens/needy_person/items_details_checking.dart';
import 'package:food_cycle/screens/needy_person/view_catagories_screen.dart';
import 'package:geocoding/geocoding.dart';

final List<String> carouselImages = [
  "https://quotefancy.com/media/wallpaper/3840x2160/7832376-Robin-Norwood-Quote-Hungry-people-make-poor-shoppers.jpg",
  "https://www.brainyquote.com/photos_tr/en/a/adlaistevensoni/137732/adlaistevensoni1.jpg",
  "https://quotefancy.com/media/wallpaper/3840x2160/7832376-Robin-Norwood-Quote-Hungry-people-make-poor-shoppers.jpg",
  "https://quotefancy.com/media/wallpaper/3840x2160/6417271-Lemony-Snicket-Quote-Hungry-people-should-be-fed-It-takes-some.jpg",
];

class NeedyHomeScreen extends StatefulWidget {
  const NeedyHomeScreen({super.key});

  @override
  State<NeedyHomeScreen> createState() => _NeedyHomeScreenState();
}

class _NeedyHomeScreenState extends State<NeedyHomeScreen> {
  final List<Map<String, String>> foodCategories = [
    {
      'name': 'Chicken',
      'imageUrl':
          'https://images.pexels.com/photos/616354/pexels-photo-616354.jpeg?auto=compress&cs=tinysrgb&w=1260&h=750&dpr=1'
    },
    {
      'name': 'Rice',
      'imageUrl':
          'https://images.pexels.com/photos/3727196/pexels-photo-3727196.jpeg?auto=compress&cs=tinysrgb&w=1260&h=750&dpr=1'
    },
    {
      'name': 'Bread',
      'imageUrl':
          'https://images.pexels.com/photos/166021/pexels-photo-166021.jpeg?auto=compress&cs=tinysrgb&w=1260&h=750&dpr=1'
    },
    {
      'name': 'Fruits',
      'imageUrl':
          'https://images.pexels.com/photos/1132047/pexels-photo-1132047.jpeg?auto=compress&cs=tinysrgb&w=1260&h=750&dpr=1'
    },
    {
      'name': 'Vegetables',
      'imageUrl':
          'https://images.pexels.com/photos/406152/pexels-photo-406152.jpeg?auto=compress&cs=tinysrgb&w=1260&h=750&dpr=1'
    },
  ];
  String selectedCategory = ""; // To store selected category
  final TextEditingController searchController = TextEditingController();
  String searchText = "";
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.green,
        automaticallyImplyLeading: false,
        actions: [
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: IconButton(
              onPressed: () {},
              icon: const Icon(
                Icons.notifications,
                color: Colors.white,
                size: 35.0,
              ),
            ),
          )
        ],
        title: Row(
          children: [
            Image.asset(
              'assets/images/1.png', // Replace with your logo in assets
              width: 40,
              height: 40,
            ),
            const Text(
              'FoodCycle',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 23,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                children: [
                  Expanded(
                    flex: 5,
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: TextField(
                        controller: searchController,
                        onChanged: (value) {
                          setState(() {
                            searchText = value;
                          });
                        },
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius:
                                BorderRadius.all(Radius.circular(8.0)),
                          ),
                          hintText: 'Search',
                          hintStyle: TextStyle(
                            color: Colors.grey, // Hint text color
                            fontStyle: FontStyle.italic,
                          ),
                          suffixIcon:
                              Icon(Icons.search), // Icon after the input
                          contentPadding: EdgeInsets.symmetric(
                              vertical: 15, horizontal: 10),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: IconButton(
                      icon: const Icon(Icons.settings_input_component_outlined,
                          color: Colors.green),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const FilterSearchScreen()),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            CarouselSlider(
              items: carouselImages.map((imageUrl) {
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    image: DecorationImage(
                      image: NetworkImage(imageUrl),
                      fit: BoxFit.cover,
                    ),
                  ),
                );
              }).toList(),
              options: CarouselOptions(
                height: 120,
                enlargeCenterPage: true,
                autoPlay: true,
                aspectRatio: 16 / 9,
                autoPlayCurve: Curves.fastOutSlowIn,
                enableInfiniteScroll: true,
                autoPlayAnimationDuration: const Duration(seconds: 2),
                viewportFraction: 0.8,
              ),
            ),
            const Padding(
              padding: EdgeInsets.all(8.0),
              child: Text(
                'Food Category',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  children: foodCategories.map((category) {
                    selectedCategory == category['name'];
                    return InkWell(
                      onTap: () {
                        setState(() {
                          selectedCategory = category['name']!;
                        });
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => ViewCategoriesScreen(
                                      categoryName: selectedCategory,
                                    )));
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          children: [
                            CircleAvatar(
                              radius: 35,
                              backgroundImage:
                                  NetworkImage(category['imageUrl']!),
                            ),
                            const SizedBox(height: 5),
                            Text(category['name']!),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.all(8.0),
              child: Text(
                "All Donation's",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            StreamBuilder(
                stream: FirebaseFirestore.instance
                    .collection('donations')
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                        child: CircularProgressIndicator(
                      color: Colors.green,
                    ));
                  }

                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Center(child: Text("No donations available."));
                  }
                  final allDonations = snapshot.data!.docs;
                  final filteredDonations = allDonations.where((doc) {
                    final data = doc.data();
                    final foodItem =
                        data['foodItem']?.toString().toLowerCase() ?? '';
                    return foodItem.contains(searchText.toLowerCase());
                  }).toList();

                  return Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        StreamBuilder(
                          stream: FirebaseFirestore.instance
                              .collection('donations')
                              .snapshots(),
                          builder: (context, snapshot) {
                            if (snapshot.connectionState ==
                                ConnectionState.waiting) {
                              return const Center(
                                  child: CircularProgressIndicator(
                                color: Colors.green,
                              ));
                            }

                            if (!snapshot.hasData ||
                                snapshot.data!.docs.isEmpty) {
                              return const Center(
                                  child: Text("No donations available."));
                            }

                            // final List<DocumentSnapshot> donations =
                            //     snapshot.data!.docs;

                            return ListView.builder(
                              itemCount: filteredDonations.length,
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemBuilder: (context, index) {
                                // final donation =
                                //     donations[index].data() as Map<String, dynamic>;
                                final donation =
                                    filteredDonations[index].data();
                                final String imageUrl =
                                    donation['imageUrl'] ?? '';
                                final String foodItem =
                                    donation['foodItem'] ?? 'Unknown Item';
                                final String foodQuantity =
                                    donation['quantity'] ?? 'Unknown Quantity';
                                final String description =
                                    donation['description'] ?? 'No description';
                                final String foodStatus =
                                    donation['foodType'] ?? 'Unknown Type';
                                final String uid =
                                    donation['uid'] ?? 'Unknown Type';
                                final String pickingTime =
                                    donation['startTime'] ?? 'Not specified';
                                final String endTime =
                                    donation['endTime'] ?? 'Not specified';

                                return StreamBuilder(
                                  stream: FirebaseFirestore.instance
                                      .collection('users')
                                      .doc(uid)
                                      .snapshots(),
                                  builder: (context, userSnapshot) {
                                    if (userSnapshot.connectionState ==
                                        ConnectionState.waiting) {
                                      return const Center(
                                          child: CircularProgressIndicator(
                                        color: Colors.green,
                                      ));
                                    }

                                    if (!userSnapshot.hasData ||
                                        !userSnapshot.data!.exists) {
                                      return const ListTile(
                                        title: Text("Unknown Donator"),
                                        subtitle: Text("User data not found."),
                                      );
                                    }

                                    final userData = userSnapshot.data!.data()
                                        as Map<String, dynamic>;
                                    final String donatorName =
                                        "${userData['firstName'] ?? ''} ${userData['lastName'] ?? ''}"
                                            .trim();
                                    final String donatorImage =
                                        userData['image'] ?? '';
                                    final Map<String, dynamic> location =
                                        userData['location'] ?? {};
                                    double latitude =
                                        location['latitude'] ?? 0.0;
                                    double longitude =
                                        location['longitude'] ?? 0.0;
                                    return GestureDetector(
                                      onTap: () async {
                                        String address =
                                            await getAddressFromLatLng(
                                                latitude, longitude);
                                        Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                                builder: (context) =>
                                                    DetailsScreen(
                                                      description: description,
                                                      donatername: donatorName,
                                                      donationId: donation[
                                                              'donationid'] ??
                                                          "",
                                                      endtime: endTime,
                                                      foodstatus: foodStatus,
                                                      images: imageUrl,
                                                      itemname: donation[
                                                              'foodItem'] ??
                                                          "",
                                                      km: donation['distance']
                                                              is int
                                                          ? donation['distance']
                                                          : 0,
                                                      location: address,
                                                      pickingtime: donation[
                                                              'startTime'] ??
                                                          "",
                                                      quantity: donation[
                                                              'quantity'] ??
                                                          "",
                                                    )));
                                      },
                                      child: Card(
                                        color: Colors.green.shade100,
                                        margin: const EdgeInsets.symmetric(
                                            vertical: 8, horizontal: 10),
                                        shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(12)),
                                        elevation: 4,
                                        child: Padding(
                                          padding: const EdgeInsets.all(12.0),
                                          child: Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              ClipRRect(
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                                child: Container(
                                                  height: 80,
                                                  width: 80,
                                                  decoration: BoxDecoration(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            8),
                                                  ),
                                                  child: Image.network(
                                                    imageUrl.isEmpty
                                                        ? Appimages.noImage
                                                        : imageUrl,
                                                    fit: BoxFit.cover,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 12),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      foodItem,
                                                      style: const TextStyle(
                                                          fontSize: 18,
                                                          fontWeight:
                                                              FontWeight.bold),
                                                    ),
                                                    const SizedBox(height: 5),
                                                    Text(
                                                      "Quantity: $foodQuantity",
                                                      style: const TextStyle(
                                                          fontSize: 14,
                                                          color:
                                                              Colors.black54),
                                                    ),
                                                    Text(
                                                      "Type: $foodStatus",
                                                      style: const TextStyle(
                                                          fontSize: 14,
                                                          color:
                                                              Colors.black54),
                                                    ),
                                                    Text(
                                                      "Available: $pickingTime - $endTime",
                                                      style: const TextStyle(
                                                          fontSize: 14,
                                                          color:
                                                              Colors.black54),
                                                    ),
                                                    const SizedBox(height: 8),
                                                    Row(
                                                      children: [
                                                        CircleAvatar(
                                                          radius: 15,
                                                          backgroundImage:
                                                              NetworkImage(
                                                                  donatorImage),
                                                        ),
                                                        const SizedBox(
                                                            width: 8),
                                                        Text(
                                                          donatorName,
                                                          style: const TextStyle(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold),
                                                        ),
                                                      ],
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                );
                              },
                            );
                          },
                        ),
                      ],
                    ),
                  );
                }),
          ],
        ),
      ),
    );
  }

  Future<String> getAddressFromLatLng(double lat, double lng) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(lat, lng);

      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];
        return "${place.locality}, ${place.administrativeArea}, ${place.country}";
      }
    } catch (e) {
      print("Error: $e");
    }
    return "Address not found";
  }
}




//  var allDonations = snapshot.data!.docs;

//             var filteredDonations = selectedCategory == null
//                 ? allDonations
//                 : allDonations.where((doc) {
//                     return doc['foodItem'] == selectedCategory;
//                   }).toList();

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:food_cycle/resources/constants/app_textstyle.dart';
import 'package:food_cycle/screens/needy_person/items_details_checking.dart';
import 'package:geocoding/geocoding.dart';

class ViewCategoriesScreen extends StatelessWidget {
  final String categoryName;

  const ViewCategoriesScreen({super.key, required this.categoryName});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          categoryName,
          style: const TextStyle(
              fontWeight: FontWeight.bold, fontSize: 20, color: Colors.white),
        ),
        backgroundColor: Colors.green,
      ),
      body: StreamBuilder(
        stream: FirebaseFirestore.instance
            .collection('donations')
            .where('foodItem', isEqualTo: categoryName)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
                child: CircularProgressIndicator(
              color: Colors.green,
            ));
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
                child: Text(
              "No donations available for this category.",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ));
          }

          var donations = snapshot.data!.docs;

          return GridView.builder(
            padding: const EdgeInsets.all(10),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, // Two items per row
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 0.65,
            ),
            itemCount: donations.length,
            itemBuilder: (context, index) {
              var donation = donations[index].data();

              return FutureBuilder(
                  future: FirebaseFirestore.instance
                      .collection("users")
                      .doc(donation['uid'])
                      .get(),
                  builder: (context, userssnapshot) {
                    if (userssnapshot.connectionState ==
                        ConnectionState.waiting) {
                      return const Center(
                          child: CircularProgressIndicator(
                        color: Colors.green,
                      ));
                    }
                    if (!userssnapshot.hasData ||
                        userssnapshot.data!.data()!.isEmpty) {
                      return const Center(
                          child: Text("No user found",
                              style: TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold)));
                    }
                    final userData =
                        userssnapshot.data!.data() as Map<String, dynamic>;
                    final String donatorName =
                        "${userData['firstName'] ?? ''} ${userData['lastName'] ?? ''}"
                            .trim();
                    final Map<String, dynamic> location =
                        userData['location'] ?? {};
                    double latitude = location['latitude'] ?? 0.0;
                    double longitude = location['longitude'] ?? 0.0;

                    return GestureDetector(
                      onTap: () async {
                        String address =
                            await getAddressFromLatLng(latitude, longitude);
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => DetailsScreen(
                                      description: donation['description'],
                                      donatername: donatorName,
                                      donationId: donation['donationid'] ?? "",
                                      endtime: donation['endTime'] ?? "",
                                      foodstatus:
                                          donation['donationStatus'] ?? "",
                                      images: donation['imageUrl'] ?? "",
                                      itemname: donation['foodItem'] ?? "",
                                      km: donation['distance'] is int
                                          ? donation['distance']
                                          : 0,
                                      location: address,
                                      pickingtime: donation['startTime'] ?? "",
                                      quantity: donation['quantity'] ?? "",
                                    )));
                      },
                      child: Card(
                        elevation: 5,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: const BorderRadius.only(
                                  topLeft: Radius.circular(15),
                                  topRight: Radius.circular(15)),
                              child: Image.network(
                                donation['imageUrl'],
                                height: 120,
                                width: double.infinity,
                                fit: BoxFit.cover,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    donation['foodItem'] ?? "Unknown",
                                    style: AppTextstyle()
                                        .commontextstylebalckcolor
                                        .copyWith(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "Type: ${donation['foodType']}",
                                    style: TextStyle(
                                        fontSize: 14, color: Colors.grey[700]),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "Time: ${donation['startTime']} - ${donation['endTime']}",
                                    style: const TextStyle(
                                        fontSize: 14, color: Colors.green),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  });
            },
          );
        },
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

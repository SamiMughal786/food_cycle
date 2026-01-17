import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:food_cycle/screens/needy_person/needy_chat_screen/needy_chat_screen.dart';
import 'package:food_cycle/screens/show-location/show_polyline.dart';

class NeedyActiveDonation extends StatefulWidget {
  const NeedyActiveDonation({super.key});

  @override
  State<NeedyActiveDonation> createState() => _NeedyActiveDonationState();
}

class _NeedyActiveDonationState extends State<NeedyActiveDonation> {
  final String currentUserId = FirebaseAuth.instance.currentUser!.uid;

  Future<Map<String, dynamic>?> fetchUserData(String userId) async {
    try {
      DocumentSnapshot userSnapshot = await FirebaseFirestore.instance
          .collection("users")
          .doc(userId)
          .get();
      return userSnapshot.data() as Map<String, dynamic>?;
    } catch (e) {
      debugPrint("Error fetching user data: $e");
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          "Active Donations",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.green,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('donations')
            .where('donationStatus', isEqualTo: 'active')
            .where('activeuseruid', isEqualTo: currentUserId)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return _buildShimmerList();
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                "No active donations available.",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            );
          }

          final activeDonations = snapshot.data!.docs;

          return ListView.builder(
            itemCount: activeDonations.length,
            padding: const EdgeInsets.all(10),
            itemBuilder: (context, index) {
              final donation = activeDonations[index];
              return FutureBuilder<Map<String, dynamic>?>(
                future: fetchUserData(donation['uid']),
                builder: (context, userSnapshot) {
                  if (userSnapshot.connectionState == ConnectionState.waiting) {
                    return _buildShimmerEffect();
                  }

                  if (userSnapshot.data == null) {
                    return const SizedBox.shrink();
                  }

                  final userData = userSnapshot.data!;
                  final String donatorName =
                      "${userData['firstName'] ?? ''} ${userData['lastName'] ?? ''}";
                  return DonationCard(
                    donation: donation,
                    donatorName: donatorName,
                    donatorImage: userData['image'] ?? '',
                    needyUid: currentUserId,
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildShimmerList() {
    return ListView.builder(
      itemCount: 5,
      padding: const EdgeInsets.all(10),
      itemBuilder: (context, index) {
        return _buildShimmerEffect();
      },
    );
  }

  Widget _buildShimmerEffect() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Shimmer.fromColors(
        baseColor: Colors.grey.shade300,
        highlightColor: Colors.grey.shade100,
        child: Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10.0),
          ),
          elevation: 3,
          child: Padding(
            padding: const EdgeInsets.all(10.0),
            child: Row(
              children: [
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: Colors.grey,
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                          height: 20,
                          width: double.infinity,
                          color: Colors.grey),
                      const SizedBox(height: 5),
                      Container(height: 15, width: 100, color: Colors.grey),
                      const SizedBox(height: 5),
                      Container(height: 15, width: 50, color: Colors.grey),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class DonationCard extends StatelessWidget {
  final QueryDocumentSnapshot donation;
  final String donatorName;
  final String donatorImage;
  final String needyUid;

  const DonationCard({
    super.key,
    required this.donation,
    required this.donatorName,
    required this.donatorImage,
    required this.needyUid,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10.0),
      ),
      elevation: 5,
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10.0),
              child: Image.network(
                donation['imageUrl'],
                width: 100,
                height: 100,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  width: 100,
                  height: 100,
                  color: Colors.grey.shade300,
                  child: const Icon(Icons.error, color: Colors.red),
                ),
              ),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    donation['foodItem'],
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    "Donor:  $donatorName",
                    style: const TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.amber,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ItemsDetailsChecking(
                                donatorId: donation['uid'],
                                images: donation['imageUrl'],
                                itemname: donation['foodItem'],
                                needyId: needyUid,
                              ),
                            ),
                          );
                        },
                        child: const Text(
                          "Location",
                          style: TextStyle(color: Colors.black),
                        ),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => NeedyChatScreen(
                                donaterimage: donatorImage,
                                donatername: donatorName,
                                donatorUid: donation['uid'],
                                needyUid: needyUid,
                              ),
                            ),
                          );
                        },
                        child: const Text(
                          "Chat",
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:food_cycle/screens/needy_person/items_details_checking.dart';
import 'package:geocoding/geocoding.dart';

class FilterSearchScreen extends StatefulWidget {
  const FilterSearchScreen({super.key});

  @override
  State<FilterSearchScreen> createState() => _FilterSearchScreenState();
}

class _FilterSearchScreenState extends State<FilterSearchScreen> {
  List<DocumentSnapshot> filteredDonations = [];

  Future<void> _openFilterDialog() async {
    final filters = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => const FilterDialog(),
    );

    if (filters != null) {
      try {
        print("🔍 Filters applied: $filters");

        final query = FirebaseFirestore.instance
            .collection('donations')
            .where('foodType', isEqualTo: filters['foodType'])
            .where('deliveryType', isEqualTo: filters['deliveryType'])
            .where('distance', isEqualTo: filters['distance']);

        final result = await query.get();

        setState(() {
          filteredDonations = result.docs;
        });

        print("✅ ${result.docs.length} results found");
      } catch (e) {
        print("🔥 Firestore query failed: $e");
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text("Failed to fetch data. Check filter values.")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_alt),
            onPressed: _openFilterDialog,
          )
        ],
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          "Donation Filter Search",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.green,
      ),
      body: filteredDonations.isEmpty
          ? const Center(child: Text("No results yet."))
          : ListView.builder(
              itemCount: filteredDonations.length,
              itemBuilder: (context, index) {
                final data =
                    filteredDonations[index].data() as Map<String, dynamic>;

                final foodItem = data['foodItem'] ?? 'Unnamed Food';
                final foodType = data['foodType'] ?? 'Unknown';
                final deliveryType = data['deliveryType'] ?? 'Unknown';
                final distance = data['distance'] ?? 'N/A';
                final uid = data['uid'] ?? 'N/A';
                final imageUrl = data['imageUrl'] ?? ''; // Image URL
                final donationStatus =
                    data['donationStatus'] ?? ''; // Donation status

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

                      if (!userSnapshot.hasData || !userSnapshot.data!.exists) {
                        return const ListTile(
                          title: Text("Unknown Donator"),
                          subtitle: Text("User data not found."),
                        );
                      }
                      final userData =
                          userSnapshot.data!.data() as Map<String, dynamic>;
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
                                        description: data['description'],
                                        donatername: donatorName,
                                        donationId: data['donationid'] ?? "",
                                        endtime: data['endTime'],
                                        foodstatus: foodType,
                                        images: imageUrl,
                                        itemname: data['foodItem'] ?? "",
                                        km: distance is int
                                            ? data['distance']
                                            : 0,
                                        location: address,
                                        pickingtime: data['startTime'] ?? "",
                                        quantity: data['quantity'] ?? "",
                                      )));
                        },
                        child: Card(
                          margin: const EdgeInsets.all(8),
                          elevation: 5,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.all(16),
                            leading: imageUrl.isNotEmpty
                                ? Image.network(
                                    imageUrl,
                                    width: 60,
                                    height: 60,
                                    fit: BoxFit.cover,
                                  )
                                : const Icon(Icons.food_bank,
                                    size: 60, color: Colors.green),
                            title: Text(
                              foodItem,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            subtitle: Text(
                              'Type: $foodType | Distance: $distance km | Delivery: $deliveryType',
                              style: const TextStyle(fontSize: 14),
                            ),
                            trailing: donationStatus.isNotEmpty
                                ? Text(
                                    donationStatus,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: donationStatus == 'Completed'
                                          ? Colors.blue
                                          : donationStatus == 'active'
                                              ? Colors.green
                                              : Colors.red,
                                    ),
                                  )
                                : null,
                          ),
                        ),
                      );
                    });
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

class FilterDialog extends StatefulWidget {
  const FilterDialog({super.key});

  @override
  State<FilterDialog> createState() => _FilterDialogState();
}

class _FilterDialogState extends State<FilterDialog> {
  double _maxDistance = 5;
  String _selectedFoodType = "Fresh";
  String _selectedDeliveryType = "Delivery";

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("Filter Donations"),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Max Distance (km)",
                style: TextStyle(fontWeight: FontWeight.bold)),
            Slider(
              value: _maxDistance,
              min: 0,
              max: 15,
              divisions: 15,
              label: "${_maxDistance.round()} km",
              activeColor: Colors.green,
              onChanged: (value) {
                setState(() {
                  _maxDistance = value;
                });
              },
            ),
            const SizedBox(height: 12),
            const Text("Food Type",
                style: TextStyle(fontWeight: FontWeight.bold)),
            Wrap(
              spacing: 8,
              children: ["Fresh", "Frozen", "Canned", "Else"]
                  .map((type) => ChoiceChip(
                        selectedColor: Colors.green.shade200,
                        label: Text(type),
                        selected: _selectedFoodType == type,
                        onSelected: (_) {
                          setState(() {
                            _selectedFoodType = type;
                          });
                        },
                      ))
                  .toList(),
            ),
            const SizedBox(height: 12),
            const Text("Delivery Type",
                style: TextStyle(fontWeight: FontWeight.bold)),
            Wrap(
              spacing: 8,
              children: ["Delivery", "Pickup"]
                  .map((method) => ChoiceChip(
                        selectedColor: Colors.green.shade200,
                        label: Text(method),
                        selected: _selectedDeliveryType == method,
                        onSelected: (_) {
                          setState(() {
                            _selectedDeliveryType = method;
                          });
                        },
                      ))
                  .toList(),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Cancel", style: TextStyle(color: Colors.red)),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.pop(context, {
              "distance": _maxDistance,
              "foodType": _selectedFoodType,
              "deliveryType": _selectedDeliveryType,
            });
          },
          style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
          child: const Text(
            "Apply",
            style: TextStyle(color: Colors.white),
          ),
        ),
      ],
    );
  }
}

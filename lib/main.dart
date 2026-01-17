import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:food_cycle/admin_panel/donations/all_donations.dart';
import 'package:food_cycle/admin_panel/pending_users/pending_users.dart';
import 'package:food_cycle/admin_panel/web_main_screen.dart';
import 'package:food_cycle/firebase_options.dart';
import 'package:food_cycle/screens/needy_person/complete_donation/complete_donation_screen.dart';
import 'package:food_cycle/screens/needy_person/needy_active_donation.dart';
import 'package:food_cycle/screens/splash_screen/splash_screen.dart';

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  const AndroidInitializationSettings initializationSettingsAndroid =
      AndroidInitializationSettings('@mipmap/ic_launcher');

  const InitializationSettings initializationSettings = InitializationSettings(
    android: initializationSettingsAndroid,
  );

  await flutterLocalNotificationsPlugin.initialize(
    initializationSettings,
    onDidReceiveNotificationResponse: (NotificationResponse response) {
      String? payload = response.payload;

      if (navigatorKey.currentState != null) {
        switch (payload) {
          case 'Completed':
            navigatorKey.currentState!.pushNamed('/completedScreen');
            break;
          case 'Active':
            navigatorKey.currentState!.pushNamed('/activeScreen');
            break;
          default:
            navigatorKey.currentState!.pushNamed('/defaultScreen');
        }
      }
    },
  );

  runApp(const MyApp());

 
  listenForCompletedDonations();
  listenForUploadDonations();
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      routes: {
        WebMainScreen.id: (context) => const WebMainScreen(),
        PendingUsers.id: (context) => const PendingUsers(),
        AllDonations.id: (context) => const AllDonations(),
        '/activeScreen': (context) => const NeedyActiveDonation(),
        '/completedScreen': (context) => const CompleteDonationScreen(),
      },
      home: kIsWeb ? const WebMainScreen() : const SplashScreen(),
    );
  }
}

// 👇 Function to show local notification
Future<void> showLocalNotification(String foodItem) async {
  const androidDetails = AndroidNotificationDetails(
    'donation_channel_id',
    'Donation Notifications',
    channelDescription: 'Notifies about completed donations',
    importance: Importance.max,
    priority: Priority.high,
  );

  const notificationDetails = NotificationDetails(android: androidDetails);

  await flutterLocalNotificationsPlugin.show(
    0,
    'Donation Completed',
    'Donation "$foodItem" has been Completed!',
    notificationDetails,
    payload: 'Completed',
  );
}

bool isOnScreen(Type screenType) {
  final context = navigatorKey.currentContext;
  if (context == null) return false;

  final widget = context.widget;
  return widget.runtimeType == screenType;
}

Future<void> showLocalNotificationAllDonations(String foodItem) async {
  const androidDetails = AndroidNotificationDetails(
    'donation_channel_id',
    'Donation Notifications',
    channelDescription: 'Notifies about completed donations',
    importance: Importance.max,
    priority: Priority.high,
  );

  const notificationDetails = NotificationDetails(android: androidDetails);

  await flutterLocalNotificationsPlugin.show(
    0,
    'Donation Uploaded',
    'Donation "$foodItem" has been Uploaded!',
    notificationDetails,
    payload: 'Completed',
  );
}

void listenForCompletedDonations() {
  final shownDonationIds = <String>{};

  FirebaseFirestore.instance
      .collection('donations')
      .where('donationStatus', isEqualTo: 'Completed')
      .snapshots()
      .listen((snapshot) {
    for (var doc in snapshot.docs) {
      if (!shownDonationIds.contains(doc.id)) {
        shownDonationIds.add(doc.id);

        if (!isOnScreen(NeedyActiveDonation)) {
          showLocalNotification(doc['foodItem']);
        }
      }
    }
  });
}

void listenForUploadDonations() {
  final shownDonationIds = <String>{};

  FirebaseFirestore.instance
      .collection('donations')
      .snapshots()
      .listen((snapshot) {
    for (var doc in snapshot.docs) {
      if (!shownDonationIds.contains(doc.id)) {
        shownDonationIds.add(doc.id);

      
      }
    }
  });
}

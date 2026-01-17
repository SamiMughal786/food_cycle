# Food Cycle

A comprehensive Flutter mobile application for managing and promoting sustainable food practices.

## Project Overview

Food Cycle is a Final Year Project that aims to create a user-friendly mobile application for:
- Managing food inventory and expiration dates
- Promoting sustainable food consumption
- Reducing food waste through smart notifications
- Community food sharing and sustainability initiatives
- Real-time location-based services for food resources

## Features

- 🍽️ **Food Inventory Management** - Track food items and expiration dates
- 📍 **Google Maps Integration** - Find nearby restaurants and food services
- 🔐 **Firebase Authentication** - Secure user authentication
- 📱 **Push Notifications** - Real-time alerts and reminders
- 💾 **Local Database** - SQLite for offline data persistence
- 🎨 **Modern UI/UX** - Clean and intuitive user interface
- 🌍 **Geocoding Services** - Location-based features

## Tech Stack

- **Framework:** Flutter (Dart)
- **Backend:** Firebase (Firestore, Authentication)
- **Database:** SQLite (Local), Cloud Firestore (Cloud)
- **Maps:** Google Maps Flutter
- **State Management:** Provider / BLoC
- **Local Notifications:** Flutter Local Notifications
- **Image Handling:** Image Picker

## Prerequisites

Before running this project, ensure you have:

- [Flutter SDK](https://flutter.dev/docs/get-started/install) (Latest stable version)
- [Dart SDK](https://dart.dev/get-dart)
- [Android Studio](https://developer.android.com/studio) or [Xcode](https://developer.apple.com/xcode/) (for iOS)
- Git
- A Google Cloud project with Maps API enabled
- Firebase project setup

## Installation

1. **Clone the repository:**
   ```bash
   git clone https://github.com/yourusername/food_cycle.git
   cd food_cycle
   ```

2. **Install dependencies:**
   ```bash
   flutter pub get
   ```

3. **Set up Firebase:**
   - Download `google-services.json` from Firebase Console
   - Place it in `android/app/`
   - For iOS, follow Firebase iOS setup instructions

4. **Set up Google Maps API:**
   - Enable Maps API in your Google Cloud project
   - Add API key to AndroidManifest.xml and Info.plist

5. **Run the application:**
   ```bash
   flutter run
   ```

## Project Structure

```
lib/
├── main.dart                 # Entry point
├── screens/                  # UI screens
│   ├── home/
│   ├── inventory/
│   ├── maps/
│   └── profile/
├── admin_panel/              # Admin dashboard
├── resources/                # Assets and constants
├── models/                   # Data models
├── services/                 # Firebase and API services
└── widgets/                  # Reusable UI components
```

## Build Instructions

### Android

**Debug Build:**
```bash
flutter run
```

**Release APK:**
```bash
flutter build apk --release
```

**Release App Bundle:**
```bash
flutter build appbundle --release
```

### iOS

**Debug Build:**
```bash
flutter run -d ios
```

**Release Build:**
```bash
flutter build ios --release
```

### Web

```bash
flutter run -d chrome
```

### Windows Desktop

```bash
flutter run -d windows
```

## Configuration

### Environment Setup

Create a `.env` file in the project root (not committed) for sensitive configurations:
```
FIREBASE_PROJECT_ID=your_project_id
GOOGLE_MAPS_API_KEY=your_api_key
```

## Testing

Run the test suite:
```bash
flutter test
```

## Troubleshooting

### Flutter Doctor Issues
Run `flutter doctor` to diagnose and resolve any environment issues:
```bash
flutter doctor
```

### Dependency Issues
Clean and rebuild:
```bash
flutter clean
flutter pub get
flutter run
```

### Firebase Connection Issues
- Verify Firebase configuration files are in the correct directories
- Check internet connectivity
- Ensure Google services are properly enabled in Firebase Console

## Contributing

This is a Final Year Project. For contributions or issues:
1. Create a feature branch (`git checkout -b feature/YourFeature`)
2. Commit your changes (`git commit -m 'Add feature'`)
3. Push to the branch (`git push origin feature/YourFeature`)
4. Open a Pull Request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Author

**Your Name**
- Final Year Project
- University/Institution Name
- Contact: your.email@example.com

## Acknowledgments

- Flutter Team for the excellent framework
- Firebase for backend services
- Google Maps for location services
- Contributors and supporters

## Project Status

🚀 **Active Development** - Currently in active development for Final Year Project submission.

---

**Last Updated:** January 2026
 

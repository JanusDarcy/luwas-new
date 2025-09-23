import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform, TargetPlatform;

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_app_check/firebase_app_check.dart';

import 'firebase_options.dart';

// Screens
import 'package:luwas_travel_app/screens/splash_screen.dart'; // ✅ now entry point
import 'package:luwas_travel_app/features/auth/email_password_login/pages/login_page.dart';
import 'package:luwas_travel_app/components/home_section.dart';
import 'package:luwas_travel_app/components/home_screen.dart';
import 'package:luwas_travel_app/components/destination_page.dart';
import 'package:luwas_travel_app/components/itinerary_page.dart';
import 'package:luwas_travel_app/components/travel_history_page.dart';
import 'package:luwas_travel_app/components/chat_support_page.dart';
import 'package:luwas_travel_app/components/promo_page.dart';
import 'package:luwas_travel_app/screens/profile_page.dart';
import 'package:luwas_travel_app/features/auth/services/auth_service.dart';

class SupportPage extends StatelessWidget {
  const SupportPage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Support")),
      body: const Center(child: Text("Support Page")),
    );
  }
}

late FirebaseApp firebaseApp;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  firebaseApp = await Firebase.initializeApp(
    name: 'FirebaseAuthProviders',
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Firebase App Check
  if (defaultTargetPlatform == TargetPlatform.iOS) {
    await FirebaseAppCheck.instance.activate(appleProvider: AppleProvider.debug);
  } else if (defaultTargetPlatform == TargetPlatform.android) {
    await FirebaseAppCheck.instance.activate(androidProvider: AndroidProvider.debug);
  } else {
    await FirebaseAppCheck.instance.activate();
  }

  await FirebaseAppCheck.instance.setTokenAutoRefreshEnabled(true);

  // ✅ Fix: Show status bar (time, Wi-Fi, battery) instead of hiding
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = ThemeData(
      primaryColor: const Color(0xFF003165),
      colorScheme: ColorScheme.fromSwatch().copyWith(
        primary: const Color(0xFF003165),
        secondary: const Color(0xFF185C7C),
      ),
      inputDecorationTheme: InputDecorationTheme(
        labelStyle: const TextStyle(color: Colors.white70),
        floatingLabelStyle: const TextStyle(color: Colors.white),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Colors.white, width: 2.0),
          borderRadius: BorderRadius.circular(12.0),
        ),
        enabledBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Colors.white),
          borderRadius: BorderRadius.circular(12.0),
        ),
        errorBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Colors.red, width: 1.0),
          borderRadius: BorderRadius.circular(12.0),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Colors.red, width: 2.0),
          borderRadius: BorderRadius.circular(12.0),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.0),
        ),
      ),
      useMaterial3: true,
    );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Luwas Travel App',
      theme: theme,
      home: const SplashScreen(), // ✅ start with splash
      routes: {
        '/login': (context) => const LogInPage(),
        '/home': (context) => const HomeSection(),
        '/welcome': (context) => const HomeScreen(),
        '/destinations': (context) => const DestinationPage(),
        '/itineraries': (context) => const ItineraryPage(),
        '/travel-history': (context) => const TravelHistoryPage(),
        '/promo': (context) => const PromoPage(),
        '/support': (context) => const SupportPage(),
        '/profile': (context) => const ProfilePage(),
        '/chat_support': (context) => const ChatSupportPage(),
      },
    );
  }
}

// -------------------- AuthGate --------------------
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  final AuthService _authService = AuthService();
  bool _loading = true;
  bool _signedIn = false;

  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    final isSignedIn = await _authService.isSignedIn();
    if (mounted) {
      setState(() {
        _signedIn = isSignedIn;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const SizedBox.shrink(); // splash still visible
    }
    return _signedIn ? const HomeSection() : const LogInPage();
  }
}


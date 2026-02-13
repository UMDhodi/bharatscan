import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_options.dart';

// State Providers - Only import once to avoid collisions
import 'providers/cart_provider.dart';

// Screens
import 'screens/splash_screen.dart';
import 'screens/auth_screen.dart';
import 'screens/home_screen.dart';
import 'screens/scanner_screen.dart';
import 'screens/cart_screen.dart';
import 'screens/payment_screen.dart';
import 'screens/success_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/language_screen.dart';
import 'screens/history_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const BharatScanApp());
}

class BharatScanApp extends StatelessWidget {
  const BharatScanApp({super.key});

  // NEW: Logic to ensure Splash shows for at least 2.5 seconds
  Future<User?> _checkAuth() async {
    await Future.delayed(const Duration(milliseconds: 2500));
    return FirebaseAuth.instance.currentUser;
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CartProvider()),
      ],
      child: MaterialApp(
        title: 'BharatScan',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          scaffoldBackgroundColor: const Color(0xFFF8FAFC),
          primaryColor: const Color(0xFF1E3A8A),
          textTheme: GoogleFonts.interTextTheme(),
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1E3A8A)),
          useMaterial3: true,
        ),

        // UPDATED: Root Auth Logic with forced delay for Splash Visibility
        home: FutureBuilder<User?>(
          future: _checkAuth(),
          builder: (context, snapshot) {
            // While the timer/auth check is running, show Splash
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const SplashScreen();
            }

            // Once finished, check if user exists
            if (snapshot.hasData && snapshot.data != null) {
              return const HomeScreen();
            }
            return const AuthScreen();
          },
        ),

        // ... (keep your existing routes and onGenerateRoute logic)
        routes: {
          '/auth': (ctx) => const AuthScreen(),
          '/home': (ctx) => const HomeScreen(),
          '/profile': (ctx) => const ProfileScreen(),
          '/settings': (ctx) => const SettingsScreen(),
          '/language': (ctx) => const LanguageScreen(),
          '/history': (ctx) => const HistoryScreen(),
          '/splash': (ctx) => const SplashScreen(), // Added explicitly
        },

        onGenerateRoute: (settings) {
          // ... (keep your existing onGenerateRoute code exactly as it is)
          return null;
        },
      ),
    );
  }
}
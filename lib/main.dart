import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'providers/cart_provider.dart';

// Screens
import 'screens/splash_screen.dart';
import 'screens/auth_screen.dart';
import 'screens/home_screen.dart';
import 'screens/scanner_screen.dart';
import 'screens/cart_screen.dart';
// Note: Payment and Success screens are imported but not used in static routes
// because they require arguments (amount, method) passed during navigation.
import 'screens/payment_screen.dart';
import 'screens/success_screen.dart';

// Placeholder imports for screens you might create later
// If you don't have these files yet, create dummy files or comment these lines out.
import 'screens/profile_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/language_screen.dart';
import 'screens/history_screen.dart';

void main() {
  runApp(const BharatScanApp());
}

class BharatScanApp extends StatelessWidget {
  const BharatScanApp({super.key});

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
        initialRoute: '/',
        routes: {
          '/': (ctx) => const SplashScreen(),
          '/auth': (ctx) => const AuthScreen(),
          '/home': (ctx) => const HomeScreen(),
          '/scanner': (ctx) => const ScannerScreen(),
          '/cart': (ctx) => const CartScreen(),

          // These screens likely don't exist yet in your project.
          // Ensure you create them or these lines will cause errors.
          '/profile': (ctx) => const ProfileScreen(),
          '/settings': (ctx) => const SettingsScreen(),
          '/language': (ctx) => const LanguageScreen(),
          '/history': (ctx) => const HistoryScreen(),
        },
      ),
    );
  }
}
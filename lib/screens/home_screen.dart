import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // FIX 1: Map human names to technical Firestore IDs
  String selectedStoreLabel = "D-Mart, Delhi";

  final Map<String, String> storeMapping = {
    "D-Mart, Delhi": "DMART_DELHI_001",
    "Zudio, Kolkata": "ZUDIO_KOLKATA_001",
    "Reliance Smart, Delhi": "RELIANCE_SMART_001"
  };

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final cartProvider = Provider.of<CartProvider>(context);

    // Get the exact technical ID for Firestore queries
    String currentStoreId = storeMapping[selectedStoreLabel] ?? "DMART_DELHI_001";

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // BLUE HEADER SECTION
            Container(
              padding: const EdgeInsets.only(top: 60, left: 20, right: 20, bottom: 30),
              decoration: const BoxDecoration(
                color: Color(0xFF1E3A8A),
                borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(30),
                    bottomRight: Radius.circular(30)
                ),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 25,
                            backgroundColor: Colors.white24,
                            backgroundImage: user?.photoURL != null ? NetworkImage(user!.photoURL!) : null,
                            child: user?.photoURL == null
                                ? Text(
                              // FIX 2: Safely handle null/empty display names to prevent RangeError
                                (user?.displayName != null && user!.displayName!.isNotEmpty)
                                    ? user.displayName!.substring(0, 1).toUpperCase()
                                    : "M", // Hard-fix fallback to 'M' for Mayank
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)
                            )
                                : null,
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text("MEMBER ID: B-3137",
                                  style: TextStyle(color: Colors.white70, fontSize: 12)),
                              // FIX 2: Hard-coded fallback for Mayank Dhodi as per profile request
                              Text(
                                  (user?.displayName != null && user!.displayName!.isNotEmpty)
                                      ? user!.displayName!
                                      : "Mayank Dhodi",
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ],
                      ),

                      // FIX 4: DYNAMIC CART BADGE
                      IconButton(
                        onPressed: () => Navigator.pushNamed(context, '/cart', arguments: currentStoreId),
                        icon: Badge(
                          label: Text('${cartProvider.items.length}'),
                          isLabelVisible: cartProvider.items.isNotEmpty,
                          child: const Icon(Icons.shopping_bag_outlined, color: Colors.white, size: 28),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 25),

                  // FIX 1: MANUAL STORE LOCATION SELECTOR
                  GestureDetector(
                    onTap: _showStorePicker,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
                      decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(15)),
                      child: Row(
                        children: [
                          const Icon(Icons.location_on, color: Colors.white70, size: 20),
                          const SizedBox(width: 10),
                          Text("Active Session at $selectedStoreLabel",
                              style: const TextStyle(color: Colors.white)),
                          const Spacer(),
                          const Icon(Icons.keyboard_arrow_down, color: Colors.white),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            // SCANNER CARD
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: InkWell(
                // IMPORTANT: Pass the technical ID (e.g., ZUDIO_KOLKATA_001) to the scanner
                onTap: () => Navigator.pushNamed(context, '/scanner', arguments: currentStoreId),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 5))
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                            color: const Color(0xFF1E3A8A),
                            borderRadius: BorderRadius.circular(12)),
                        child: const Icon(Icons.qr_code_scanner, color: Colors.white, size: 30),
                      ),
                      const SizedBox(width: 20),
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Start Scanning",
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E3A8A))),
                          Text("Scan items as you pick them", style: TextStyle(color: Colors.grey)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 25),

            // GRID MENU
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                mainAxisSpacing: 20,
                crossAxisSpacing: 20,
                children: [
                  _buildMenuCard(context, "Scan History", Icons.history, const Color(0xFFE0F2FE), '/history'),
                  _buildMenuCard(context, "User Profile", Icons.person_outline, const Color(0xFFF3E8FF), '/profile'),
                  _buildMenuCard(context, "Settings", Icons.settings_outlined, const Color(0xFFFFF7ED), '/settings'),
                  _buildMenuCard(context, "Support", Icons.headset_mic_outlined, const Color(0xFFF0FDF4), '/support'),
                ],
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  void _showStorePicker() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Select Store Location",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 15),
            ...storeMapping.keys.map((storeLabel) => ListTile(
              leading: const Icon(Icons.storefront, color: Color(0xFF1E3A8A)),
              title: Text(storeLabel),
              trailing: selectedStoreLabel == storeLabel
                  ? const Icon(Icons.check_circle, color: Colors.green)
                  : null,
              onTap: () {
                setState(() => selectedStoreLabel = storeLabel);
                Navigator.pop(context);
              },
            )),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuCard(BuildContext context, String title, IconData icon, Color color, String route) {
    return InkWell(
      onTap: () => Navigator.pushNamed(context, route),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10)]),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                child: Icon(icon, color: Colors.black87)),
            const SizedBox(height: 12),
            Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_svg/flutter_svg.dart'; // Required for the Avatar
import '../providers/cart_provider.dart';
import '../models/product_model.dart';
import 'scanner_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isScanningPressed = false;

  @override
  Widget build(BuildContext context) {
    final cartCount = Provider.of<CartProvider>(context).count;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: Column(
        children: [
          // 1. HEADER SECTION
          Container(
            padding: const EdgeInsets.fromLTRB(24, 60, 24, 50),
            decoration: const BoxDecoration(
              color: Color(0xFF1E3A8A),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(40)),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        // --- FIXED AVATAR SECTION ---
                        Container(
                          width: 48,
                          height: 48,
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white24, width: 1.5),
                          ),
                          child: ClipOval(
                            child: SvgPicture.network(
                              'https://api.dicebear.com/9.x/avataaars/svg?seed=Rahul&backgroundColor=b6e3f4',
                              fit: BoxFit.cover,
                              placeholderBuilder: (BuildContext context) =>
                              const Padding(
                                padding: EdgeInsets.all(10.0),
                                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                              ),
                            ),
                          ),
                        ),
                        // -----------------------------

                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text('MEMBER ID: B-1029',
                                style: TextStyle(color: Colors.indigoAccent, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1)
                            ),
                            Text('Rahul Sharma',
                                style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)
                            ),
                          ],
                        ),
                      ],
                    ),

                    // Cart Icon
                    Stack(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.white24),
                          ),
                          child: IconButton(
                            onPressed: () => Navigator.pushNamed(context, '/cart'),
                            icon: const Icon(Icons.shopping_bag_outlined, color: Colors.white),
                          ),
                        ),
                        if (cartCount > 0)
                          Positioned(
                            right: 8,
                            top: 8,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: Colors.orange,
                                shape: BoxShape.circle,
                                border: Border.all(color: const Color(0xFF1E3A8A), width: 2),
                              ),
                              child: Text('$cartCount',
                                  style: const TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.bold)
                              ),
                            ),
                          ),
                      ],
                    )
                  ],
                ),
                const SizedBox(height: 24),

                // Active Session Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white10),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Active Shopping Session at', style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 12)),
                      const SizedBox(height: 4),
                      const Text('Reliance Smart, Mumbai', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // 2. SCROLLABLE CONTENT
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              clipBehavior: Clip.none,
              children: [
                // 3. START SCANNING CARD
                Transform.translate(
                  offset: const Offset(0, -40),
                  child: GestureDetector(
                    onTapDown: (_) => setState(() => _isScanningPressed = true),
                    onTapUp: (_) => setState(() => _isScanningPressed = false),
                    onTapCancel: () => setState(() => _isScanningPressed = false),

                    onTap: () async {
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const ScannerScreen()),
                      );

                      if (result != null && mounted) {
                        try {
                          final newProduct = Product(
                            id: result['id'],
                            name: result['name'],
                            category: result['category'],
                            weight: result['weight'],
                            originalPrice: double.parse(result['originalPrice'].toString()),
                            price: double.parse(result['price'].toString()),
                            imageUrl: result['image'],
                            quantity: 1,
                          );

                          Provider.of<CartProvider>(context, listen: false).addItem(newProduct);

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('${newProduct.name} added!'),
                              backgroundColor: Colors.green,
                              duration: const Duration(milliseconds: 800),
                            ),
                          );

                          Navigator.pushNamed(context, '/cart');

                        } catch (e) {
                          debugPrint("Error processing scan result: $e");
                        }
                      }
                    },

                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(32),
                        boxShadow: [
                          BoxShadow(color: Colors.indigo.withOpacity(0.15), blurRadius: 20, offset: const Offset(0, 10)),
                        ],
                      ),
                      child: Row(
                        children: [
                          AnimatedRotation(
                            turns: _isScanningPressed ? 0.05 : 0,
                            duration: const Duration(milliseconds: 200),
                            curve: Curves.easeOutBack,
                            child: Container(
                              width: 64, height: 64,
                              padding: const EdgeInsets.all(18),
                              decoration: BoxDecoration(
                                  color: const Color(0xFF1E3A8A),
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: [
                                    BoxShadow(color: const Color(0xFF1E3A8A).withOpacity(0.4), blurRadius: 10, offset: const Offset(0, 4))
                                  ]
                              ),
                              child: SvgPicture.asset(
                                'assets/logo.svg',
                                colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
                              ),
                            ),
                          ),
                          const SizedBox(width: 20),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: const [
                              Text('Start Scanning',
                                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Color(0xFF1E3A8A))
                              ),
                              Text('Scan items as you pick them',
                                  style: TextStyle(color: Colors.grey, fontSize: 13, fontWeight: FontWeight.w500)
                              ),
                            ],
                          )
                        ],
                      ),
                    ),
                  ),
                ),

                // 4. MENU GRID
                Transform.translate(
                  offset: const Offset(0, -20),
                  child: GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 1.4,
                    children: [
                      _buildMenuCard(context, 'Scan History', Icons.history, Colors.blue, '/history'),
                      _buildMenuCard(context, 'User Profile', Icons.person_outline, Colors.purple, '/profile'),
                      _buildMenuCard(context, 'Settings', Icons.settings_outlined, Colors.orange, '/settings'),
                      _buildMenuCard(context, 'Language', Icons.translate, Colors.red, '/language'),
                      _buildMenuCard(context, 'Support', Icons.support_agent, Colors.green, '/support'),
                      _buildMenuCard(context, 'About App', Icons.info_outline, Colors.teal, '/about'),
                    ],
                  ),
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuCard(BuildContext context, String title, IconData icon, MaterialColor color, String route) {
    return GestureDetector(
      onTap: () {
        if (route == '/support' || route == '/about') {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('$title Coming Soon!'), duration: const Duration(seconds: 1)),
          );
        } else {
          Navigator.pushNamed(context, route);
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.grey.shade100),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.shade50,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: color.shade600, size: 28),
            ),
            const SizedBox(height: 12),
            Text(title,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black87)
            ),
          ],
        ),
      ),
    );
  }
}
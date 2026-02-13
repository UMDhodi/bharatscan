import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('User Profile',
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: StreamBuilder<DocumentSnapshot>(
        // REAL-TIME FETCH: Listening to the specific user document
        stream: FirebaseFirestore.instance.collection('users').doc(user?.uid).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text("Profile not found"));
          }

          // Extracting real data from Firestore
          var userData = snapshot.data!.data() as Map<String, dynamic>;
          String fullName = userData['fullName'] ?? 'User';
          String mobile = userData['mobile'] ?? 'No Mobile';
          String email = userData['email'] ?? 'No Email';
          String memberId = userData['memberId'] ?? 'B-0000';

          return SingleChildScrollView(
            child: Column(
              children: [
                // User Header
                Container(
                  padding: const EdgeInsets.all(32),
                  color: Colors.white,
                  width: double.infinity,
                  child: Column(
                    children: [
                      Stack(
                        alignment: Alignment.bottomRight,
                        children: [
                          Container(
                            width: 100,
                            height: 100,
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.indigo.shade50, width: 4),
                            ),
                            child: ClipOval(
                              child: SvgPicture.network(
                                'https://api.dicebear.com/7.x/avataaars/svg?seed=$fullName&backgroundColor=b6e3f4',
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: const BoxDecoration(color: Colors.indigo, shape: BoxShape.circle),
                            child: const Icon(Icons.edit, size: 14, color: Colors.white),
                          )
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(fullName,
                          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Color(0xFF1E3A8A))),
                      Text('+91 $mobile',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey)),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _buildBadge('Member ID: $memberId', Colors.indigo),
                          const SizedBox(width: 8),
                          _buildBadge('Verified', Colors.orange),
                        ],
                      )
                    ],
                  ),
                ),

                // Sections
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      _buildSectionTitle('PERSONAL INFO'),
                      _buildMenuItem(Icons.email_outlined, 'Email Address', email),
                      _buildMenuItem(Icons.badge_outlined, 'Unique Member ID', memberId),

                      const SizedBox(height: 24),

                      _buildSectionTitle('PAYMENTS & REWARDS'),
                      _buildMenuItem(Icons.stars, 'BharatPoints Balance', '4250 Points'),
                      _buildMenuItem(Icons.account_balance_wallet_outlined, 'Linked UPI Handles', '$memberId@bharatpay'),

                      const SizedBox(height: 32),

                      // Workable Sign Out
                      SizedBox(
                        width: double.infinity,
                        child: TextButton.icon(
                          onPressed: () async {
                            // 1. Sign out from Firebase
                            await FirebaseAuth.instance.signOut();

                            // 2. Explicitly clear navigation and go to Login
                            if (context.mounted) {
                              Navigator.pushNamedAndRemoveUntil(context, '/auth', (route) => false);
                            }
                          },
                          icon: const Icon(Icons.logout, color: Colors.red),
                          label: const Text('Sign Out',
                              style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 20),
                            backgroundColor: Colors.red.withOpacity(0.05),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          ),
                        ),
                      )
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(text, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(bottom: 16, left: 4),
      child: Text(title, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Colors.grey, letterSpacing: 2)),
    );
  }

  Widget _buildMenuItem(IconData icon, String title, String subtitle) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: Colors.indigo.withOpacity(0.05), borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: Colors.indigo, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title.toUpperCase(),
                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey),
                ),
                Text(subtitle, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87)),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: Colors.grey),
        ],
      ),
    );
  }
}
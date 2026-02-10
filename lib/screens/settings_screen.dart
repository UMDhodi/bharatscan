import 'package:flutter/material.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notifications = true;
  bool _biometrics = true;
  bool _offerUpdates = true;
  bool _darkMode = false;
  bool _autoCheckout = true;
  bool _locationAccess = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Settings', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          _buildSectionHeader('APP EXPERIENCE'),
          Container(
            decoration: _boxDecoration(),
            child: Column(
              children: [
                _buildSwitch('Push Notifications', 'Real-time billing alerts', _notifications, (v) => setState(() => _notifications = v)),
                _divider(),
                _buildSwitch('Dark Mode (Beta)', 'Optimized for night shopping', _darkMode, (v) => setState(() => _darkMode = v)),
                _divider(),
                _buildSwitch('Express Checkout', 'Proceed to pay automatically', _autoCheckout, (v) => setState(() => _autoCheckout = v)),
              ],
            ),
          ),

          const SizedBox(height: 24),

          _buildSectionHeader('SECURITY & PRIVACY'),
          Container(
            decoration: _boxDecoration(),
            child: Column(
              children: [
                _buildSwitch('Biometric Login', 'FaceID or Fingerprint', _biometrics, (v) => setState(() => _biometrics = v)),
                _divider(),
                _buildSwitch('Precise Location', 'Find nearby stores', _locationAccess, (v) => setState(() => _locationAccess = v)),
                _divider(),
                _buildSwitch('Offer Personalization', 'Ads based on history', _offerUpdates, (v) => setState(() => _offerUpdates = v)),
              ],
            ),
          ),

          const SizedBox(height: 24),

          _buildSectionHeader('ACCOUNT & SUPPORT'),
          _buildActionItem(Icons.lock_reset, 'Change Transaction PIN'),
          const SizedBox(height: 12),
          _buildActionItem(Icons.privacy_tip_outlined, 'Privacy Policy'),
          const SizedBox(height: 12),
          _buildActionItem(Icons.help_outline, 'Help & Support Center'),

          const SizedBox(height: 40),
          Center(
            child: Text('Version 2.6.4 • BharatScan Secured 🔒', style: TextStyle(color: Colors.grey[400], fontSize: 12, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  BoxDecoration _boxDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: Colors.grey.shade200),
    );
  }

  Widget _divider() => const Divider(height: 1, indent: 20, endIndent: 20);

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 12),
      child: Text(title, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: Colors.grey, letterSpacing: 1.5)),
    );
  }

  Widget _buildSwitch(String title, String subtitle, bool value, Function(bool) onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                Text(subtitle, style: const TextStyle(fontSize: 11, color: Colors.grey)),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: const Color(0xFF1E3A8A),
          ),
        ],
      ),
    );
  }

  Widget _buildActionItem(IconData icon, String title) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _boxDecoration(),
      child: Row(
        children: [
          Icon(icon, color: Colors.grey),
          const SizedBox(width: 16),
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          const Spacer(),
          const Icon(Icons.chevron_right, color: Colors.grey),
        ],
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../providers/cart_provider.dart';

class SuccessScreen extends StatelessWidget {
  final double amount;
  final String method;
  final String verificationId;

  const SuccessScreen({
    super.key,
    required this.amount,
    required this.method,
    required this.verificationId,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              const SizedBox(height: 20),
              // SUCCESS ICON
              const Center(
                child: Icon(Icons.check_circle, color: Color(0xFF22C55E), size: 80),
              ),
              const SizedBox(height: 16),
              const Text(
                "Payment Successful!",
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Color(0xFF1E3A8A)),
              ),
              Text(
                "Order ID: $verificationId",
                style: const TextStyle(color: Colors.grey, fontSize: 13, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 30),

              // SECURITY QR CODE FOR STORE EXIT
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
                ),
                child: Column(
                  children: [
                    const Text("EXIT PASS", style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 2, color: Colors.grey)),
                    const SizedBox(height: 10),
                    QrImageView(
                      data: verificationId,
                      version: QrVersions.auto,
                      size: 150.0,
                      foregroundColor: const Color(0xFF1E3A8A),
                    ),
                    const SizedBox(height: 10),
                    const Text("Show this QR at the security gate", style: TextStyle(fontSize: 11, color: Colors.grey)),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // PAYMENT SUMMARY CARD
              _buildInfoCard([
                _buildRow("Amount Paid", "₹${amount.toStringAsFixed(2)}", isBold: true),
                _buildRow("Payment Method", method),
                _buildRow("Status", "Completed", color: Colors.green),
              ]),
              const SizedBox(height: 24),

              // ACTION BUTTONS
              Row(
                children: [
                  Expanded(
                    child: _buildSecondaryButton(context, Icons.receipt_long, "View Receipt", () {}),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildSecondaryButton(context, Icons.download, "Download Bill", () {}),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // BACK TO HOME
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1E3A8A),
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: const Text("Back to Home", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard(List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(children: children),
    );
  }

  Widget _buildRow(String label, String value, {bool isBold = false, Color color = Colors.black}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.w500)),
          Text(value, style: TextStyle(fontWeight: isBold ? FontWeight.w900 : FontWeight.bold, color: color, fontSize: isBold ? 16 : 14)),
        ],
      ),
    );
  }

  Widget _buildSecondaryButton(BuildContext context, IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF1E3A8A).withOpacity(0.2)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: const Color(0xFF1E3A8A)),
            const SizedBox(width: 8),
            Text(label, style: const TextStyle(color: Color(0xFF1E3A8A), fontWeight: FontWeight.bold, fontSize: 13)),
          ],
        ),
      ),
    );
  }
}
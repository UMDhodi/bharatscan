import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart'; // Import this
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';

class SuccessScreen extends StatelessWidget {
  final double amount;
  final String method;

  const SuccessScreen({super.key, required this.amount, required this.method});

  @override
  Widget build(BuildContext context) {
    // Clear the cart when landing on this screen
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<CartProvider>(context, listen: false).clearCart();
    });

    // Create a unique data string for the QR
    final String transactionId = 'TXN${DateTime.now().millisecondsSinceEpoch}';
    final String qrData = "BHARATSCAN|$transactionId|$amount|$method";

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                const SizedBox(height: 40),
                // Success Checkmark
                Container(
                  width: 80, height: 80,
                  decoration: BoxDecoration(
                    color: const Color(0xFF22C55E), // Green
                    shape: BoxShape.circle,
                    boxShadow: [BoxShadow(color: Colors.green.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 10))],
                  ),
                  child: const Icon(Icons.check, color: Colors.white, size: 40),
                ),
                const SizedBox(height: 24),
                const Text('Payment Successful!', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Color(0xFF1E3A8A))),
                const SizedBox(height: 8),
                Text('TRANSACTION ID: $transactionId', style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 1)),
                const SizedBox(height: 32),

                // Bill Card
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(32),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, 10))],
                  ),
                  child: Column(
                    children: [
                      // Badge
                      Transform.translate(
                        offset: const Offset(0, -12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                          decoration: BoxDecoration(color: const Color(0xFF312E81), borderRadius: BorderRadius.circular(20)),
                          child: const Text('OFFICIAL BILL', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
                        ),
                      ),

                      Padding(
                        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                        child: Column(
                          children: [
                            _buildBillRow('Amount Paid', '₹${amount.toStringAsFixed(0)}', isBold: true, color: const Color(0xFF312E81)),
                            const Divider(height: 32),
                            _buildBillRow('Date & Time', _getFormattedDate()),
                            const SizedBox(height: 16),
                            _buildBillRow('Payment Method', method),
                            const SizedBox(height: 32),

                            // --- REAL GENERATED QR CODE ---
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: Colors.grey.shade200),
                              ),
                              child: QrImageView(
                                data: qrData, // The real data encoded
                                version: QrVersions.auto,
                                size: 140.0,
                                dataModuleStyle: const QrDataModuleStyle(
                                  dataModuleShape: QrDataModuleShape.square,
                                  color: Colors.black,
                                ),
                                eyeStyle: const QrEyeStyle(
                                  eyeShape: QrEyeShape.square,
                                  color: Colors.black,
                                ),
                              ),
                            ),

                            const SizedBox(height: 12),
                            const Text('Scan this QR at the exit gate for verification.', style: TextStyle(color: Colors.grey, fontSize: 10)),

                            const SizedBox(height: 24),
                            // Download E-Bill
                            OutlinedButton.icon(
                              onPressed: () {},
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xFF312E81),
                                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                                side: const BorderSide(color: Color(0xFF312E81), width: 0.3),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              icon: const Icon(Icons.download_outlined, size: 18),
                              label: const Text('Download E-Bill'),
                            )
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),

                // Back To Home Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF312E81),
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      elevation: 5,
                      shadowColor: const Color(0xFF312E81).withOpacity(0.4),
                    ),
                    child: const Text('Back to Home', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                  ),
                ),

                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(Icons.circle, size: 6, color: Colors.green),
                    SizedBox(width: 8),
                    Text('ENVIRONMENT FRIENDLY DIGITAL RECEIPT', style: TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1)),
                  ],
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBillRow(String label, String value, {bool isBold = false, Color color = Colors.black}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13, fontWeight: FontWeight.w500)),
        Text(value, style: TextStyle(fontWeight: isBold ? FontWeight.w900 : FontWeight.bold, fontSize: isBold ? 20 : 13, color: color)),
      ],
    );
  }

  String _getFormattedDate() {
    final now = DateTime.now();
    return "${now.day}/${now.month}/${now.year}, ${now.hour}:${now.minute} ${now.hour > 11 ? 'pm' : 'am'}";
  }
}
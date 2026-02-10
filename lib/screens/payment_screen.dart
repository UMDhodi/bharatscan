import 'package:flutter/material.dart';
import 'success_screen.dart';

class PaymentScreen extends StatelessWidget {
  final double amount;

  const PaymentScreen({super.key, required this.amount});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Payment Options', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: Column(
        children: [
          const SizedBox(height: 20),
          const Text('TOTAL PAYABLE AMOUNT', style: TextStyle(color: Colors.grey, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1)),
          const SizedBox(height: 8),
          Text('₹${amount.toStringAsFixed(0)}', style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w900, color: Color(0xFF1E3A8A))),
          const SizedBox(height: 40),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            alignment: Alignment.centerLeft,
            child: const Text('SELECT PAYMENT METHOD', style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 16),

          // Payment Methods List
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              children: [
                _buildPaymentTile(context, 'Paytm', Colors.blue, 'P'),
                _buildPaymentTile(context, 'Google Pay', Colors.black, 'G'),
                _buildPaymentTile(context, 'PhonePe', Colors.purple, 'Ph'),
                _buildPaymentTile(context, 'Amazon Pay', Colors.orange, 'A'),
                _buildPaymentTile(context, 'Card', Colors.blueGrey, '', icon: Icons.credit_card),
              ],
            ),
          ),

          // Footer
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Text(
              'SECURED BY BHARATPAY 256-BIT ENCRYPTION',
              style: TextStyle(color: Colors.grey.shade400, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.5),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildPaymentTile(BuildContext context, String name, Color color, String initials, {IconData? icon}) {
    return GestureDetector(
      onTap: () {
        // Simulate Processing delay then go to success
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => const Center(child: CircularProgressIndicator(color: Color(0xFF1E3A8A))),
        );

        Future.delayed(const Duration(seconds: 2), () {
          Navigator.pop(context); // Close loader
          Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => SuccessScreen(amount: amount, method: name))
          );
        });
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Row(
          children: [
            Container(
              width: 40, height: 40,
              decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(8)),
              child: Center(
                child: icon != null
                    ? Icon(icon, color: Colors.white, size: 20)
                    : Text(initials, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
              ),
            ),
            const SizedBox(width: 16),
            Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black87)),
            const Spacer(),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}
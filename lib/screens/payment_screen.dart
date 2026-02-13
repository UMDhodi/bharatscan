import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import 'success_screen.dart';

class PaymentScreen extends StatelessWidget {
  final double amount;
  final String activeStoreId;

  const PaymentScreen({
    super.key,
    required this.amount,
    required this.activeStoreId
  });

  // REAL-TIME TRANSACTION LOGIC
  Future<void> _processLivePayment(BuildContext context, String method) async {
    final cart = Provider.of<CartProvider>(context, listen: false);
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    // 1. Show Processing Loader first
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => const Center(
        child: CircularProgressIndicator(color: Color(0xFF1E3A8A)),
      ),
    );

    try {
      // 2. Initialize Firestore Batch and IDs
      final batch = FirebaseFirestore.instance.batch();
      final String transactionId = "TXN-${DateTime.now().millisecondsSinceEpoch}";

      // 3. Atomically Update Inventory (Decrement Stock)
      for (var item in cart.items) {
        final productRef = FirebaseFirestore.instance
            .collection('stores')
            .doc(activeStoreId)
            .collection('products')
            .doc(item.id);

        batch.update(productRef, {'stock': FieldValue.increment(-item.quantity)});
      }

      // 4. Create Purchase Record for User History
      final historyRef = FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('purchases')
          .doc(transactionId);

      batch.set(historyRef, {
        'transactionId': transactionId,
        'storeId': activeStoreId,
        'amount': amount,
        'method': method,
        'timestamp': FieldValue.serverTimestamp(),
        // Mapping fields to match your updated Product Model (basePrice/finalPrice)
        'items': cart.items.map((i) => {
          'name': i.name,
          'qty': i.quantity,
          'basePrice': i.basePrice,
          'finalPrice': i.finalPrice,
          'barcode': i.id,
        }).toList(),
      });

      // 5. Commit all changes simultaneously
      await batch.commit();

      if (context.mounted) {
        Navigator.pop(context); // Close loader

        // Clear the cart provider locally after successful DB commit
        cart.clearCart();

        // Navigate to Success Screen and clear the route stack
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
              builder: (context) => SuccessScreen(
                amount: amount,
                method: method,
                verificationId: transactionId,
              )
          ),
              (route) => route.isFirst,
        );
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.pop(context); // Close loader
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Payment Failed: $e"),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Checkout', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: Column(
        children: [
          const SizedBox(height: 20),
          const Text('TOTAL PAYABLE AMOUNT',
              style: TextStyle(color: Colors.grey, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
          const SizedBox(height: 8),
          Text(
              '₹${amount.toStringAsFixed(2)}',
              style: const TextStyle(fontSize: 42, fontWeight: FontWeight.w900, color: Color(0xFF1E3A8A))
          ),
          const SizedBox(height: 40),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            alignment: Alignment.centerLeft,
            child: const Text('SELECT PAYMENT METHOD',
                style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 16),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              children: [
                _buildPaymentTile(context, 'BharatPay Wallet', Colors.indigo, Icons.wallet),
                _buildPaymentTile(context, 'UPI (Paytm/GPay/PhonePe)', Colors.blue, Icons.qr_code_2),
                _buildPaymentTile(context, 'Credit / Debit Card', Colors.teal, Icons.credit_card),
                _buildPaymentTile(context, 'Net Banking', Colors.orange, Icons.account_balance),
              ],
            ),
          ),

          const Padding(
            padding: EdgeInsets.all(24.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.lock_outline, size: 14, color: Colors.grey),
                SizedBox(width: 8),
                Text(
                  'SECURED BY BHARATPAY 256-BIT ENCRYPTION',
                  style: TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildPaymentTile(BuildContext context, String name, Color color, IconData icon) {
    return GestureDetector(
      onTap: () => _processLivePayment(context, name),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 44, height: 44,
              decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12)
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                  name,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.black87)
              ),
            ),
            const Icon(Icons.arrow_forward_ios, color: Colors.grey, size: 14),
          ],
        ),
      ),
    );
  }
}
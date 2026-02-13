import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../models/product_model.dart';
import 'scanner_screen.dart';
import 'payment_screen.dart';

class CartScreen extends StatefulWidget {
  final String activeStoreId;

  const CartScreen({super.key, required this.activeStoreId});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);
    final cartItems = cart.items;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Cart (${cartItems.length})',
            style: const TextStyle(color: Colors.black, fontWeight: FontWeight.w900)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep, color: Colors.red),
            onPressed: () => _showClearCartDialog(cart),
          )
        ],
      ),
      body: cartItems.isEmpty
          ? _buildEmptyState(context)
          : Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                ...cartItems.map((item) => _CartItemWidget(item: item)),
                const SizedBox(height: 20),
                _buildScanMoreButton(context),
              ],
            ),
          ),
          _buildTotalSection(cart),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.shopping_cart_outlined, size: 80, color: Colors.grey),
          const SizedBox(height: 16),
          const Text("Your cart is empty",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey)),
          const SizedBox(height: 24),
          _buildScanMoreButton(context, isCompact: false),
        ],
      ),
    );
  }

  Widget _buildScanMoreButton(BuildContext context, {bool isCompact = true}) {
    return SizedBox(
      width: isCompact ? double.infinity : 200,
      child: OutlinedButton.icon(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ScannerScreen(storeId: widget.activeStoreId),
            ),
          );
        },
        icon: const Icon(Icons.qr_code_scanner, color: Color(0xFF1E3A8A)),
        label: const Text("Scan More Items",
            style: TextStyle(color: Color(0xFF1E3A8A), fontWeight: FontWeight.bold)),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 15),
          side: const BorderSide(color: Color(0xFF1E3A8A), width: 1.5),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  Widget _buildTotalSection(CartProvider cart) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 20, offset: Offset(0, -5))],
      ),
      child: Column(
        children: [
          // Detailed Price Breakdown
          _buildPriceRow("M.R.P. Total", "₹${cart.totalBasePrice.toStringAsFixed(2)}"),
          _buildPriceRow("Store Discount", "- ₹${cart.totalSavings.toStringAsFixed(2)}", isDiscount: true),
          _buildPriceRow("GST Amount", "+ ₹${cart.totalTaxAmount.toStringAsFixed(2)}"),
          const Divider(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Grand Total",
                  style: TextStyle(fontSize: 18, color: Color(0xFF1E3A8A), fontWeight: FontWeight.w900)),
              Text("₹${cart.totalAmount.toStringAsFixed(2)}",
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFF1E3A8A))),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(
                    builder: (context) => PaymentScreen(
                        amount: cart.totalAmount,
                        activeStoreId: widget.activeStoreId
                    )
                ));
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1E3A8A),
                padding: const EdgeInsets.symmetric(vertical: 18),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: const Text("Proceed to Checkout",
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildPriceRow(String label, String value, {bool isDiscount = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 14)),
          Text(value, style: TextStyle(
              color: isDiscount ? Colors.green : Colors.black,
              fontWeight: FontWeight.bold,
              fontSize: 14
          )),
        ],
      ),
    );
  }

  void _showClearCartDialog(CartProvider cart) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Reset Cart?"),
        content: const Text("This will remove all items from your current session."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancel")),
          TextButton(
              onPressed: () {
                cart.clearCart();
                Navigator.pop(ctx);
              },
              child: const Text("Reset", style: TextStyle(color: Colors.red))
          ),
        ],
      ),
    );
  }
}

class _CartItemWidget extends StatelessWidget {
  final Product item;
  const _CartItemWidget({required this.item});

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context, listen: false);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            width: 50, height: 50,
            decoration: BoxDecoration(
              color: const Color(0xFF1E3A8A).withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.inventory_2, color: Color(0xFF1E3A8A), size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                Text(item.category, style: const TextStyle(color: Colors.grey, fontSize: 11)),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text("₹${item.finalPrice.toStringAsFixed(2)}",
                        style: const TextStyle(color: Color(0xFF1E3A8A), fontWeight: FontWeight.w900, fontSize: 14)),
                    const SizedBox(width: 8),
                    if (item.basePrice > item.finalPrice)
                      Text("₹${item.basePrice.toStringAsFixed(0)}",
                          style: const TextStyle(decoration: TextDecoration.lineThrough, color: Colors.grey, fontSize: 12)),
                  ],
                ),
              ],
            ),
          ),
          Row(
            children: [
              _buildQtyBtn(Icons.remove, () => cart.removeSingleItem(item.id)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text("${item.quantity}",
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
              ),
              _buildQtyBtn(Icons.add, () => cart.addItem(item)),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.red, size: 22),
                onPressed: () => cart.removeItem(item.id),
              )
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQtyBtn(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Icon(icon, size: 18, color: Colors.black87),
      ),
    );
  }
}
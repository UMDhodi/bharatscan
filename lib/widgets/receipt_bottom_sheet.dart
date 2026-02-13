import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';
import '../services/pdf_service.dart';

class ReceiptBottomSheet extends StatelessWidget {
  final Map<String, dynamic> data;
  final String storeName;

  const ReceiptBottomSheet({
    super.key,
    required this.data,
    required this.storeName,
  });

  @override
  Widget build(BuildContext context) {
    final List items = data['items'] ?? [];
    final double grandTotal = (data['amount'] ?? 0.0).toDouble();
    final String transactionId = data['transactionId'] ?? 'N/A';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10))
          ),
          const SizedBox(height: 20),

          Text(storeName, style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w900, color: const Color(0xFF1E3A8A))),
          Text("Digital Receipt", style: GoogleFonts.inter(fontSize: 14, color: Colors.grey, fontWeight: FontWeight.w600)),
          const Divider(height: 40),

          // LIST OF PRODUCTS
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                final double itemPrice = (item['finalPrice'] ?? 0.0).toDouble();
                final int qty = item['qty'] ?? 1;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item['name'] ?? 'Unknown Item', style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
                            Text("qty: $qty x ₹${itemPrice.toStringAsFixed(2)}", style: const TextStyle(fontSize: 11, color: Colors.grey)),
                          ],
                        ),
                      ),
                      Text("₹${(itemPrice * qty).toStringAsFixed(2)}", style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
                    ],
                  ),
                );
              },
            ),
          ),

          const Divider(height: 30),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Total Paid", style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w900)),
              Text("₹${grandTotal.toStringAsFixed(2)}", style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w900, color: const Color(0xFF1E3A8A))),
            ],
          ),

          const SizedBox(height: 30),

          // QR CODE FOR STORE EXIT
          QrImageView(
            data: transactionId,
            version: QrVersions.auto,
            size: 120.0,
            foregroundColor: const Color(0xFF1E3A8A),
          ),
          const SizedBox(height: 8),
          Text("ORDER ID: $transactionId", style: const TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold)),

          const SizedBox(height: 30),

          // SHARE AND DOWNLOAD BUTTONS
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    Share.share("Receipt from $storeName\nTotal: ₹${grandTotal.toStringAsFixed(2)}\nOrder ID: $transactionId");
                  },
                  icon: const Icon(Icons.share, size: 18),
                  label: const Text("Share"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue[50],
                    foregroundColor: const Color(0xFF1E3A8A),
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () async {
                    // 1. Capture the messenger before the async 'await'
                    final messenger = ScaffoldMessenger.of(context);

                    bool isSuccess = await PdfService.downloadReceipt(data, storeName);

                    if (isSuccess) {
                      // 2. Use the captured messenger to show the popup
                      messenger.showSnackBar(
                        SnackBar(
                          content: const Row(
                            children: [
                              Icon(Icons.check_circle, color: Colors.white),
                              SizedBox(width: 12),
                              Text("Bill Downloaded Successfully!",
                                  style: TextStyle(fontWeight: FontWeight.bold)),
                            ],
                          ),
                          backgroundColor: const Color(0xFF22C55E),
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          margin: const EdgeInsets.all(20),
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.download, size: 18),
                  label: const Text("Download"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1E3A8A),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
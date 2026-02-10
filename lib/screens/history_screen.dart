import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../widgets/receipt_bottom_sheet.dart'; // Import the new widget

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Scan History', style: GoogleFonts.inter(color: Colors.black, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: _historyData.length,
        itemBuilder: (context, index) {
          final data = _historyData[index];
          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(data['store'], style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w800, color: const Color(0xFF1E293B))),
                        const SizedBox(height: 4),
                        Text(data['date'], style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: const Color(0xFF64748B))),
                      ],
                    ),
                    Text('₹${data['total']}', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w900, color: const Color(0xFF334155))),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(8)),
                      child: Text('${data['items'].length} Items', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold, color: const Color(0xFF475569))),
                    ),

                    // --- View Receipt Button ---
                    InkWell(
                      onTap: () {
                        // Show the exact UI from your image
                        showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          backgroundColor: Colors.transparent,
                          builder: (context) => ReceiptBottomSheet(data: data),
                        );
                      },
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(color: const Color(0xFFEEF2FF), borderRadius: BorderRadius.circular(20)),
                        child: Row(
                          children: [
                            Text('View Receipt', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold, color: const Color(0xFF4F46E5))),
                            const SizedBox(width: 4),
                            const Icon(Icons.chevron_right, size: 16, color: Color(0xFF4F46E5)),
                          ],
                        ),
                      ),
                    ),
                  ],
                )
              ],
            ),
          );
        },
      ),
    );
  }
}

// --- 3. Mock Data for History ---
final List<Map<String, dynamic>> _historyData = [
  {
    'store': 'Reliance Smart, Mumbai',
    'date': '24 MAY 2024 • 14:30',
    'total': '1250',
    'items': [
      {'name': 'Maggi 2-Minute Noodles', 'qty': 9, 'price': 275},
      {'name': 'Amul Gold Milk (1L)', 'qty': 1, 'price': 275},
      {'name': 'Parle-G Gold Biscuits', 'qty': 1, 'price': 275},
      {'name': 'Tata Tea Gold (500g)', 'qty': 1, 'price': 275},
    ]
  },
  {
    'store': 'Big Bazaar, Bangalore',
    'date': '15 MAY 2024 • 11:15',
    'total': '450',
    'items': [
      {'name': 'Fortune Sun Lite Oil', 'qty': 2, 'price': 300},
      {'name': 'Coca Cola (2L)', 'qty': 1, 'price': 150},
    ]
  },
  {
    'store': 'D-Mart, Pune',
    'date': '02 MAY 2024 • 19:45',
    'total': '3200',
    'items': [
      {'name': 'Grocery Staples', 'qty': 12, 'price': 1200},
      {'name': 'Home Essentials', 'qty': 5, 'price': 2000},
    ]
  },
  {
    'store': 'Spencers, Kolkata',
    'date': '20 APR 2024 • 16:20',
    'total': '890',
    'items': [
      {'name': 'Fresh Vegetables', 'qty': 7, 'price': 890},
    ]
  },
];
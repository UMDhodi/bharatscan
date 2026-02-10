import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:qr_flutter/qr_flutter.dart';

class ReceiptBottomSheet extends StatelessWidget {
  final Map<String, dynamic> data;

  const ReceiptBottomSheet({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.90, // Covers 90% of screen
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // 1. Drag Handle & Header
          const SizedBox(height: 12),
          Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2)
              )
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                      color: const Color(0xFF312E81),
                      borderRadius: BorderRadius.circular(8)
                  ),
                  child: const Icon(Icons.verified_user, color: Colors.white, size: 16),
                ),
                const SizedBox(width: 12),
                Text(
                    'E-Receipt',
                    style: GoogleFonts.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF1E293B)
                    )
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        shape: BoxShape.circle
                    ),
                    child: const Icon(Icons.close, size: 18, color: Colors.black54),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          // 2. Scrollable Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 100),
              child: Column(
                children: [
                  // Store Header
                  Text(
                    data['store'] ?? 'Unknown Store',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: const Color(0xFF312E81)
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'CERTIFIED BHARATSCAN STORE',
                    style: GoogleFonts.inter(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5,
                        color: Colors.grey
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Grey Data Card
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Column(
                      children: [
                        _buildMetaRow('DATE & TIME', data['date'] ?? 'Just now'),
                        const SizedBox(height: 16),
                        _buildMetaRow('PAYMENT METHOD', 'UPI (PhonePe)'),
                        const SizedBox(height: 16),
                        _buildMetaRow('REFERENCE ID', 'BS9201928374'),

                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 20),
                          child: Divider(color: Color(0xFFCBD5E1)),
                        ),

                        // Items Header
                        Row(
                          children: [
                            Text(
                              'ITEMS DETAILED (${data['items']?.length ?? 0})',
                              style: GoogleFonts.inter(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: const Color(0xFF94A3B8),
                                  letterSpacing: 1
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Items List
                        if (data['items'] != null)
                          ...data['items'].map<Widget>((item) => Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                          item['name'],
                                          style: GoogleFonts.inter(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w700,
                                              color: const Color(0xFF334155)
                                          )
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                          'Quantity: ${item['qty']}',
                                          style: GoogleFonts.inter(
                                              fontSize: 12,
                                              color: const Color(0xFF64748B),
                                              fontWeight: FontWeight.w500
                                          )
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                    '₹${item['price']}',
                                    style: GoogleFonts.inter(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: const Color(0xFF334155)
                                    )
                                ),
                              ],
                            ),
                          )).toList(),

                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: Divider(color: Color(0xFFCBD5E1)), // Fixed: Removed 'style'
                        ),

                        _buildMetaRow(
                            'Includes GST (12%)',
                            '₹150',
                            valueColor: const Color(0xFF64748B)
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Total Amount
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                          'Total Paid',
                          style: GoogleFonts.inter(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF1E293B)
                          )
                      ),
                      Text(
                          '₹${data['total']}',
                          style: GoogleFonts.inter(
                              fontSize: 28,
                              fontWeight: FontWeight.w900,
                              color: const Color(0xFF312E81)
                          )
                      ),
                    ],
                  ),

                  const SizedBox(height: 40),

                  // QR Section
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                            color: Colors.black.withOpacity(0.08),
                            blurRadius: 24,
                            offset: const Offset(0, 8)
                        )
                      ],
                    ),
                    child: QrImageView(
                      data: "BHARATSCAN:${data['store']}:${data['total']}",
                      version: QrVersions.auto,
                      size: 160.0,
                      eyeStyle: const QrEyeStyle(
                          eyeShape: QrEyeShape.square,
                          color: Colors.black
                      ),
                      dataModuleStyle: const QrDataModuleStyle(
                          dataModuleShape: QrDataModuleShape.square,
                          color: Colors.black
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'VERIFY THIS QR AT THE EXIT GATE\nFOR SECURITY CLEARANCE.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF94A3B8),
                        letterSpacing: 1
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 3. Fixed Bottom Buttons
          Container(
            padding: const EdgeInsets.all(24),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Color(0xFFF1F5F9))),
            ),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {},
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      side: BorderSide(color: Colors.grey.shade200),
                      backgroundColor: const Color(0xFFF8FAFC),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)
                      ),
                    ),
                    icon: const Icon(Icons.share_outlined, size: 20, color: Color(0xFF475569)),
                    label: Text(
                        'Share',
                        style: GoogleFonts.inter(
                            color: const Color(0xFF475569),
                            fontWeight: FontWeight.bold
                        )
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: 2,
                  child: ElevatedButton.icon(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF312E81),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)
                      ),
                      elevation: 0,
                    ),
                    icon: const Icon(Icons.download_outlined, size: 20, color: Colors.white),
                    label: Text(
                        'Download E-Bill',
                        style: GoogleFonts.inter(
                            color: Colors.white,
                            fontWeight: FontWeight.bold
                        )
                    ),
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildMetaRow(String label, String value, {Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
            label,
            style: GoogleFonts.inter(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF94A3B8),
                letterSpacing: 0.5
            )
        ),
        Text(
            value,
            style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: valueColor ?? const Color(0xFF334155)
            )
        ),
      ],
    );
  }
}
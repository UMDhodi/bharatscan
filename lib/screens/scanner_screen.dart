import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart'; // REQUIRED FOR CART
import '../providers/cart_provider.dart'; // REQUIRED FOR CART
import '../models/product_model.dart';

class ScannerScreen extends StatefulWidget {
  final String storeId;

  const ScannerScreen({super.key, required this.storeId});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> with SingleTickerProviderStateMixin {
  MobileScannerController cameraController = MobileScannerController();
  bool isTorchOn = false;
  late AnimationController _animationController;
  bool _isScanning = true;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    cameraController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) async {
    if (!_isScanning) return;
    final String code = capture.barcodes.first.rawValue ?? '';
    if (code.isEmpty) return;

    setState(() => _isScanning = false);

    // FIX: Map the UI name to the Firestore Document ID shown in your image
    String firestoreStoreId;
    if (widget.storeId.contains("D-Mart")) {
      firestoreStoreId = "DMART_DELHI_001";
    } else if (widget.storeId.contains("Zudio")) {
      firestoreStoreId = "ZUDIO_KOLKATA_001"; // Matches your uploaded Firestore image
    } else {
      firestoreStoreId = widget.storeId;
    }

    try {
      final cleanCode = code.trim();
      final doc = await FirebaseFirestore.instance
          .collection('stores')
          .doc(firestoreStoreId)
          .collection('products')
          .doc(cleanCode)
          .get();

      if (doc.exists) {
        final product = Product.fromFirestore(doc.data()!);
        Provider.of<CartProvider>(context, listen: false).addItem(product);
        Navigator.pushReplacementNamed(context, '/cart', arguments: widget.storeId);
      } else {
        _handleScanError("Barcode $cleanCode not found in $firestoreStoreId");
      }
    } catch (e) {
      _handleScanError("Error: $e");
    }
  }

  void _handleScanError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );

    // Resume scanning after 2 seconds
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _isScanning = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          MobileScanner(
            controller: cameraController,
            onDetect: _onDetect,
            fit: BoxFit.cover,
          ),
          ScannerOverlay(animationController: _animationController),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.5),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Text(
                        'Scanning at ${widget.storeId}',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                _buildTorchButton(),
                const SizedBox(height: 60),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTorchButton() {
    return GestureDetector(
      onTap: () {
        setState(() => isTorchOn = !isTorchOn);
        cameraController.toggleTorch();
      },
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isTorchOn ? Colors.white : Colors.black.withOpacity(0.5),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white24),
            ),
            child: Icon(
              isTorchOn ? Icons.flash_on : Icons.flash_off,
              color: isTorchOn ? const Color(0xFF1E3A8A) : Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(height: 8),
          const Text('TORCH', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

// SCANNER OVERLAY CLASSES
class ScannerOverlay extends StatelessWidget {
  final AnimationController animationController;
  const ScannerOverlay({super.key, required this.animationController});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animationController,
      builder: (context, child) {
        return CustomPaint(
          painter: ScannerOverlayPainter(animationValue: animationController.value),
          child: Container(),
        );
      },
    );
  }
}

class ScannerOverlayPainter extends CustomPainter {
  final double animationValue;
  ScannerOverlayPainter({required this.animationValue});

  @override
  void paint(Canvas canvas, Size size) {
    final overlayPaint = Paint()..color = Colors.black.withOpacity(0.7)..style = PaintingStyle.fill;
    final scanAreaWidth = size.width * 0.8;
    final scanAreaHeight = size.width * 0.5;
    final scanAreaRect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2 - 50),
      width: scanAreaWidth,
      height: scanAreaHeight,
    );

    canvas.drawPath(
      Path.combine(
        PathOperation.difference,
        Path()..addRect(Rect.fromLTWH(0, 0, size.width, size.height)),
        Path()..addRRect(RRect.fromRectAndRadius(scanAreaRect, const Radius.circular(16))),
      ),
      overlayPaint,
    );

    final borderPaint = Paint()..color = Colors.white..style = PaintingStyle.stroke..strokeWidth = 4..strokeCap = StrokeCap.round;
    final path = Path();
    const cornerLength = 30.0;
    path.moveTo(scanAreaRect.left, scanAreaRect.top + cornerLength);
    path.lineTo(scanAreaRect.left, scanAreaRect.top);
    path.lineTo(scanAreaRect.left + cornerLength, scanAreaRect.top);
    path.moveTo(scanAreaRect.right - cornerLength, scanAreaRect.top);
    path.lineTo(scanAreaRect.right, scanAreaRect.top);
    path.lineTo(scanAreaRect.right, scanAreaRect.top + cornerLength);
    path.moveTo(scanAreaRect.left, scanAreaRect.bottom - cornerLength);
    path.lineTo(scanAreaRect.left, scanAreaRect.bottom);
    path.lineTo(scanAreaRect.left + cornerLength, scanAreaRect.bottom);
    path.moveTo(scanAreaRect.right - cornerLength, scanAreaRect.bottom);
    path.lineTo(scanAreaRect.right, scanAreaRect.bottom);
    path.lineTo(scanAreaRect.right, scanAreaRect.bottom - cornerLength);
    canvas.drawPath(path, borderPaint);

    final laserPaint = Paint()..color = Colors.red..style = PaintingStyle.stroke..strokeWidth = 2..maskFilter = const MaskFilter.blur(BlurStyle.solid, 2);
    final laserY = scanAreaRect.top + (scanAreaRect.height * animationValue);
    canvas.drawLine(Offset(scanAreaRect.left + 10, laserY), Offset(scanAreaRect.right - 10, laserY), laserPaint);
  }

  @override
  bool shouldRepaint(covariant ScannerOverlayPainter oldDelegate) => true;
}
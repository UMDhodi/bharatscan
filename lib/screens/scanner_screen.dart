import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'dart:math';
import '../models/product_model.dart';
import '../data/mock_data.dart'; // Ensure this file exists and has mockProducts

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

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

  void _onDetect(BarcodeCapture capture) {
    if (!_isScanning) return;
    final List<Barcode> barcodes = capture.barcodes;

    for (final barcode in barcodes) {
      final String code = barcode.rawValue ?? '';

      // Try to find the product in your mock data
      // If not found, pick a random one for demo purposes
      Product foundProduct = mockProducts.firstWhere(
            (p) => p.id == code,
        orElse: () => mockProducts[Random().nextInt(mockProducts.length)],
      );

      _returnProduct(foundProduct);
      return;
    }
  }

  void _simulateScan() {
    // Pick a random product from your existing list
    if (mockProducts.isNotEmpty) {
      final randomProduct = mockProducts[Random().nextInt(mockProducts.length)];
      _returnProduct(randomProduct);
    } else {
      // Fallback if mock_data is empty
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No mock products available in data file')),
      );
    }
  }

  void _returnProduct(Product product) {
    setState(() => _isScanning = false);
    // Return the actual Product object, not a Map
    Navigator.pop(context, product);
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

          // This is the widget that was causing the error
          ScannerOverlay(animationController: _animationController),

          SafeArea(
            child: Column(
              children: [
                // Top Bar
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.5),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'BARCODE ONLY',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                        ),
                      ),
                      const SizedBox(width: 40), // Spacer
                    ],
                  ),
                ),

                const Spacer(),

                // Instructions
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.6),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'Align barcode inside the frame',
                    style: TextStyle(color: Colors.white, fontSize: 14),
                  ),
                ),
                const SizedBox(height: 40),

                // Simulate Button
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton.icon(
                      onPressed: _simulateScan,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      icon: const Icon(Icons.bolt, color: Color(0xFF312E81)),
                      label: const Text('Simulate Scan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ),
                const SizedBox(height: 30),

                // Torch Button
                GestureDetector(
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
                          color: isTorchOn ? const Color(0xFF312E81) : Colors.white,
                          size: 24,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'TORCH',
                        style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// --- MISSING CLASSES RESTORED BELOW ---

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
    // 1. Dark Overlay with Cutout
    final overlayPaint = Paint()
      ..color = Colors.black.withOpacity(0.7)
      ..style = PaintingStyle.fill;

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

    // 2. White Corner Borders
    final borderPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    final path = Path();
    const cornerLength = 30.0;

    // Top Left
    path.moveTo(scanAreaRect.left, scanAreaRect.top + cornerLength);
    path.lineTo(scanAreaRect.left, scanAreaRect.top);
    path.lineTo(scanAreaRect.left + cornerLength, scanAreaRect.top);

    // Top Right
    path.moveTo(scanAreaRect.right - cornerLength, scanAreaRect.top);
    path.lineTo(scanAreaRect.right, scanAreaRect.top);
    path.lineTo(scanAreaRect.right, scanAreaRect.top + cornerLength);

    // Bottom Left
    path.moveTo(scanAreaRect.left, scanAreaRect.bottom - cornerLength);
    path.lineTo(scanAreaRect.left, scanAreaRect.bottom);
    path.lineTo(scanAreaRect.left + cornerLength, scanAreaRect.bottom);

    // Bottom Right
    path.moveTo(scanAreaRect.right - cornerLength, scanAreaRect.bottom);
    path.lineTo(scanAreaRect.right, scanAreaRect.bottom);
    path.lineTo(scanAreaRect.right, scanAreaRect.bottom - cornerLength);

    canvas.drawPath(path, borderPaint);

    // 3. Animated Red Laser
    final laserPaint = Paint()
      ..color = Colors.red
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..maskFilter = const MaskFilter.blur(BlurStyle.solid, 4);

    final laserY = scanAreaRect.top + (scanAreaRect.height * animationValue);
    canvas.drawLine(
      Offset(scanAreaRect.left + 10, laserY),
      Offset(scanAreaRect.right - 10, laserY),
      laserPaint,
    );
  }

  @override
  bool shouldRepaint(covariant ScannerOverlayPainter oldDelegate) {
    return oldDelegate.animationValue != animationValue;
  }
}
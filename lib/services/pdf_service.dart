import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:permission_handler/permission_handler.dart';

class PdfService {
  static Future<bool> downloadReceipt(Map<String, dynamic> data, String storeLabel) async {
    final pdf = pw.Document();
    final items = data['items'] as List? ?? [];

    // Use a font that supports the ₹ symbol
    final font = await PdfGoogleFonts.robotoRegular();
    final boldFont = await PdfGoogleFonts.robotoBold();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.roll80,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header
              pw.Center(child: pw.Text(storeLabel.toUpperCase(), style: pw.TextStyle(font: boldFont, fontSize: 14))),
              pw.Center(child: pw.Text("KOLKATA, WEST BENGAL", style: pw.TextStyle(font: font, fontSize: 9))),
              pw.Center(child: pw.Text("Order ID: ${data['transactionId']}", style: pw.TextStyle(font: font, fontSize: 8))),
              pw.SizedBox(height: 10),
              pw.Divider(thickness: 1),

              // Table Headers
              pw.Row(children: [
                pw.Expanded(flex: 3, child: pw.Text("ITEM", style: pw.TextStyle(font: boldFont, fontSize: 9))),
                pw.Expanded(child: pw.Text("PRICE", style: pw.TextStyle(font: boldFont, fontSize: 9), textAlign: pw.TextAlign.right)),
                pw.Expanded(child: pw.Text("QTY", style: pw.TextStyle(font: boldFont, fontSize: 9), textAlign: pw.TextAlign.right)),
              ]),
              pw.Divider(thickness: 0.5),

              // Items
              ...items.map((item) => pw.Padding(
                padding: const pw.EdgeInsets.symmetric(vertical: 2),
                child: pw.Row(children: [
                  pw.Expanded(flex: 3, child: pw.Text(item['name'] ?? 'Item', style: pw.TextStyle(font: font, fontSize: 9))),
                  pw.Expanded(child: pw.Text("Rs.${(item['finalPrice'] ?? 0).toStringAsFixed(2)}", textAlign: pw.TextAlign.right, style: pw.TextStyle(font: font, fontSize: 9))),
                  pw.Expanded(child: pw.Text("${item['qty'] ?? 1}", textAlign: pw.TextAlign.right, style: pw.TextStyle(font: font, fontSize: 9))),
                ]),
              )),

              pw.Divider(thickness: 1),

              // Summary Calculations
              _buildSummaryRow("GRAND TOTAL", "Rs.${(data['amount'] ?? 0).toStringAsFixed(2)}", boldFont, isBold: true),
              _buildSummaryRow("YOU SAVED", "Rs.${(data['totalSavings'] ?? 0).toStringAsFixed(2)}", font, isItalic: true),

              pw.SizedBox(height: 20),

              // Eco Badge
              pw.Center(
                child: pw.Container(
                  padding: const pw.EdgeInsets.all(6),
                  decoration: pw.BoxDecoration(border: pw.Border.all(width: 1)),
                  child: pw.Text(
                    "BharatScan: Digital Solutions for a Greener Planet.",
                    textAlign: pw.TextAlign.center,
                    style: pw.TextStyle(font: boldFont, fontSize: 7),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );

    // Save Logic
    try {
      if (Platform.isAndroid) {
        if (await Permission.manageExternalStorage.request().isGranted) {
          final Directory downloadsDir = Directory('/storage/emulated/0/Download');
          final String filePath = "${downloadsDir.path}/BharatScan_${data['transactionId']}.pdf";
          final File file = File(filePath);
          await file.writeAsBytes(await pdf.save());
          return true;
        }
      }
    } catch (e) {
      print("Error: $e");
    }
    return false;
  }

  static pw.Widget _buildSummaryRow(String label, String value, pw.Font font, {bool isBold = false, bool isItalic = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
        pw.Text(label, style: pw.TextStyle(font: font, fontSize: 9)),
        pw.Text(value, style: pw.TextStyle(font: font, fontSize: 9)),
      ]),
    );
  }
}
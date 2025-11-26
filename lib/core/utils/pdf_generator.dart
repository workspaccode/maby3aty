import 'dart:io';

import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../domain/entities/sale.dart';

class PdfGenerator {
  // Cache for Arabic fonts
  static pw.Font? _arabicFont;
  static pw.Font? _arabicFontBold;

  /// Load Arabic fonts from assets
  static Future<void> _loadArabicFonts() async {
    if (_arabicFont == null) {
      final regularFont = await rootBundle.load('assets/fonts/Cairo-Regular.ttf');
      final boldFont = await rootBundle.load('assets/fonts/Cairo-Bold.ttf');

      _arabicFont = pw.Font.ttf(regularFont);
      _arabicFontBold = pw.Font.ttf(boldFont);
    }
  }

  /// Generate professional invoice PDF from sale and save to Downloads
  static Future<File> generateInvoice(Sale sale) async {
    // Load Arabic fonts first
    await _loadArabicFonts();
    
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        textDirection: pw.TextDirection.rtl, // Support Arabic
        theme: pw.ThemeData.withFont(
          base: _arabicFont,
          bold: _arabicFontBold,
        ),
        build: (context) {
          return [
            // Header with pharmacy name
            _buildHeader(sale),
            pw.SizedBox(height: 30),

            // Invoice details bar
            _buildInvoiceDetailsBar(sale),
            pw.SizedBox(height: 25),

            // Customer and payment info
            _buildInfoSection(sale),
            pw.SizedBox(height: 25),

            // Items table
            _buildItemsTable(sale),
            pw.SizedBox(height: 25),

            // Totals section
            _buildTotalsSection(sale),
            pw.Spacer(),

            // Footer
            _buildFooter(),
          ];
        },
      ),
    );

    // Save to Downloads folder
    final downloadsDirectory = await _getDownloadsDirectory();
    final fileName =
        'invoice_${sale.id}_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.pdf';
    final file = File('${downloadsDirectory.path}/$fileName');

    await file.writeAsBytes(await pdf.save());

    return file;
  }

  /// Get Downloads directory
  static Future<Directory> _getDownloadsDirectory() async {
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      // For desktop, use downloads folder
      final String? downloadsPath =
          Platform.environment['USERPROFILE'] ?? Platform.environment['HOME'];

      if (downloadsPath != null) {
        final downloadsDir = Directory('$downloadsPath\\Downloads');
        if (await downloadsDir.exists()) {
          return downloadsDir;
        }
      }
    }

    // Fallback to temporary directory
    return await getTemporaryDirectory();
  }

  static pw.Widget _buildHeader(Sale sale) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(25),
      decoration: pw.BoxDecoration(
        gradient: const pw.LinearGradient(
          colors: [PdfColors.blue700, PdfColors.blue900],
          begin: pw.Alignment.topLeft,
          end: pw.Alignment.bottomRight,
        ),
        borderRadius: pw.BorderRadius.circular(15),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'Pharmacy POS',
                style: pw.TextStyle(
                  fontSize: 32,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.white,
                ),
              ),
              pw.SizedBox(height: 8),
              pw.Text(
                'Complete Pharmacy Management System',
                style: const pw.TextStyle(fontSize: 14, color: PdfColors.white),
              ),
            ],
          ),
          pw.Container(
            width: 80,
            height: 80,
            decoration: pw.BoxDecoration(
              color: PdfColors.white,
              shape: pw.BoxShape.circle,
            ),
            child: pw.Center(
              child: pw.Icon(
                const pw.IconData(0xe900), // Health icon
                size: 45,
                color: PdfColors.blue700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildInvoiceDetailsBar(Sale sale) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(vertical: 15, horizontal: 20),
      decoration: pw.BoxDecoration(
        color: PdfColors.grey200,
        borderRadius: pw.BorderRadius.circular(10),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          _buildDetailItem('Invoice #', '#${sale.id}'),
          _buildDetailItem(
            'Date',
            DateFormat('yyyy/MM/dd').format(sale.createdAt),
          ),
          _buildDetailItem('Time', DateFormat('HH:mm').format(sale.createdAt)),
        ],
      ),
    );
  }

  static pw.Widget _buildDetailItem(String label, String value) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          label,
          style: const pw.TextStyle(fontSize: 11, color: PdfColors.grey700),
        ),
        pw.SizedBox(height: 4),
        pw.Text(
          value,
          style: pw.TextStyle(fontSize: 15, fontWeight: pw.FontWeight.bold),
        ),
      ],
    );
  }

  static pw.Widget _buildInfoSection(Sale sale) {
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Expanded(
          child: _buildInfoCard('Customer Info', [
            if (sale.customerName != null)
              _buildInfoRow('Name:', sale.customerName!)
            else
              _buildInfoRow('Name:', 'Cash Customer'),
          ]),
        ),
        pw.SizedBox(width: 15),
        pw.Expanded(
          child: _buildInfoCard('Payment Info', [
            _buildInfoRow(
              'Method:',
              sale.paymentMethod == 'cash'
                  ? 'Cash'
                  : sale.paymentMethod == 'card'
                  ? 'Card'
                  : 'Credit',
            ),
            _buildInfoRow('Cashier:', sale.userName ?? 'Unknown'),
          ]),
        ),
      ],
    );
  }

  static pw.Widget _buildInfoCard(String title, List<pw.Widget> children) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(15),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300, width: 1.5),
        borderRadius: pw.BorderRadius.circular(10),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            title,
            style: pw.TextStyle(
              fontSize: 14,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.blue900,
            ),
          ),
          pw.Divider(thickness: 1.5),
          pw.SizedBox(height: 8),
          ...children,
        ],
      ),
    );
  }

  static pw.Widget _buildInfoRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 6),
      child: pw.Row(
        children: [
          pw.Text(
            label,
            style: const pw.TextStyle(fontSize: 11, color: PdfColors.grey700),
          ),
          pw.SizedBox(width: 8),
          pw.Text(
            value,
            style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildItemsTable(Sale sale) {
    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey300),
      columnWidths: {
        0: const pw.FlexColumnWidth(3),
        1: const pw.FlexColumnWidth(1),
        2: const pw.FlexColumnWidth(2),
        3: const pw.FlexColumnWidth(2),
      },
      children: [
        // Header row
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: PdfColors.blue700),
          children: [
            _buildTableCell('Product', header: true),
            _buildTableCell('Qty', header: true),
            _buildTableCell('Unit Price', header: true),
            _buildTableCell('Total', header: true),
          ],
        ),
        // Data rows
        ...sale.items.map((item) {
          return pw.TableRow(
            decoration: pw.BoxDecoration(
              color: sale.items.indexOf(item).isEven
                  ? PdfColors.grey100
                  : PdfColors.white,
            ),
            children: [
              _buildTableCell(item.productName),
              _buildTableCell('${item.quantity.toInt()}'),
              _buildTableCell('${item.unitPrice.toStringAsFixed(2)} EGP'),
              _buildTableCell('${item.totalPrice.toStringAsFixed(2)} EGP'),
            ],
          );
        }),
      ],
    );
  }

  static pw.Widget _buildTableCell(String text, {bool header = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(10),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: header ? 13 : 11,
          fontWeight: header ? pw.FontWeight.bold : pw.FontWeight.normal,
          color: header ? PdfColors.white : PdfColors.black,
        ),
        textAlign: header ? pw.TextAlign.center : pw.TextAlign.left,
      ),
    );
  }

  static pw.Widget _buildTotalsSection(Sale sale) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(20),
      decoration: pw.BoxDecoration(
        gradient: const pw.LinearGradient(
          colors: [PdfColors.blue50, PdfColors.blue100],
          begin: pw.Alignment.topLeft,
          end: pw.Alignment.bottomRight,
        ),
        borderRadius: pw.BorderRadius.circular(12),
        border: pw.Border.all(color: PdfColors.blue300, width: 2),
      ),
      child: pw.Column(
        children: [
          _buildTotalRow(
            'Subtotal:',
            '${sale.totalAmount.toStringAsFixed(2)} EGP',
          ),
          pw.SizedBox(height: 10),
          _buildTotalRow(
            'Discount:',
            '${sale.discount.toStringAsFixed(2)} EGP',
            color: PdfColors.red600,
          ),
          pw.Divider(thickness: 2, color: PdfColors.blue400),
          pw.SizedBox(height: 10),
          pw.Container(
            padding: const pw.EdgeInsets.all(12),
            decoration: pw.BoxDecoration(
              color: PdfColors.blue700,
              borderRadius: pw.BorderRadius.circular(8),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  'TOTAL:',
                  style: pw.TextStyle(
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.white,
                  ),
                ),
                pw.Text(
                  '${sale.finalAmount.toStringAsFixed(2)} EGP',
                  style: pw.TextStyle(
                    fontSize: 20,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildTotalRow(
    String label,
    String value, {
    PdfColor? color,
  }) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(
          label,
          style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
        ),
        pw.Text(
          value,
          style: pw.TextStyle(
            fontSize: 14,
            fontWeight: pw.FontWeight.bold,
            color: color ?? PdfColors.grey800,
          ),
        ),
      ],
    );
  }

  static pw.Widget _buildFooter() {
    return pw.Column(
      children: [
        pw.Divider(),
        pw.SizedBox(height: 10),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.center,
          children: [
            pw.Text(
              'Thank you for your business!',
              style: pw.TextStyle(
                fontSize: 12,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.grey700,
              ),
              textAlign: pw.TextAlign.center,
            ),
          ],
        ),
        pw.SizedBox(height: 10),
        pw.Container(
          padding: const pw.EdgeInsets.all(10),
          decoration: pw.BoxDecoration(
            color: PdfColors.grey100,
            borderRadius: pw.BorderRadius.circular(8),
          ),
          child: pw.Text(
            'Generated on ${DateFormat('yyyy-MM-dd HH:mm').format(DateTime.now())}',
            style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600),
            textAlign: pw.TextAlign.center,
          ),
        ),
      ],
    );
  }

  static pw.Widget _buildContactInfo() {
    return pw.Column(
      children: [
        pw.Text(
          'Pharmacy Management System',
          style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold),
          textAlign: pw.TextAlign.center,
        ),
        pw.SizedBox(height: 5),
        pw.Text(
          'Phone: 0123456789 | Email: info@pharmacy.com',
          style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600),
          textAlign: pw.TextAlign.center,
        ),
      ],
    );
  }
}

import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';
import '../models/order.dart';

class PdfGenerator {
  static Future<void> shareOrderReceipt(Order order) async {
    final pdf = pw.Document();
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(36),
        build: (ctx) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            // Header
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('MediQuick',
                        style: pw.TextStyle(
                            fontSize: 22, fontWeight: pw.FontWeight.bold)),
                    pw.SizedBox(height: 2),
                    pw.Text('Order Receipt',
                        style: const pw.TextStyle(
                            fontSize: 11, color: PdfColors.grey600)),
                  ],
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text(order.invoiceNo.isNotEmpty ? order.invoiceNo : 'DRAFT',
                        style: pw.TextStyle(
                            fontSize: 12, fontWeight: pw.FontWeight.bold)),
                    pw.SizedBox(height: 2),
                    pw.Text(_formatDate(order.date),
                        style: const pw.TextStyle(
                            fontSize: 10, color: PdfColors.grey600)),
                  ],
                ),
              ],
            ),
            pw.SizedBox(height: 14),
            pw.Divider(color: PdfColors.grey300),
            pw.SizedBox(height: 10),

            // Store
            pw.Text('Store',
                style: const pw.TextStyle(
                    fontSize: 9, color: PdfColors.grey500)),
            pw.SizedBox(height: 3),
            pw.Text(order.storeName,
                style: pw.TextStyle(
                    fontSize: 14, fontWeight: pw.FontWeight.bold)),

            if (order.notes.isNotEmpty) ...[
              pw.SizedBox(height: 6),
              pw.Text('Notes: ${order.notes}',
                  style: const pw.TextStyle(
                      fontSize: 10, color: PdfColors.grey700)),
            ],

            pw.SizedBox(height: 14),
            pw.Divider(color: PdfColors.grey300),
            pw.SizedBox(height: 6),

            // Table header
            pw.Row(children: [
              pw.Expanded(
                  flex: 4,
                  child: pw.Text('Medicine',
                      style: pw.TextStyle(
                          fontSize: 10, fontWeight: pw.FontWeight.bold))),
              pw.Expanded(
                  flex: 1,
                  child: pw.Text('Qty',
                      style: pw.TextStyle(
                          fontSize: 10, fontWeight: pw.FontWeight.bold),
                      textAlign: pw.TextAlign.center)),
              pw.Expanded(
                  flex: 2,
                  child: pw.Text('Unit Price',
                      style: pw.TextStyle(
                          fontSize: 10, fontWeight: pw.FontWeight.bold),
                      textAlign: pw.TextAlign.right)),
              pw.Expanded(
                  flex: 2,
                  child: pw.Text('Total',
                      style: pw.TextStyle(
                          fontSize: 10, fontWeight: pw.FontWeight.bold),
                      textAlign: pw.TextAlign.right)),
            ]),
            pw.SizedBox(height: 4),
            pw.Divider(color: PdfColors.grey200),

            // Items
            ...order.items.map((item) => pw.Padding(
                  padding: const pw.EdgeInsets.symmetric(vertical: 5),
                  child: pw.Row(children: [
                    pw.Expanded(
                        flex: 4,
                        child: pw.Text(item.medicine.name,
                            style: const pw.TextStyle(fontSize: 10))),
                    pw.Expanded(
                        flex: 1,
                        child: pw.Text('${item.quantity}',
                            style: const pw.TextStyle(fontSize: 10),
                            textAlign: pw.TextAlign.center)),
                    pw.Expanded(
                        flex: 2,
                        child: pw.Text(
                            'Rs. ${item.medicine.price.toStringAsFixed(0)}',
                            style: const pw.TextStyle(fontSize: 10),
                            textAlign: pw.TextAlign.right)),
                    pw.Expanded(
                        flex: 2,
                        child: pw.Text(
                            'Rs. ${item.subtotal.toStringAsFixed(0)}',
                            style: pw.TextStyle(
                                fontSize: 10,
                                fontWeight: pw.FontWeight.bold),
                            textAlign: pw.TextAlign.right)),
                  ]),
                )),

            pw.Divider(color: PdfColors.grey300),
            pw.SizedBox(height: 6),

            // Total
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                    'Order Total  (${order.totalUnits} units, ${order.items.length} medicines)',
                    style: pw.TextStyle(
                        fontSize: 12, fontWeight: pw.FontWeight.bold)),
                pw.Text('Rs. ${order.computedTotal.toStringAsFixed(0)}',
                    style: pw.TextStyle(
                        fontSize: 16, fontWeight: pw.FontWeight.bold)),
              ],
            ),

            pw.Spacer(),
            pw.Divider(color: PdfColors.grey200),
            pw.Center(
              child: pw.Text('Generated by MediQuick',
                  style: const pw.TextStyle(
                      fontSize: 9, color: PdfColors.grey400)),
            ),
          ],
        ),
      ),
    );

    final bytes = await pdf.save();
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/MediQuick_${order.invoiceNo.isNotEmpty ? order.invoiceNo : 'DRAFT'}.pdf');
    await file.writeAsBytes(bytes);
    await Share.shareXFiles(
      [XFile(file.path)],
      subject: 'Order Receipt — ${order.storeName}',
    );
  }

  static Future<void> shareDailySummary({
    required String date,
    required List<Order> orders,
    required double total,
  }) async {
    final pdf = pw.Document();
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(36),
        build: (ctx) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text('MediQuick',
                style: pw.TextStyle(
                    fontSize: 22, fontWeight: pw.FontWeight.bold)),
            pw.Text('Daily Sales Report',
                style: const pw.TextStyle(
                    fontSize: 13, color: PdfColors.grey600)),
            pw.SizedBox(height: 4),
            pw.Text(date,
                style: const pw.TextStyle(
                    fontSize: 11, color: PdfColors.grey700)),
            pw.SizedBox(height: 14),
            pw.Divider(color: PdfColors.grey300),
            pw.SizedBox(height: 10),

            ...orders.asMap().entries.map((entry) {
              final i = entry.key + 1;
              final o = entry.value;
              return pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 12),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text('#$i  ${o.storeName}',
                            style: pw.TextStyle(
                                fontSize: 12,
                                fontWeight: pw.FontWeight.bold)),
                        pw.Text('Rs. ${o.totalAmount.toStringAsFixed(0)}',
                            style: pw.TextStyle(
                                fontSize: 12,
                                fontWeight: pw.FontWeight.bold)),
                      ],
                    ),
                    pw.SizedBox(height: 2),
                    pw.Text(
                        '${o.items.length} medicines · ${o.totalUnits} units',
                        style: const pw.TextStyle(
                            fontSize: 10, color: PdfColors.grey600)),
                    pw.SizedBox(height: 8),
                    pw.Divider(color: PdfColors.grey200, thickness: 0.5),
                  ],
                ),
              );
            }),

            pw.SizedBox(height: 8),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                    'Grand Total  (${orders.length} store${orders.length == 1 ? '' : 's'})',
                    style: pw.TextStyle(
                        fontSize: 13, fontWeight: pw.FontWeight.bold)),
                pw.Text('Rs. ${total.toStringAsFixed(0)}',
                    style: pw.TextStyle(
                        fontSize: 18, fontWeight: pw.FontWeight.bold)),
              ],
            ),

            pw.Spacer(),
            pw.Divider(color: PdfColors.grey200),
            pw.Center(
              child: pw.Text('Generated by MediQuick',
                  style: const pw.TextStyle(
                      fontSize: 9, color: PdfColors.grey400)),
            ),
          ],
        ),
      ),
    );

    final bytes = await pdf.save();
    final dir = await getTemporaryDirectory();
    final safeDate = date.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_');
    final file = File('${dir.path}/MediQuick_$safeDate.pdf');
    await file.writeAsBytes(bytes);
    await Share.shareXFiles(
      [XFile(file.path)],
      subject: 'Daily Sales Report — $date',
    );
  }

  static String _formatDate(DateTime dt) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final h = dt.hour > 12
        ? dt.hour - 12
        : dt.hour == 0
            ? 12
            : dt.hour;
    final m = dt.minute.toString().padLeft(2, '0');
    final ampm = dt.hour >= 12 ? 'PM' : 'AM';
    return '${months[dt.month - 1]} ${dt.day}, ${dt.year}  $h:$m $ampm';
  }
}

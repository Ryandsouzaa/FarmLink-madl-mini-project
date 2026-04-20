import 'package:flutter/foundation.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../models/farmer_order.dart';
import '../screens/farmer_order_detail_screen.dart';

class InvoiceGenerator {
  static Future<void> generateAndPrintInvoice(dynamic order) async {
    final pw.Document pdf = pw.Document();

    String orderCode = '';
    String dateLabel = '';
    String status = '';
    String deliveryLocation = '';
    String paymentMethod = '';
    String itemName = '';
    String quantityText = '';
    double totalAmount = 0.0;

    // Support either FarmerOrder or FarmerOrderDetailData
    if (order is FarmerOrder) {
      orderCode = order.orderCode;
      dateLabel = order.orderedOn;
      status = order.status.name;
      deliveryLocation = order.deliveryAddress ?? '';
      paymentMethod = order.paymentMethod ?? '';
      itemName = order.buyerName;
      quantityText = '${order.quantityKg} kg';
      totalAmount = order.totalPrice;
    } else if (order is FarmerOrderDetailData) {
      orderCode = order.orderCode;
      dateLabel = order.deliveredOn;
      status = 'Completed';
      deliveryLocation = order.deliveryAddress;
      paymentMethod = order.paymentMethod;
      if (order.items.isNotEmpty) {
        itemName = order.items.first.name;
        quantityText = order.items.first.quantityText;
      } else {
        itemName = 'Unknown Item';
        quantityText = '0 kg';
      }
      // totalText might look like "RS 300.00", we parse if possible
      totalAmount =
          double.tryParse(order.totalText.replaceAll(RegExp(r'[^0-9.]'), '')) ??
          0.0;
    }

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: <pw.Widget>[
              pw.Header(
                level: 0,
                child: pw.Text(
                  'FarmLink Marketplace Invoice',
                  style: pw.TextStyle(
                    fontSize: 24,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
              pw.SizedBox(height: 10),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: <pw.Widget>[
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: <pw.Widget>[
                      pw.Text('Order ID: $orderCode'),
                      pw.Text('Date: $dateLabel'),
                      pw.Text('Status: $status'),
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: <pw.Widget>[
                      pw.Text('Delivery Location:'),
                      pw.Text(deliveryLocation),
                      pw.Text('Payment: $paymentMethod'),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(height: 20),
              pw.Divider(),
              pw.SizedBox(height: 10),
              pw.Text(
                'Order Items',
                style: pw.TextStyle(
                  fontSize: 18,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 10),

              pw.TableHelper.fromTextArray(
                context: context,
                border: null,
                headerAlignment: pw.Alignment.centerLeft,
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                cellAlignment: pw.Alignment.centerLeft,
                data: <List<String>>[
                  <String>['Item/Buyer', 'Quantity', 'Amount'],
                  <String>[
                    itemName,
                    quantityText,
                    'RS ${totalAmount.toStringAsFixed(2)}',
                  ],
                ],
              ),

              pw.Divider(),
              pw.SizedBox(height: 10),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.end,
                children: <pw.Widget>[
                  pw.Expanded(flex: 2, child: pw.SizedBox()),
                  pw.Expanded(
                    flex: 1,
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: <pw.Widget>[
                        pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: <pw.Widget>[
                            pw.Text('Subtotal:'),
                            pw.Text('RS ${totalAmount.toStringAsFixed(2)}'),
                          ],
                        ),
                        pw.Divider(),
                        pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: <pw.Widget>[
                            pw.Text(
                              'Total:',
                              style: pw.TextStyle(
                                fontWeight: pw.FontWeight.bold,
                              ),
                            ),
                            pw.Text(
                              'RS ${totalAmount.toStringAsFixed(2)}',
                              style: pw.TextStyle(
                                fontWeight: pw.FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              pw.Spacer(),
              pw.Center(
                child: pw.Text(
                  'Thank you for using FarmLink!',
                  style: const pw.TextStyle(
                    fontSize: 12,
                    color: PdfColors.grey,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );

    try {
      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => pdf.save(),
        name: 'Invoice_$orderCode.pdf',
      );
    } catch (e) {
      debugPrint('Error generating PDF: $e');
    }
  }
}

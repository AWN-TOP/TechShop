import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import 'order_model.dart';

class OrderPdfService {
  static const _purple = PdfColor.fromInt(0xFF6C5CE7);
  static const _ink = PdfColor.fromInt(0xFF172033);
  static const _muted = PdfColor.fromInt(0xFF667085);
  static const _line = PdfColor.fromInt(0xFFE4E7EC);

  Future<void> shareOrder(Order order, {String languageCode = 'en'}) async {
    final bytes = await buildOrdersPdf([order], languageCode: languageCode);
    await Printing.sharePdf(
      bytes: bytes,
      filename: 'AWN_order_${_shortId(order.id)}.pdf',
    );
  }

  Future<void> shareOrders(
    List<Order> orders, {
    String languageCode = 'en',
  }) async {
    final bytes = await buildOrdersPdf(orders, languageCode: languageCode);
    await Printing.sharePdf(bytes: bytes, filename: 'AWN_orders.pdf');
  }

  Future<Uint8List> buildOrdersPdf(
    List<Order> orders, {
    String languageCode = 'en',
  }) async {
    final logoData = await rootBundle.load('assets/logo/awn_light.png');
    final logo = pw.MemoryImage(logoData.buffer.asUint8List());
    final regular = pw.Font.ttf(
      await rootBundle.load(
        'assets/fonts/grandis_extended/GrandisExtended-Regular.ttf',
      ),
    );
    final bold = pw.Font.ttf(
      await rootBundle.load(
        'assets/fonts/grandis_extended/GrandisExtended-Bold.ttf',
      ),
    );
    final theme = pw.ThemeData.withFont(base: regular, bold: bold);
    final french = languageCode == 'fr';
    String text(String en, String fr) => french ? fr : en;

    final document = pw.Document();
    document.addPage(
      pw.MultiPage(
        pageTheme: pw.PageTheme(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(34),
          theme: theme,
        ),
        header: (context) => pw.Padding(
          padding: const pw.EdgeInsets.only(bottom: 18),
          child: pw.Row(
            children: [
              pw.Image(logo, width: 92, height: 40, fit: pw.BoxFit.contain),
              pw.Spacer(),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text(
                    orders.length == 1
                        ? text('ORDER RECEIPT', 'REÇU DE COMMANDE')
                        : text('ORDERS REPORT', 'RAPPORT DES COMMANDES'),
                    style: pw.TextStyle(
                      fontSize: 15,
                      fontWeight: pw.FontWeight.bold,
                      color: _purple,
                    ),
                  ),
                  pw.SizedBox(height: 3),
                  pw.Text(
                    text('AWN Tech Store', 'AWN Tech Store'),
                    style: const pw.TextStyle(fontSize: 9, color: _muted),
                  ),
                ],
              ),
            ],
          ),
        ),
        footer: (context) => pw.Padding(
          padding: const pw.EdgeInsets.only(top: 12),
          child: pw.Row(
            children: [
              pw.Text(
                text(
                  'Thank you for shopping with AWN.',
                  'Merci pour votre commande chez AWN.',
                ),
                style: const pw.TextStyle(fontSize: 8, color: _muted),
              ),
              pw.Spacer(),
              pw.Text(
                '${context.pageNumber} / ${context.pagesCount}',
                style: const pw.TextStyle(fontSize: 8, color: _muted),
              ),
            ],
          ),
        ),
        build: (context) => [
          for (var i = 0; i < orders.length; i++) ...[
            if (i > 0) pw.NewPage(),
            ..._orderWidgets(orders[i], text),
          ],
        ],
      ),
    );
    return document.save();
  }

  List<pw.Widget> _orderWidgets(
    Order order,
    String Function(String en, String fr) text,
  ) {
    final subtotal = order.items.fold<double>(
      0,
      (sum, item) => sum + item.subtotal,
    );
    final itemCount = order.items.fold<int>(
      0,
      (sum, item) => sum + item.quantity,
    );
    final delivery = [
      if (order.address.isNotEmpty) order.address,
      if (order.city.isNotEmpty) order.city,
    ].join(', ');

    return [
      pw.Container(
        padding: const pw.EdgeInsets.all(14),
        decoration: pw.BoxDecoration(
          color: const PdfColor.fromInt(0xFFF6F4FF),
          borderRadius: pw.BorderRadius.circular(8),
          border: pw.Border.all(color: _line),
        ),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Row(
              children: [
                pw.Expanded(
                  child: pw.Text(
                    '${text('Order', 'Commande')} #${_shortId(order.id)}',
                    style: pw.TextStyle(
                      fontSize: 16,
                      fontWeight: pw.FontWeight.bold,
                      color: _ink,
                    ),
                  ),
                ),
                pw.Text(
                  order.status.toUpperCase(),
                  style: pw.TextStyle(
                    fontSize: 9,
                    fontWeight: pw.FontWeight.bold,
                    color: _purple,
                  ),
                ),
              ],
            ),
            pw.SizedBox(height: 7),
            pw.Text(
              '${text('Order date', 'Date de commande')}: ${_formatDate(order.createdAt)}',
              style: const pw.TextStyle(fontSize: 9, color: _muted),
            ),
            pw.Text(
              '${text('Full reference', 'Référence complète')}: ${order.id}',
              style: const pw.TextStyle(fontSize: 7, color: _muted),
            ),
          ],
        ),
      ),
      pw.SizedBox(height: 16),
      pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Expanded(
            child: _infoBlock(text('CUSTOMER', 'CLIENT'), [
              order.userName.isEmpty ? '-' : order.userName,
              if (order.phone.isNotEmpty) order.phone,
              '${text('Customer ID', 'ID client')}: ${order.userId}',
            ]),
          ),
          pw.SizedBox(width: 16),
          pw.Expanded(
            child: _infoBlock(
              text('DELIVERY & PAYMENT', 'LIVRAISON & PAIEMENT'),
              [
                if (delivery.isNotEmpty) delivery,
                if (order.paymentMethod.isNotEmpty) order.paymentMethod,
                '$itemCount ${text('item(s)', 'article(s)')}',
              ],
            ),
          ),
        ],
      ),
      pw.SizedBox(height: 18),
      pw.TableHelper.fromTextArray(
        headerStyle: pw.TextStyle(
          fontSize: 9,
          fontWeight: pw.FontWeight.bold,
          color: PdfColors.white,
        ),
        headerDecoration: const pw.BoxDecoration(color: _purple),
        cellStyle: const pw.TextStyle(fontSize: 9, color: _ink),
        cellPadding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        cellAlignment: pw.Alignment.centerLeft,
        headerAlignment: pw.Alignment.centerLeft,
        oddRowDecoration: const pw.BoxDecoration(
          color: PdfColor.fromInt(0xFFF9FAFB),
        ),
        columnWidths: const {
          0: pw.FlexColumnWidth(4),
          1: pw.FlexColumnWidth(1.5),
          2: pw.FlexColumnWidth(0.7),
          3: pw.FlexColumnWidth(1.5),
        },
        headers: [
          text('Product', 'Produit'),
          text('Unit price', 'Prix unitaire'),
          text('Qty', 'Qté'),
          text('Total', 'Total'),
        ],
        data: [
          for (final item in order.items)
            [
              item.name,
              '${item.price.toStringAsFixed(2)} MAD',
              '${item.quantity}',
              '${item.subtotal.toStringAsFixed(2)} MAD',
            ],
        ],
      ),
      pw.SizedBox(height: 12),
      pw.Align(
        alignment: pw.Alignment.centerRight,
        child: pw.Container(
          width: 225,
          padding: const pw.EdgeInsets.all(12),
          decoration: pw.BoxDecoration(
            border: pw.Border.all(color: _line),
            borderRadius: pw.BorderRadius.circular(6),
          ),
          child: pw.Column(
            children: [
              _amountRow(text('Subtotal', 'Sous-total'), subtotal),
              if (order.discount > 0)
                _amountRow(
                  '${text('Discount', 'Remise')}${order.promoCode.isEmpty ? '' : ' (${order.promoCode})'}',
                  -order.discount,
                ),
              _amountRow(text('Shipping', 'Livraison'), order.shipping),
              pw.Divider(color: _line, height: 12),
              _amountRow(
                text('GRAND TOTAL', 'TOTAL GÉNÉRAL'),
                order.total,
                emphasized: true,
              ),
            ],
          ),
        ),
      ),
      pw.SizedBox(height: 16),
      pw.Text(
        '${text('Generated on', 'Généré le')}: ${_formatDate(DateTime.now())}',
        style: const pw.TextStyle(fontSize: 7.5, color: _muted),
      ),
    ];
  }

  pw.Widget _infoBlock(String title, List<String> lines) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: const pw.BoxDecoration(
        border: pw.Border(bottom: pw.BorderSide(color: _line)),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            title,
            style: pw.TextStyle(
              fontSize: 8,
              fontWeight: pw.FontWeight.bold,
              color: _purple,
            ),
          ),
          pw.SizedBox(height: 6),
          for (final line in lines)
            pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 3),
              child: pw.Text(
                line,
                style: const pw.TextStyle(fontSize: 8.5, color: _ink),
              ),
            ),
        ],
      ),
    );
  }

  pw.Widget _amountRow(String label, double amount, {bool emphasized = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Row(
        children: [
          pw.Expanded(
            child: pw.Text(
              label,
              style: pw.TextStyle(
                fontSize: emphasized ? 10 : 8.5,
                fontWeight: emphasized
                    ? pw.FontWeight.bold
                    : pw.FontWeight.normal,
              ),
            ),
          ),
          pw.Text(
            '${amount.toStringAsFixed(2)} MAD',
            style: pw.TextStyle(
              fontSize: emphasized ? 10 : 8.5,
              fontWeight: emphasized
                  ? pw.FontWeight.bold
                  : pw.FontWeight.normal,
              color: emphasized ? _purple : _ink,
            ),
          ),
        ],
      ),
    );
  }

  static String _shortId(String id) =>
      id.length > 8 ? id.substring(0, 8).toUpperCase() : id.toUpperCase();

  static String _formatDate(DateTime? date) {
    if (date == null) return '-';
    String two(int value) => value.toString().padLeft(2, '0');
    return '${two(date.day)}/${two(date.month)}/${date.year} '
        '${two(date.hour)}:${two(date.minute)}';
  }
}

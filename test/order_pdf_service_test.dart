import 'package:flutter_test/flutter_test.dart';
import 'package:tech_shop/features/cart/cart_provider.dart';
import 'package:tech_shop/features/orders/order_model.dart';
import 'package:tech_shop/features/orders/order_pdf_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('builds a branded PDF receipt with order details', () async {
    final order = Order(
      id: 'order-test-123456',
      userId: 'customer-1',
      userName: 'Test Customer',
      phone: '+212600000000',
      address: '12 Test Street',
      city: 'Casablanca',
      paymentMethod: 'CMI à la livraison',
      promoCode: 'AWN10',
      discount: 50,
      shipping: 40,
      total: 490,
      status: 'en attente',
      createdAt: DateTime(2027, 1, 2, 14, 30),
      items: const [
        CartItem(
          productId: 'product-1',
          name: 'AWN Gaming Keyboard',
          imageUrl: '',
          price: 500,
          quantity: 1,
        ),
      ],
    );

    final bytes = await OrderPdfService().buildOrdersPdf([order]);

    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
    expect(bytes.length, greaterThan(5000));

    final reportBytes = await OrderPdfService().buildOrdersPdf([order, order]);
    expect(String.fromCharCodes(reportBytes.take(5)), '%PDF-');
    expect(reportBytes.length, greaterThan(bytes.length));

    final frenchBytes = await OrderPdfService().buildOrdersPdf([
      Order(
        id: 'order-test-123456',
        userId: 'customer-1',
        userName: 'Client Élégance',
        phone: '+212600000000',
        address: '12 rue de l’Église',
        city: 'Casablanca',
        paymentMethod: 'CMI à la livraison',
        promoCode: 'AWN10',
        discount: 50,
        shipping: 40,
        total: 490,
        status: 'en préparation',
        createdAt: DateTime(2027, 1, 2, 14, 30),
        items: const [
          CartItem(
            productId: 'product-1',
            name: 'Clavier mécanique — édition spéciale',
            imageUrl: '',
            price: 500,
            quantity: 1,
          ),
        ],
      ),
    ], languageCode: 'fr');
    expect(String.fromCharCodes(frenchBytes.take(5)), '%PDF-');
    expect(frenchBytes.length, greaterThan(5000));
  });
}

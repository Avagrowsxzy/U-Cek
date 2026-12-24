import 'package:flutter_test/flutter_test.dart';
import 'package:ucek/utils/receipt_parser.dart';

void main() {
  test('parses Indonesian receipt total and food category', () {
    final receipt = parseReceipt('KEDAI AYAM\nAyam Geprek 25.000\nSubtotal 25.000\nTOTAL BAYAR 25.000');
    expect(receipt.store, 'KEDAI AYAM');
    expect(receipt.total, 25000);
    expect(receipt.category, 'Makan');
  });
}

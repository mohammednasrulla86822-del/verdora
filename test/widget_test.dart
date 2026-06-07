import 'package:flutter_test/flutter_test.dart';
import 'package:verdore/features/cart/domain/cart_item.dart';
import 'package:verdore/core/data/mock_data.dart';

void main() {
  test('CartItem lineTotal multiplies quantity and price', () {
    final p = MockData.products.first;
    final item = CartItem(product: p, quantity: 3);
    expect(item.lineTotal, p.price * 3);
  });
}

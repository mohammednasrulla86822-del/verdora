import 'dart:async';

import '../domain/product.dart';
import '../../../core/data/mock_data.dart';

class ProductRepository {
  ProductRepository();

  /// Simulates a network read. Adds latency on first call, cached after.
  Future<List<Product>> fetchAll({Duration delay = const Duration(milliseconds: 320)}) async {
    await Future<void>.delayed(delay);
    return MockData.products;
  }

  Future<List<Product>> fetchByCategory(ProductCategory category,
      {Duration delay = const Duration(milliseconds: 220)}) async {
    await Future<void>.delayed(delay);
    return MockData.products.where((p) => p.category == category).toList();
  }

  Future<Product?> fetchById(String id) async {
    await Future<void>.delayed(const Duration(milliseconds: 120));
    final hit = MockData.products.where((p) => p.id == id).toList();
    return hit.isEmpty ? null : hit.first;
  }
}

import 'package:equatable/equatable.dart';

enum ProductCategory {
  vegetables('Vegetables', '🥬'),
  herbs('Herbs', '🌿'),
  plants('Plants', '🪴'),
  saplings('Saplings', '🌳'),
  seeds('Seeds', '🌾'),
  tools('Tools', '🔧'),
  organics('Organics', '🍯');

  const ProductCategory(this.label, this.emoji);
  final String label;
  final String emoji;

  static ProductCategory fromKey(String key) =>
      ProductCategory.values.firstWhere(
        (c) => c.name == key,
        orElse: () => ProductCategory.vegetables,
      );
}

enum ProductBadge {
  fresh('FRESH'),
  organic('ORGANIC'),
  sale('SALE'),
  newItem('NEW'),
  rare('RARE'),
  premium('PREMIUM'),
  bestseller('BESTSELLER'),
  seasonal('SEASONAL'),
  eco('ECO');

  const ProductBadge(this.label);
  final String label;

  static ProductBadge? fromKey(String? key) {
    if (key == null) return null;
    return ProductBadge.values.firstWhere(
      (b) => b.label == key.toUpperCase(),
      orElse: () => ProductBadge.fresh,
    );
  }
}

class Product extends Equatable {
  const Product({
    required this.id,
    required this.name,
    required this.emoji,
    required this.price,
    required this.mrp,
    required this.category,
    required this.rating,
    required this.reviews,
    required this.detail,
    required this.tags,
    this.badge,
    this.latin,
    this.imageUrl,
  });

  final String id;
  final String name;
  final String emoji;
  final double price;
  final double mrp;
  final ProductCategory category;
  final ProductBadge? badge;
  final double rating;
  final int reviews;
  final String detail;
  final List<String> tags;
  final String? latin;
  final String? imageUrl;

  int get savingsPercent =>
      mrp <= 0 ? 0 : (((mrp - price) / mrp) * 100).round();

  @override
  List<Object?> get props => [id];
}

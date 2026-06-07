import 'package:equatable/equatable.dart';

import '../../shop/domain/product.dart';

class CartItem extends Equatable {
  const CartItem({required this.product, required this.quantity});

  final Product product;
  final int quantity;

  double get lineTotal => product.price * quantity;

  CartItem copyWith({Product? product, int? quantity}) =>
      CartItem(product: product ?? this.product, quantity: quantity ?? this.quantity);

  Map<String, dynamic> toJson() => {
        'id': product.id,
        'quantity': quantity,
      };

  @override
  List<Object?> get props => [product.id, quantity];
}

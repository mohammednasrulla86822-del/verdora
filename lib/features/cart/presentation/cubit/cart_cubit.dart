import 'package:equatable/equatable.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

import '../../../../core/data/mock_data.dart';
import '../../../shop/domain/product.dart';
import '../../domain/cart_item.dart';

final class CartState extends Equatable {
  const CartState({this.items = const []});
  final List<CartItem> items;

  double get subtotal => items.fold(0, (s, i) => s + i.lineTotal);
  int get count => items.fold(0, (s, i) => s + i.quantity);
  double get delivery => items.isEmpty || subtotal >= 299 ? 0 : 29;
  double get total => subtotal + delivery;

  CartState copyWith({List<CartItem>? items}) => CartState(items: items ?? this.items);

  @override
  List<Object?> get props => [items];
}

class CartCubit extends HydratedCubit<CartState> {
  CartCubit() : super(const CartState());

  void add(Product p) {
    final idx = state.items.indexWhere((i) => i.product.id == p.id);
    if (idx == -1) {
      emit(state.copyWith(items: [...state.items, CartItem(product: p, quantity: 1)]));
    } else {
      _updateAt(idx, state.items[idx].quantity + 1);
    }
  }

  void increment(String id) {
    final idx = state.items.indexWhere((i) => i.product.id == id);
    if (idx == -1) return;
    _updateAt(idx, state.items[idx].quantity + 1);
  }

  void decrement(String id) {
    final idx = state.items.indexWhere((i) => i.product.id == id);
    if (idx == -1) return;
    final next = state.items[idx].quantity - 1;
    if (next <= 0) {
      remove(id);
    } else {
      _updateAt(idx, next);
    }
  }

  void remove(String id) {
    emit(state.copyWith(items: state.items.where((i) => i.product.id != id).toList()));
  }

  void empty() => emit(const CartState());

  void _updateAt(int idx, int qty) {
    final updated = [...state.items];
    updated[idx] = updated[idx].copyWith(quantity: qty);
    emit(state.copyWith(items: updated));
  }

  bool contains(String id) => state.items.any((i) => i.product.id == id);

  @override
  CartState fromJson(Map<String, dynamic> json) {
    final raw = (json['items'] as List?) ?? const [];
    final restored = <CartItem>[];
    for (final entry in raw) {
      final map = entry as Map<String, dynamic>;
      final productId = map['id'] as String?;
      final qty = (map['quantity'] as num?)?.toInt() ?? 0;
      if (productId == null || qty <= 0) continue;
      final product = MockData.products.firstWhere(
        (p) => p.id == productId,
        orElse: () => MockData.products.first,
      );
      // Don't restore an item that no longer exists in catalog.
      if (product.id != productId) continue;
      restored.add(CartItem(product: product, quantity: qty));
    }
    return CartState(items: restored);
  }

  @override
  Map<String, dynamic> toJson(CartState state) => {
        'items': state.items.map((i) => i.toJson()).toList(),
      };
}

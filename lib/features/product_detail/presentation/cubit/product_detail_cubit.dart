import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

final class ProductDetailState extends Equatable {
  const ProductDetailState({this.quantity = 1, this.wishlisted = false});
  final int quantity;
  final bool wishlisted;

  ProductDetailState copyWith({int? quantity, bool? wishlisted}) =>
      ProductDetailState(
        quantity: quantity ?? this.quantity,
        wishlisted: wishlisted ?? this.wishlisted,
      );

  @override
  List<Object?> get props => [quantity, wishlisted];
}

class ProductDetailCubit extends Cubit<ProductDetailState> {
  ProductDetailCubit() : super(const ProductDetailState());

  void increment() => emit(state.copyWith(quantity: state.quantity + 1));
  void decrement() {
    if (state.quantity > 1) emit(state.copyWith(quantity: state.quantity - 1));
  }
  void toggleWishlist() => emit(state.copyWith(wishlisted: !state.wishlisted));
}

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/product_repository.dart';
import '../../domain/product.dart';

sealed class ProductEvent extends Equatable {
  const ProductEvent();
  @override
  List<Object?> get props => const [];
}

final class ProductsRequested extends ProductEvent {
  const ProductsRequested({this.category});
  final ProductCategory? category;
  @override
  List<Object?> get props => [category];
}

final class FilterChanged extends ProductEvent {
  const FilterChanged(this.filter);
  final ShopFilter filter;
  @override
  List<Object?> get props => [filter];
}

enum ShopFilter { all, fresh, organic, premium, sale }

sealed class ProductState extends Equatable {
  const ProductState();
  @override
  List<Object?> get props => const [];
}

final class ProductsLoading extends ProductState {
  const ProductsLoading();
}

final class ProductsLoaded extends ProductState {
  const ProductsLoaded({
    required this.all,
    required this.filtered,
    required this.filter,
    this.category,
  });
  final List<Product> all;
  final List<Product> filtered;
  final ShopFilter filter;
  final ProductCategory? category;

  ProductsLoaded copyWith({
    List<Product>? all,
    List<Product>? filtered,
    ShopFilter? filter,
    ProductCategory? category,
  }) =>
      ProductsLoaded(
        all: all ?? this.all,
        filtered: filtered ?? this.filtered,
        filter: filter ?? this.filter,
        category: category ?? this.category,
      );

  @override
  List<Object?> get props => [all, filtered, filter, category];
}

final class ProductsError extends ProductState {
  const ProductsError(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}

class ProductBloc extends Bloc<ProductEvent, ProductState> {
  ProductBloc(this._repo) : super(const ProductsLoading()) {
    on<ProductsRequested>(_onRequested, transformer: restartable());
    on<FilterChanged>(_onFilter);
  }

  final ProductRepository _repo;

  Future<void> _onRequested(ProductsRequested event, Emitter<ProductState> emit) async {
    emit(const ProductsLoading());
    try {
      final all = event.category == null
          ? await _repo.fetchAll()
          : await _repo.fetchByCategory(event.category!);
      emit(ProductsLoaded(
        all: all,
        filtered: all,
        filter: ShopFilter.all,
        category: event.category,
      ));
    } catch (e) {
      emit(ProductsError(e.toString()));
    }
  }

  void _onFilter(FilterChanged event, Emitter<ProductState> emit) {
    final s = state;
    if (s is! ProductsLoaded) return;
    final filtered = switch (event.filter) {
      ShopFilter.all => s.all,
      ShopFilter.fresh => s.all.where((p) => p.badge == ProductBadge.fresh).toList(),
      ShopFilter.organic => s.all
          .where((p) => p.tags.contains('Organic') || p.badge == ProductBadge.organic)
          .toList(),
      ShopFilter.premium => s.all
          .where((p) => p.tags.contains('Premium') || p.badge == ProductBadge.premium)
          .toList(),
      ShopFilter.sale => s.all.where((p) => p.mrp > p.price).toList(),
    };
    emit(s.copyWith(filter: event.filter, filtered: filtered));
  }
}

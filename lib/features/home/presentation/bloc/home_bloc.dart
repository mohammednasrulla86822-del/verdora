import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../shop/data/product_repository.dart';
import '../../../shop/domain/product.dart';

sealed class HomeEvent extends Equatable {
  const HomeEvent();
  @override
  List<Object?> get props => const [];
}

final class HomeRequested extends HomeEvent {
  const HomeRequested();
}

final class HomeRefreshed extends HomeEvent {
  const HomeRefreshed();
}

sealed class HomeState extends Equatable {
  const HomeState();
  @override
  List<Object?> get props => const [];
}

final class HomeLoading extends HomeState {
  const HomeLoading();
}

final class HomeLoaded extends HomeState {
  const HomeLoaded({required this.todaysPicks, required this.seasonalPicks});
  final List<Product> todaysPicks;
  final List<Product> seasonalPicks;

  @override
  List<Object?> get props => [todaysPicks, seasonalPicks];
}

final class HomeError extends HomeState {
  const HomeError(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  HomeBloc(this._repo) : super(const HomeLoading()) {
    on<HomeRequested>(_onLoad, transformer: restartable());
    on<HomeRefreshed>(_onLoad, transformer: restartable());
  }

  final ProductRepository _repo;

  Future<void> _onLoad(HomeEvent event, Emitter<HomeState> emit) async {
    emit(const HomeLoading());
    try {
      final all = await _repo.fetchAll();
      final todays = all.take(6).toList();
      final seasonal = all
          .where((p) =>
              p.badge == ProductBadge.seasonal ||
              p.category == ProductCategory.herbs)
          .toList();
      emit(HomeLoaded(todaysPicks: todays, seasonalPicks: seasonal));
    } catch (e) {
      emit(HomeError(e.toString()));
    }
  }
}

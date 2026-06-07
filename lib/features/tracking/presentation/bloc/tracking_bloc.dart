import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/order_status.dart';

sealed class TrackingEvent extends Equatable {
  const TrackingEvent();
  @override
  List<Object?> get props => const [];
}

final class TrackingStarted extends TrackingEvent {
  const TrackingStarted();
}

final class _Advanced extends TrackingEvent {
  const _Advanced();
}

class TrackingState extends Equatable {
  const TrackingState({required this.stage, required this.etaMinutes});
  final OrderStage stage;
  final int etaMinutes;

  TrackingState copyWith({OrderStage? stage, int? etaMinutes}) =>
      TrackingState(
        stage: stage ?? this.stage,
        etaMinutes: etaMinutes ?? this.etaMinutes,
      );

  @override
  List<Object?> get props => [stage, etaMinutes];
}

class TrackingBloc extends Bloc<TrackingEvent, TrackingState> {
  TrackingBloc()
      : super(const TrackingState(stage: OrderStage.placed, etaMinutes: 28)) {
    on<TrackingStarted>(_onStart);
    on<_Advanced>(_onAdvance);
  }

  Timer? _timer;

  Future<void> _onStart(TrackingStarted e, Emitter<TrackingState> emit) async {
    _timer?.cancel();
    emit(const TrackingState(stage: OrderStage.placed, etaMinutes: 28));
    _timer = Timer.periodic(const Duration(seconds: 4), (_) => add(const _Advanced()));
  }

  void _onAdvance(_Advanced e, Emitter<TrackingState> emit) {
    final next = switch (state.stage) {
      OrderStage.placed => OrderStage.packed,
      OrderStage.packed => OrderStage.outForDelivery,
      OrderStage.outForDelivery => OrderStage.delivered,
      OrderStage.delivered => OrderStage.delivered,
    };
    final eta = switch (next) {
      OrderStage.placed => 28,
      OrderStage.packed => 22,
      OrderStage.outForDelivery => 12,
      OrderStage.delivered => 0,
    };
    emit(state.copyWith(stage: next, etaMinutes: eta));
    if (next == OrderStage.delivered) _timer?.cancel();
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/plant_match_engine.dart';
import '../../domain/planner_inputs.dart';

enum PlannerStep { place, size, sunlight, goal, generating, result }

final class PlannerState extends Equatable {
  const PlannerState({
    this.step = PlannerStep.place,
    this.place,
    this.size,
    this.sunlight,
    this.goal,
    this.plan,
  });

  final PlannerStep step;
  final PlaceType? place;
  final SpaceSize? size;
  final SunlightLevel? sunlight;
  final GardenGoal? goal;
  final GardenPlan? plan;

  bool get canProceed => switch (step) {
        PlannerStep.place => place != null,
        PlannerStep.size => size != null,
        PlannerStep.sunlight => sunlight != null,
        PlannerStep.goal => goal != null,
        PlannerStep.generating => false,
        PlannerStep.result => false,
      };

  int get progressIndex => switch (step) {
        PlannerStep.place => 0,
        PlannerStep.size => 1,
        PlannerStep.sunlight => 2,
        PlannerStep.goal => 3,
        PlannerStep.generating => 4,
        PlannerStep.result => 4,
      };

  PlannerState copyWith({
    PlannerStep? step,
    PlaceType? place,
    SpaceSize? size,
    SunlightLevel? sunlight,
    GardenGoal? goal,
    GardenPlan? plan,
  }) =>
      PlannerState(
        step: step ?? this.step,
        place: place ?? this.place,
        size: size ?? this.size,
        sunlight: sunlight ?? this.sunlight,
        goal: goal ?? this.goal,
        plan: plan ?? this.plan,
      );

  @override
  List<Object?> get props => [step, place, size, sunlight, goal, plan];
}

class PlannerCubit extends Cubit<PlannerState> {
  PlannerCubit(this._engine) : super(const PlannerState());

  final PlantMatchEngine _engine;

  void selectPlace(PlaceType p) => emit(state.copyWith(place: p));
  void selectSize(SpaceSize s) => emit(state.copyWith(size: s));
  void selectSunlight(SunlightLevel s) => emit(state.copyWith(sunlight: s));
  void selectGoal(GardenGoal g) => emit(state.copyWith(goal: g));

  void next() {
    final next = switch (state.step) {
      PlannerStep.place => PlannerStep.size,
      PlannerStep.size => PlannerStep.sunlight,
      PlannerStep.sunlight => PlannerStep.goal,
      PlannerStep.goal => PlannerStep.generating,
      PlannerStep.generating => PlannerStep.result,
      PlannerStep.result => PlannerStep.result,
    };
    emit(state.copyWith(step: next));
    if (next == PlannerStep.generating) {
      _generate();
    }
  }

  void back() {
    final prev = switch (state.step) {
      PlannerStep.place => PlannerStep.place,
      PlannerStep.size => PlannerStep.place,
      PlannerStep.sunlight => PlannerStep.size,
      PlannerStep.goal => PlannerStep.sunlight,
      PlannerStep.generating => PlannerStep.goal,
      PlannerStep.result => PlannerStep.goal,
    };
    emit(state.copyWith(step: prev));
  }

  void reset() => emit(const PlannerState());

  Future<void> _generate() async {
    // Simulate AI think-time so the loading animation has weight.
    await Future<void>.delayed(const Duration(milliseconds: 1800));
    final plan = _engine.generate(
      place: state.place!,
      size: state.size!,
      sunlight: state.sunlight!,
      goal: state.goal!,
    );
    emit(state.copyWith(step: PlannerStep.result, plan: plan));
  }
}

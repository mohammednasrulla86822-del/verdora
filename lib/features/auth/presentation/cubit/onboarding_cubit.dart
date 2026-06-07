import 'package:hydrated_bloc/hydrated_bloc.dart';

/// Tracks whether the user has finished onboarding. Persisted so the
/// onboarding only appears on first launch.
class OnboardingCubit extends HydratedCubit<bool> {
  OnboardingCubit() : super(false);

  void markComplete() => emit(true);
  void reset() => emit(false);

  @override
  bool fromJson(Map<String, dynamic> json) => json['seen'] as bool? ?? false;

  @override
  Map<String, dynamic> toJson(bool state) => {'seen': state};
}

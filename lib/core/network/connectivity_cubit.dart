import 'package:flutter_bloc/flutter_bloc.dart';

/// Lightweight online/offline cubit. For the build we expose a manual
/// toggle path so the offline banner is demonstrable without a real probe.
class ConnectivityCubit extends Cubit<bool> {
  ConnectivityCubit() : super(true);

  void setOnline(bool value) => emit(value);
  void toggle() => emit(!state);
}

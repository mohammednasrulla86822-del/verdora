import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum DiagnosisSeverity { low, medium, high }

class Diagnosis extends Equatable {
  const Diagnosis({
    required this.disease,
    required this.severity,
    required this.treatment,
    required this.recommendedProductIds,
  });
  final String disease;
  final DiagnosisSeverity severity;
  final String treatment;
  final List<String> recommendedProductIds;

  @override
  List<Object?> get props => [disease, severity, treatment, recommendedProductIds];
}

sealed class ScanEvent extends Equatable {
  const ScanEvent();
  @override
  List<Object?> get props => const [];
}

final class ScanRequested extends ScanEvent {
  const ScanRequested();
}

final class ScanReset extends ScanEvent {
  const ScanReset();
}

sealed class ScanState extends Equatable {
  const ScanState();
  @override
  List<Object?> get props => const [];
}

final class ScanIdle extends ScanState {
  const ScanIdle();
}

final class ScanScanning extends ScanState {
  const ScanScanning();
}

final class ScanComplete extends ScanState {
  const ScanComplete(this.diagnosis);
  final Diagnosis diagnosis;
  @override
  List<Object?> get props => [diagnosis];
}

class ScanBloc extends Bloc<ScanEvent, ScanState> {
  ScanBloc() : super(const ScanIdle()) {
    on<ScanRequested>(_onScan, transformer: droppable());
    on<ScanReset>((_, emit) => emit(const ScanIdle()));
  }

  Future<void> _onScan(ScanRequested e, Emitter<ScanState> emit) async {
    emit(const ScanScanning());
    await Future<void>.delayed(const Duration(milliseconds: 2200));
    emit(const ScanComplete(Diagnosis(
      disease: 'Leaf rust (Pucciniales)',
      severity: DiagnosisSeverity.medium,
      treatment:
          'Remove affected leaves and isolate the plant. Apply neem-oil spray every 5 days for 2 weeks. Increase airflow and avoid wetting foliage when watering.',
      recommendedProductIds: ['8', '9', '6'],
    )));
  }
}

import 'package:flutter_bloc/flutter_bloc.dart';

enum SubFrequency { weekly, biweekly, monthly }

class FrequencyCubit extends Cubit<SubFrequency> {
  FrequencyCubit() : super(SubFrequency.weekly);
  void set(SubFrequency f) => emit(f);
}

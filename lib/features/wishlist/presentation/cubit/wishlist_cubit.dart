import 'package:hydrated_bloc/hydrated_bloc.dart';

/// Persists the set of product IDs the user has wishlisted.
class WishlistCubit extends HydratedCubit<Set<String>> {
  WishlistCubit() : super(const <String>{});

  bool contains(String id) => state.contains(id);

  void toggle(String id) {
    final next = {...state};
    if (next.contains(id)) {
      next.remove(id);
    } else {
      next.add(id);
    }
    emit(next);
  }

  void add(String id) => emit({...state, id});
  void remove(String id) => emit({...state}..remove(id));
  void clearAll() => emit(const <String>{});

  @override
  Set<String>? fromJson(Map<String, dynamic> json) {
    final list = (json['ids'] as List?)?.cast<String>() ?? const [];
    return list.toSet();
  }

  @override
  Map<String, dynamic>? toJson(Set<String> state) => {'ids': state.toList()};
}

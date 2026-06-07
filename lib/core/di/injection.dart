import 'package:get_it/get_it.dart';

import '../../features/auth/presentation/cubit/auth_cubit.dart';
import '../../features/auth/presentation/cubit/onboarding_cubit.dart';
import '../../features/cart/presentation/cubit/cart_cubit.dart';
import '../../features/shop/data/product_repository.dart';
import '../../features/wishlist/presentation/cubit/wishlist_cubit.dart';
import '../network/connectivity_cubit.dart';
import '../theme/theme_cubit.dart';

final GetIt sl = GetIt.instance;

void configureDependencies() {
  // Repositories (singletons).
  sl.registerLazySingleton<ProductRepository>(ProductRepository.new);

  // App-wide blocs (singletons; hydrated where applicable).
  sl.registerLazySingleton<CartCubit>(CartCubit.new);
  sl.registerLazySingleton<ThemeCubit>(ThemeCubit.new);
  sl.registerLazySingleton<ConnectivityCubit>(ConnectivityCubit.new);
  sl.registerLazySingleton<AuthCubit>(AuthCubit.new);
  sl.registerLazySingleton<OnboardingCubit>(OnboardingCubit.new);
  sl.registerLazySingleton<WishlistCubit>(WishlistCubit.new);
}

import 'package:get_it/get_it.dart';
import '../network/api_client.dart';
import '../../data/datasources/user_remote_datasource.dart';
import '../../data/repositories/user_repository_impl.dart';
import '../../domain/repositories/user_repository.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../presentation/bloc/user/user_bloc.dart';
import '../../presentation/bloc/navigation/navigation_bloc.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // Core
  sl.registerLazySingleton<ApiClient>(() => ApiClient());

  // Data sources
  sl.registerLazySingleton<UserRemoteDataSource>(
    () => UserRemoteDataSourceImpl(sl()),
  );

  // Repositories
  sl.registerLazySingleton<UserRepository>(
    () => UserRepositoryImpl(sl()),
  );

  // Use cases
  sl.registerLazySingleton(() => LoginUseCase(sl()));

  // Bloc
  sl.registerFactory(
    () => UserBloc(
      loginUseCase: sl(),
      userRepository: sl(),
    ),
  );
  sl.registerFactory(() => NavigationBloc());
}


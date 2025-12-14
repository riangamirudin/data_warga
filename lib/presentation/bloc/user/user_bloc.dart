import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/bloc/base_bloc.dart';
import '../../../core/errors/failures.dart';
import '../../../domain/usecases/login_usecase.dart';
import '../../../domain/repositories/user_repository.dart';
import 'user_event.dart';
import 'user_state.dart';

class UserBloc extends BaseBloc<UserEvent, UserState> {
  final LoginUseCase loginUseCase;
  final UserRepository userRepository;

  UserBloc({
    required this.loginUseCase,
    required this.userRepository,
  }) : super(const UserInitial()) {
    on<LoginEvent>(_onLogin);
    on<GetCurrentUserEvent>(_onGetCurrentUser);
    on<LogoutEvent>(_onLogout);
    on<UserLoggedInEvent>(_onUserLoggedIn);
  }

  Future<void> _onLogin(LoginEvent event, Emitter<UserState> emit) async {
    emit(const UserLoading());
    
    final result = await loginUseCase(event.email, event.password);
    
    result.fold(
      (failure) => emit(UserError(_mapFailureToMessage(failure))),
      (user) => emit(UserLoaded(user)),
    );
  }

  Future<void> _onGetCurrentUser(
    GetCurrentUserEvent event,
    Emitter<UserState> emit,
  ) async {
    emit(const UserLoading());
    
    final result = await userRepository.getCurrentUser();
    
    result.fold(
      (failure) => emit(UserError(_mapFailureToMessage(failure))),
      (user) => emit(UserLoaded(user)),
    );
  }

  Future<void> _onLogout(LogoutEvent event, Emitter<UserState> emit) async {
    emit(const UserLoading());
    
    final result = await userRepository.logout();
    
    result.fold(
      (failure) => emit(UserError(_mapFailureToMessage(failure))),
      (_) => emit(const UserLoggedOut()),
    );
  }

  void _onUserLoggedIn(UserLoggedInEvent event, Emitter<UserState> emit) {
    emit(UserLoaded(event.user));
  }

  String _mapFailureToMessage(Failure failure) {
    switch (failure.runtimeType) {
      case ServerFailure:
        return failure.message;
      case NetworkFailure:
        return failure.message;
      case UnauthorizedFailure:
        return failure.message;
      default:
        return 'Terjadi kesalahan. Silakan coba lagi.';
    }
  }
}


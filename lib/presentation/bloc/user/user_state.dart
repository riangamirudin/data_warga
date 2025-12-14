import '../../../core/bloc/base_bloc_state.dart';
import '../../../domain/entities/user_entity.dart';

abstract class UserState extends BaseBlocState {
  const UserState();
}

class UserInitial extends UserState {
  const UserInitial();
}

class UserLoading extends UserState {
  const UserLoading();
}

class UserLoaded extends UserState {
  final UserEntity user;

  const UserLoaded(this.user);

  @override
  List<Object> get props => [user];
}

class UserLoggedOut extends UserState {
  const UserLoggedOut();
}

class UserError extends UserState {
  final String message;

  const UserError(this.message);

  @override
  List<Object> get props => [message];
}


import '../../../core/bloc/base_bloc_event.dart';
import '../../../domain/entities/user_entity.dart';

abstract class UserEvent extends BaseBlocEvent {
  const UserEvent();
}

class LoginEvent extends UserEvent {
  final String email;
  final String password;

  const LoginEvent({
    required this.email,
    required this.password,
  });

  @override
  List<Object> get props => [email, password];
}

class GetCurrentUserEvent extends UserEvent {
  const GetCurrentUserEvent();
}

class LogoutEvent extends UserEvent {
  const LogoutEvent();
}

class UserLoggedInEvent extends UserEvent {
  final UserEntity user;

  const UserLoggedInEvent(this.user);

  @override
  List<Object> get props => [user];
}


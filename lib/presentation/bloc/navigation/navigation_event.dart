import '../../../core/bloc/base_bloc_event.dart';

abstract class NavigationEvent extends BaseBlocEvent {
  const NavigationEvent();
}

class NavigationChanged extends NavigationEvent {
  final int index;

  const NavigationChanged(this.index);

  @override
  List<Object> get props => [index];
}


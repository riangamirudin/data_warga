import '../../../core/bloc/base_bloc_state.dart';

abstract class NavigationState extends BaseBlocState {
  final int currentIndex;

  const NavigationState(this.currentIndex);

  @override
  List<Object> get props => [currentIndex];
}

class NavigationInitial extends NavigationState {
  const NavigationInitial() : super(0);
}

class NavigationChangedState extends NavigationState {
  const NavigationChangedState(super.currentIndex);
}


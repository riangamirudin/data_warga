import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/bloc/base_bloc.dart';
import 'navigation_event.dart';
import 'navigation_state.dart';

class NavigationBloc extends BaseBloc<NavigationEvent, NavigationState> {
  NavigationBloc() : super(const NavigationInitial()) {
    on<NavigationChanged>(_onNavigationChanged);
  }

  void _onNavigationChanged(
    NavigationChanged event,
    Emitter<NavigationState> emit,
  ) {
    emit(NavigationChangedState(event.index));
  }
}


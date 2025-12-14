import 'package:flutter_bloc/flutter_bloc.dart';
import 'base_bloc_event.dart';
import 'base_bloc_state.dart';

abstract class BaseBloc<Event extends BaseBlocEvent, State extends BaseBlocState>
    extends Bloc<Event, State> {
  BaseBloc(super.initialState);

  // Helper method untuk handle errors
  void handleError(Object error, [StackTrace? stackTrace]) {
    // Log error atau dispatch error state
    addError(error, stackTrace);
  }
}


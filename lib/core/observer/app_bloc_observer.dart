import 'dart:developer' as developer;

import 'package:bloc/bloc.dart';

/// A [BlocObserver] is a single, global "spy" that is notified about the
/// lifecycle of EVERY Bloc and Cubit in the application.
///
/// It is the best teaching tool in the whole library, because it lets you
/// literally watch the BLoC data-flow happen in your console:
///
///   onCreate     -> a Bloc/Cubit instance was created
///   onEvent      -> an Event was ADDED to a Bloc (Blocs only, not Cubits)
///   onChange     -> the state is about to change (old + new state)
///   onTransition -> like onChange but ALSO includes the Event that caused it
///                   (Blocs only — this is the heart of "event in, state out")
///   onError      -> an unhandled error was thrown inside a handler
///   onClose      -> a Bloc/Cubit was disposed
///
/// Wire it up once in main() via `Bloc.observer = AppBlocObserver();`.
class AppBlocObserver extends BlocObserver {
  const AppBlocObserver();

  void _log(String message) => developer.log(message, name: 'BLoC');

  @override
  void onCreate(BlocBase<dynamic> bloc) {
    super.onCreate(bloc);
    _log('CREATE  ${bloc.runtimeType}');
  }

  @override
  void onEvent(Bloc<dynamic, dynamic> bloc, Object? event) {
    super.onEvent(bloc, event);
    _log('EVENT   ${bloc.runtimeType} <- $event');
  }

  @override
  void onChange(BlocBase<dynamic> bloc, Change<dynamic> change) {
    super.onChange(bloc, change);
    _log('CHANGE  ${bloc.runtimeType} '
        '${change.currentState} -> ${change.nextState}');
  }

  @override
  void onTransition(
    Bloc<dynamic, dynamic> bloc,
    Transition<dynamic, dynamic> transition,
  ) {
    super.onTransition(bloc, transition);
    _log('TRANS   ${bloc.runtimeType} '
        '${transition.currentState} '
        '--(${transition.event})--> '
        '${transition.nextState}');
  }

  @override
  void onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) {
    _log('ERROR   ${bloc.runtimeType} $error');
    super.onError(bloc, error, stackTrace);
  }

  @override
  void onClose(BlocBase<dynamic> bloc) {
    super.onClose(bloc);
    _log('CLOSE   ${bloc.runtimeType}');
  }
}

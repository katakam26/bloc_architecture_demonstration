import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

// `part` files let us split one logical unit (the Bloc + its events + its
// states) across multiple files while still sharing a private scope. This is
// the conventional flutter_bloc file layout.
part 'counter_event.dart';
part 'counter_state.dart';

/// The BLoC — the "Business Logic Component".
///
/// A Bloc sits between the UI and the rest of the app. Its one job is:
///
///        EVENT  ───►  [ Bloc: business logic ]  ───►  STATE
///
/// The UI never mutates state directly. It `add`s an Event; the Bloc decides
/// what the new State should be and `emit`s it; the UI rebuilds from that
/// State. This one-way, predictable flow is the entire point of BLoC.
///
/// For each event type we register a handler with `on<EventType>`. Inside a
/// handler we read the current state (`state`) and push the next state
/// (`emit(...)`). We never reach out and touch the widgets.
class CounterBloc extends Bloc<CounterEvent, CounterState> {
  CounterBloc() : super(const CounterState()) {
    // Wire each incoming event to the logic that handles it.
    on<CounterIncrementPressed>(_onIncrement);
    on<CounterDecrementPressed>(_onDecrement);
    on<CounterReset>(_onReset);
  }

  void _onIncrement(CounterIncrementPressed event, Emitter<CounterState> emit) {
    emit(state.copyWith(value: state.value + 1));
  }

  void _onDecrement(CounterDecrementPressed event, Emitter<CounterState> emit) {
    emit(state.copyWith(value: state.value - 1));
  }

  void _onReset(CounterReset event, Emitter<CounterState> emit) {
    emit(state.copyWith(value: event.value));
  }
}

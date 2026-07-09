part of 'counter_bloc.dart';

/// STATES are the OUTPUT of a Bloc.
///
/// A state is an immutable snapshot of "what the UI should show right now".
/// The UI is a pure function of state: given this state, render this widget.
///
/// The counter is simple enough that its entire state is a single integer,
/// so we model it with ONE state class that holds that value. (Contrast this
/// with the Posts feature, which uses several distinct state classes for
/// loading / success / failure — see posts_state.dart.)
final class CounterState extends Equatable {
  const CounterState({this.value = 0});

  final int value;

  /// `copyWith` is the idiomatic way to produce the *next* immutable state
  /// from the current one, changing only the fields you care about.
  CounterState copyWith({int? value}) {
    return CounterState(value: value ?? this.value);
  }

  @override
  List<Object?> get props => [value];
}

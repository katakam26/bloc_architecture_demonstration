part of 'counter_bloc.dart';

/// EVENTS are the INPUT to a Bloc.
///
/// They describe "something happened" — usually a user interaction
/// (button pressed) or a system trigger. Events are plain, immutable data
/// objects. They contain NO logic; they just carry intent (and any payload)
/// into the Bloc.
///
/// We use a `sealed` class so the compiler can guarantee our Bloc handles
/// every possible event type (exhaustive switch), and we extend [Equatable]
/// so two events with the same data are treated as equal.
sealed class CounterEvent extends Equatable {
  const CounterEvent();

  @override
  List<Object?> get props => [];
}

/// Fired when the user taps the "+" button.
final class CounterIncrementPressed extends CounterEvent {
  const CounterIncrementPressed();
}

/// Fired when the user taps the "-" button.
final class CounterDecrementPressed extends CounterEvent {
  const CounterDecrementPressed();
}

/// Fired when the user taps "reset". Demonstrates an event that carries data:
/// you can reset to any value, not just zero.
final class CounterReset extends CounterEvent {
  const CounterReset({this.value = 0});

  final int value;

  @override
  List<Object?> get props => [value];
}

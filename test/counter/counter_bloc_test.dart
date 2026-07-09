import 'package:bloc_test/bloc_test.dart';
import 'package:bloc_architecture_demonstration/features/counter/bloc/counter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

/// Because a Bloc is just "events in, states out" with no UI dependency, we
/// can test all of its behaviour without ever rendering a widget.
///
/// `blocTest` from the bloc_test package expresses this beautifully:
///   build:  create the bloc
///   act:    add some events
///   expect: assert the exact ordered list of emitted states
void main() {
  group('CounterBloc', () {
    test('initial state value is 0', () {
      expect(CounterBloc().state, const CounterState(value: 0));
    });

    blocTest<CounterBloc, CounterState>(
      'emits [1] when CounterIncrementPressed is added',
      build: CounterBloc.new,
      act: (bloc) => bloc.add(const CounterIncrementPressed()),
      expect: () => const [CounterState(value: 1)],
    );

    blocTest<CounterBloc, CounterState>(
      'emits [-1] when CounterDecrementPressed is added',
      build: CounterBloc.new,
      act: (bloc) => bloc.add(const CounterDecrementPressed()),
      expect: () => const [CounterState(value: -1)],
    );

    blocTest<CounterBloc, CounterState>(
      'emits [1, 2, 3] for three increments in order',
      build: CounterBloc.new,
      act: (bloc) => bloc
        ..add(const CounterIncrementPressed())
        ..add(const CounterIncrementPressed())
        ..add(const CounterIncrementPressed()),
      expect: () => const [
        CounterState(value: 1),
        CounterState(value: 2),
        CounterState(value: 3),
      ],
    );

    blocTest<CounterBloc, CounterState>(
      'CounterReset(value: 10) emits [10]',
      build: CounterBloc.new,
      act: (bloc) => bloc.add(const CounterReset(value: 10)),
      expect: () => const [CounterState(value: 10)],
    );
  });
}

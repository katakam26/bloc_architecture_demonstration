import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/counter_bloc.dart';

/// A "Page" widget is responsible for CREATING and PROVIDING the Bloc, and a
/// "View" widget is responsible for CONSUMING it. Splitting them keeps the
/// creation concern separate from the rendering concern and makes the view
/// trivial to test with a mock Bloc.
class CounterPage extends StatelessWidget {
  const CounterPage({super.key});

  @override
  Widget build(BuildContext context) {
    // BlocProvider creates the CounterBloc and inserts it into the widget
    // tree so any descendant can reach it via `context.read<CounterBloc>()`.
    // It also disposes the Bloc automatically when this widget is removed.
    return BlocProvider(
      create: (_) => CounterBloc(),
      child: const _CounterView(),
    );
  }
}

class _CounterView extends StatelessWidget {
  const _CounterView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Counter (Bloc basics)')),
      body: Center(
        // BlocBuilder REBUILDS its child every time the state changes.
        // Because CounterState uses Equatable, the builder only runs when the
        // value actually differs — no wasted rebuilds.
        child: BlocBuilder<CounterBloc, CounterState>(
          builder: (context, state) {
            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'The current value is',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(
                  '${state.value}',
                  style: Theme.of(context).textTheme.displayLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  'Tap +/- to dispatch an Event.\n'
                  'The Bloc turns it into a new State.\n'
                  'This text rebuilds from that State.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            );
          },
        ),
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          FloatingActionButton(
            heroTag: 'increment',
            // `context.read<T>()` fetches the Bloc WITHOUT subscribing to it.
            // Use it inside callbacks. `.add(event)` is how the UI sends an
            // Event INTO the Bloc — the one and only input channel.
            onPressed: () =>
                context.read<CounterBloc>().add(const CounterIncrementPressed()),
            child: const Icon(Icons.add),
          ),
          const SizedBox(height: 12),
          FloatingActionButton(
            heroTag: 'decrement',
            onPressed: () =>
                context.read<CounterBloc>().add(const CounterDecrementPressed()),
            child: const Icon(Icons.remove),
          ),
          const SizedBox(height: 12),
          FloatingActionButton.extended(
            heroTag: 'reset',
            onPressed: () =>
                context.read<CounterBloc>().add(const CounterReset()),
            label: const Text('Reset'),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
    );
  }
}

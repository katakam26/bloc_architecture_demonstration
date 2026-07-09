import 'package:bloc/bloc.dart';
import 'package:flutter/widgets.dart';

import 'app.dart';
import 'core/observer/app_bloc_observer.dart';

/// Application entry point.
///
/// The ONLY things that happen here are process-wide concerns:
///   1. Install the global [AppBlocObserver] so we can trace every
///      event/state transition in the console.
///   2. Run the root widget ([BlocArchitectureApp]).
///
/// Notice there is no business logic and no Bloc creation in `main`.
/// Blocs are created closer to where they are used — see `app.dart`.
void main() {
  // Setting `Bloc.observer` must happen before any Bloc is created,
  // which is why it lives at the very top of main().
  Bloc.observer = const AppBlocObserver();

  runApp(const BlocArchitectureApp());
}

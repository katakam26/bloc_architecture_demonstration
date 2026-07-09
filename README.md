# BLoC Architecture Demonstration

A teaching-focused Flutter app that shows **how the BLoC (Business Logic
Component) architecture is designed**, layer by layer, so you can reuse the same
structure in your own projects.

It contains **two** deliberately-chosen examples:

| # | Feature | What it teaches |
|---|---------|-----------------|
| 1 | **Counter** | The minimal, synchronous `Event → Bloc → State` loop. The absolute fundamentals. |
| 2 | **Posts**   | The **full** architecture: `DataSource → Repository → Bloc → UI`, with **async** loading / success / failure states, dependency injection and tests. |

Every file is heavily commented to explain *why* it exists, not just *what* it
does. Read the code alongside this README.

---

## 1. The mental model (read this first)

BLoC enforces a strict, **one-directional** data flow. The UI never changes
data directly — it only *announces* that something happened (an **Event**), and
it only *renders* whatever the current **State** is.

```
        ┌──────────────────────────────────────────────────────────┐
        │                                                          │
        │   (1) user taps a button                                 │
        ▼                                                          │
 ┌─────────────┐   add(Event)   ┌───────────────┐   emit(State)   ┌───────────┐
 │             │ ─────────────► │               │ ──────────────► │           │
 │     UI      │                │     BLoC      │                 │   State   │
 │  (Widgets)  │                │ (business     │                 │ (snapshot │
 │             │ ◄───────────── │   logic)      │ ◄────────────── │  of data) │
 └─────────────┘   rebuilds     └───────────────┘                 └───────────┘
        ▲            from State          │
        │                                │ asks for data
        │                                ▼
        │                        ┌───────────────┐
        │                        │  Repository   │   (only in the Posts feature)
        │                        └───────────────┘
        │                                │
        │                                ▼
        │                        ┌───────────────┐
        └──────────────────────  │  Data Source  │  ── network / db / cache
                                 └───────────────┘
```

**The golden rule:** data flows in a circle and only in one direction.
`Event` goes *in*, `State` comes *out*, the UI is a pure function of `State`.

---

## 2. The building blocks

### Event — the input
> *"Something happened."* A plain, immutable object describing user intent or a
> system trigger. Contains **no logic**.

```dart
sealed class CounterEvent extends Equatable { ... }
final class CounterIncrementPressed extends CounterEvent {}
```
📄 `lib/features/counter/bloc/counter_event.dart`

### State — the output
> *"This is what the screen should look like right now."* An immutable snapshot.
> Complex features model each phase as its own state class
> (`Loading` / `Success` / `Failure`) so **impossible states can't happen**.

```dart
sealed class PostsState extends Equatable {}
final class PostsLoading extends PostsState {}
final class PostsSuccess extends PostsState { final List<Post> posts; ... }
final class PostsFailure extends PostsState { final String message; ... }
```
📄 `lib/features/posts/bloc/posts_state.dart`

### Bloc — the business logic
> The component in the middle. Registers a handler per event with `on<Event>`,
> reads the current `state`, and `emit`s the next one. Handlers can be `async`
> and emit **several** states over time (e.g. `Loading` → `Success`).

```dart
class PostsBloc extends Bloc<PostsEvent, PostsState> {
  PostsBloc({required PostRepository repository}) : ... {
    on<PostsRequested>(_onLoad);
  }
  Future<void> _onLoad(event, emit) async {
    emit(const PostsLoading());
    try   { emit(PostsSuccess(await _repository.getPosts())); }
    catch (e) { emit(PostsFailure(e.toString())); }
  }
}
```
📄 `lib/features/posts/bloc/posts_bloc.dart`

### Repository + Data Source — the data layer
> The Bloc asks a **Repository** for data; it never talks to HTTP itself. The
> repository delegates to one or more **Data Sources** (network, cache, db).
> This is the seam that makes the Bloc swappable and testable.

📄 `lib/features/posts/data/repositories/post_repository.dart`
📄 `lib/features/posts/data/datasources/post_remote_data_source.dart`

### The Flutter glue (`flutter_bloc` widgets)

| Widget / call | Role |
|---|---|
| `BlocProvider` | Creates a Bloc and puts it in the widget tree; disposes it automatically. |
| `RepositoryProvider` | Same, but for repositories/services (see `app.dart`). |
| `BlocBuilder` | **Rebuilds** UI when the state changes. |
| `BlocListener` | Runs **side-effects** (snackbars, navigation) on state changes — no rebuild. |
| `BlocConsumer` | Both of the above in one. |
| `context.read<T>()` | Get a Bloc without subscribing — use inside callbacks to `.add(event)`. |
| `context.watch<T>()` | Get a Bloc *and* subscribe — rebuilds on change. |

### BlocObserver — watch it all happen
`lib/core/observer/app_bloc_observer.dart` logs **every** create / event /
transition / error / close across the whole app. Run the app and watch your
console — you will literally see:

```
BLoC: CREATE  CounterBloc
BLoC: EVENT   CounterBloc <- CounterIncrementPressed
BLoC: TRANS   CounterBloc CounterState(0) --(CounterIncrementPressed)--> CounterState(1)
```

That single log line *is* the architecture: **event in → transition → state out.**

---

## 3. Project structure

The project is organised **by feature** (each feature owns its bloc + data +
view), which is how BLoC apps scale cleanly:

```
lib/
├── main.dart                       # entry point: installs BlocObserver
├── app.dart                        # root widget + RepositoryProvider (DI)
├── core/
│   └── observer/
│       └── app_bloc_observer.dart  # global tracing of all blocs
├── home/
│   └── home_page.dart              # landing screen linking the two demos
└── features/
    ├── counter/                    # ── Example 1: fundamentals ──
    │   ├── bloc/
    │   │   ├── counter_bloc.dart
    │   │   ├── counter_event.dart  # (part of counter_bloc.dart)
    │   │   └── counter_state.dart  # (part of counter_bloc.dart)
    │   └── view/
    │       └── counter_page.dart
    └── posts/                      # ── Example 2: full architecture ──
        ├── data/
        │   ├── models/post.dart
        │   ├── datasources/post_remote_data_source.dart
        │   └── repositories/post_repository.dart
        ├── bloc/
        │   ├── posts_bloc.dart
        │   ├── posts_event.dart
        │   └── posts_state.dart
        └── view/
            ├── posts_page.dart
            └── widgets/post_tile.dart

test/
├── counter/counter_bloc_test.dart  # events-in / states-out, no UI
└── posts/posts_bloc_test.dart      # async logic with a mocked repository
```

---

## 4. Two traces, end to end

**Counter (synchronous):**
```
tap "+"  →  context.read<CounterBloc>().add(CounterIncrementPressed())
         →  on<CounterIncrementPressed> handler runs
         →  emit(state.copyWith(value: state.value + 1))
         →  BlocBuilder rebuilds the Text with the new value
```

**Posts (asynchronous):**
```
open screen  →  BlocProvider creates PostsBloc ..add(PostsRequested())
             →  emit(PostsLoading())              → UI shows a spinner
             →  await repository.getPosts()       → repo → dataSource → HTTP
             →  emit(PostsSuccess(posts))         → UI shows the list
                 (or emit(PostsFailure(msg))      → UI shows an error + retry)
```

---

## 5. Why this design helps other projects

- **Separation of concerns** — UI, business logic and data are in different
  layers with clear boundaries. You can change one without breaking the others.
- **Testability** — because a Bloc is just `events in → states out`, its logic
  is unit-tested with **no widgets and no network** (see `test/`). The data
  layer is faked via constructor injection.
- **Predictability** — one-way flow and immutable state make bugs easy to trace;
  the `BlocObserver` gives you a full audit log for free.
- **Scalability** — the feature-first folder layout means a new screen is just a
  new folder with the same `bloc / data / view` shape. Copy the `posts` feature
  as a template.

---

## 6. Running the app

This repo intentionally **omits the generated platform folders** (`android/`,
`ios/`, `web/`, …) to keep the focus on architecture. Regenerate them locally:

```bash
# 1. Clone
git clone https://github.com/katakam26/bloc_architecture_demonstration.git
cd bloc_architecture_demonstration

# 2. Regenerate platform folders (keeps everything in lib/ and test/)
flutter create .

# 3. Get packages
flutter pub get

# 4. Run the app (watch the console for the BlocObserver logs!)
flutter run

# 5. Run the tests
flutter test
```

> Requires the Flutter SDK (>= 3.19). The Posts feature calls the free
> [jsonplaceholder](https://jsonplaceholder.typicode.com) API, so it needs
> network access the first time.

---

## 7. Dependencies

| Package | Why |
|---|---|
| [`flutter_bloc`](https://pub.dev/packages/flutter_bloc) | The Flutter widgets for BLoC (`BlocProvider`, `BlocBuilder`, …). |
| [`bloc`](https://pub.dev/packages/bloc) | The pure-Dart core (`Bloc`, `Cubit`, `BlocObserver`). |
| [`equatable`](https://pub.dev/packages/equatable) | Value-equality for events & states (correct, cheap rebuilds). |
| [`http`](https://pub.dev/packages/http) | Tiny HTTP client for the Posts data source. |
| [`bloc_test`](https://pub.dev/packages/bloc_test) | Ergonomic Bloc/Cubit unit testing. |
| [`mocktail`](https://pub.dev/packages/mocktail) | Mock the repository in tests, no code-gen. |

---

## 8. Where to go next

- **Cubit** — a simpler cousin of Bloc without events (you call methods that
  `emit` directly). Great when you don't need an event log.
- **`BlocListener` / `BlocConsumer`** — for side-effects like snackbars/navigation.
- **`hydrated_bloc`** — persist state across app restarts automatically.
- **Event transformers** (`debounce`, `throttle`) — for search-as-you-type, etc.

See [`docs/architecture.md`](docs/architecture.md) for a deeper written walkthrough.

---

*Built as a reference/template. Fork it, rename the `posts` feature, and you have
a production-shaped BLoC app.*

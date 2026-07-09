# Architecture deep-dive

This document expands on the README with the *reasoning* behind each layer, so
you can apply the same structure to your own projects.

## The layers, top to bottom

```
┌───────────────────────────────────────────────────────────┐
│ PRESENTATION LAYER  (lib/features/*/view, lib/home)       │
│   • Widgets only. Reads State via BlocBuilder.            │
│   • Sends Events via context.read<Bloc>().add(...).       │
│   • Contains NO business rules.                           │
├───────────────────────────────────────────────────────────┤
│ BUSINESS LOGIC LAYER  (lib/features/*/bloc)               │
│   • Bloc + Events + States.                               │
│   • Turns Events into States. Orchestrates use-cases.     │
│   • Depends on repositories via ABSTRACTIONS, injected.   │
├───────────────────────────────────────────────────────────┤
│ DATA LAYER  (lib/features/*/data)                         │
│   • Repository: the Bloc's single door to data.           │
│   • Data sources: talk to one external system each.       │
│   • Models: (de)serialize the wire format.                │
└───────────────────────────────────────────────────────────┘
```

Dependencies point **downward only**: presentation → logic → data. The data
layer never imports the bloc; the bloc never imports a widget. This is what
keeps each layer replaceable and testable in isolation.

## Why events *and* states (instead of just calling methods)?

You *could* expose methods like `bloc.increment()`. BLoC deliberately routes
everything through Events because:

1. **Traceability** — every input is a first-class object the `BlocObserver`
   can log. You get an audit trail of exactly what the user did.
2. **Serialisation / replay** — events are data, so they can be recorded,
   replayed, or driven from tests deterministically.
3. **Transformation** — you can `debounce`/`throttle`/`sequential` the event
   stream (e.g. search-as-you-type) in one place.

> If you don't need any of that, use a **Cubit** instead of a **Bloc** — it
> drops events and lets you `emit` from methods directly. Same states, same
> widgets, less ceremony.

## Why the Repository layer?

The Bloc depends on `PostRepository`, an abstraction that says *"I can give you
posts"*. It does **not** know whether those posts come from HTTP, a cache, or a
database. Benefits:

- **Swap implementations** without touching the Bloc (add offline caching later
  by changing only the repository).
- **Test the Bloc** by injecting a fake repository (see `posts_bloc_test.dart`)
  — no real network, fast and deterministic.
- **Single source of truth** for combining/merging data from multiple sources.

## Dependency injection

We never `new` a dependency deep inside a class. Instead:

- The **repository** is created once in `app.dart` and exposed with
  `RepositoryProvider` so the whole tree can reach it.
- Each **Bloc** receives the repository through its **constructor**
  (`PostsBloc(repository: context.read<PostRepository>())`).

This inversion is what makes the layers loosely coupled and unit-testable.

## Modelling async state well

A naïve approach uses flags: `isLoading`, `error`, `data`. That allows
nonsense combinations (`isLoading == true && error != null && data != null`).

Instead we use a **sealed** state hierarchy — `PostsInitial`, `PostsLoading`,
`PostsSuccess`, `PostsFailure` — so:

- Exactly one phase is representable at a time.
- The UI `switch`es over the sealed type and the compiler **forces** us to
  handle every case (see `posts_page.dart`).

## Rebuild efficiency

Events and States extend `Equatable`. `BlocBuilder` compares the previous and
next state with `==`; if they're equal it **skips the rebuild**. Correct
`props` lists are therefore not optional — they are what makes the UI both
correct and efficient.

## A checklist for adding a new feature

1. Create `features/<name>/` with `bloc/`, `data/`, `view/` subfolders.
2. Define the `Event`s (inputs) and `State`s (outputs) as `sealed` +
   `Equatable` classes.
3. Write the `Bloc`: register `on<Event>` handlers that `emit` states.
4. If it needs data, add a `Repository` + `DataSource` and inject the
   repository into the Bloc's constructor.
5. Build the `view`: `BlocProvider` to create, `BlocBuilder` to render,
   `context.read` + `.add` to dispatch.
6. Write a `bloc_test` with a mocked repository.

Copy the `posts` feature as your starting template.

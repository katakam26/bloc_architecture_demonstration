part of 'posts_bloc.dart';

/// The lifecycle of an async request has several distinct phases. Rather than
/// juggle booleans like `isLoading`, `hasError`, `data`, we model each phase
/// as its own STATE class. This is a very common and robust BLoC pattern:
/// the UI does a `switch` on the state type and there is exactly one way to
/// render each phase — impossible states become unrepresentable.
///
///   PostsInitial  -> nothing has happened yet
///   PostsLoading  -> a request is in flight (show a spinner)
///   PostsSuccess  -> data arrived (show the list)  [carries the posts]
///   PostsFailure  -> the request failed (show an error) [carries the message]
sealed class PostsState extends Equatable {
  const PostsState();

  @override
  List<Object?> get props => [];
}

final class PostsInitial extends PostsState {
  const PostsInitial();
}

final class PostsLoading extends PostsState {
  const PostsLoading();
}

final class PostsSuccess extends PostsState {
  const PostsSuccess(this.posts);

  final List<Post> posts;

  @override
  List<Object?> get props => [posts];
}

final class PostsFailure extends PostsState {
  const PostsFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

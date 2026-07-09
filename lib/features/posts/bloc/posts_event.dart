part of 'posts_bloc.dart';

/// Events for the Posts feature — the inputs that drive data loading.
sealed class PostsEvent extends Equatable {
  const PostsEvent();

  @override
  List<Object?> get props => [];
}

/// Fired when the posts screen first opens and we need to load data.
final class PostsRequested extends PostsEvent {
  const PostsRequested();
}

/// Fired on pull-to-refresh. Same handler, but modelled as a distinct event
/// so the Bloc (and the BlocObserver logs) can tell "initial load" apart from
/// "user refreshed".
final class PostsRefreshed extends PostsEvent {
  const PostsRefreshed();
}

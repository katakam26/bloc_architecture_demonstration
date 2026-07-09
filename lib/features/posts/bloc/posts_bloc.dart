import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../data/models/post.dart';
import '../data/repositories/post_repository.dart';

part 'posts_event.dart';
part 'posts_state.dart';

/// The Posts Bloc shows how BLoC handles ASYNCHRONOUS work.
///
/// The key ideas beyond the basic counter:
///   * The Bloc receives its [PostRepository] via CONSTRUCTOR INJECTION.
///     It never creates the repository itself — that keeps it decoupled and
///     testable.
///   * An event handler can be `async` and can `emit` MULTIPLE states over
///     time: first `PostsLoading`, then either `PostsSuccess` or
///     `PostsFailure`. The UI reacts to each emission in turn.
///
///        PostsRequested ─► emit(Loading) ─► await repo ─┬─► emit(Success)
///                                                        └─► emit(Failure)
class PostsBloc extends Bloc<PostsEvent, PostsState> {
  PostsBloc({required PostRepository repository})
      : _repository = repository,
        super(const PostsInitial()) {
    // Both "initial load" and "refresh" run the same loading logic.
    on<PostsRequested>(_onLoad);
    on<PostsRefreshed>(_onLoad);
  }

  final PostRepository _repository;

  Future<void> _onLoad(PostsEvent event, Emitter<PostsState> emit) async {
    // 1. Tell the UI we're busy so it can show a spinner.
    emit(const PostsLoading());
    try {
      // 2. Ask the repository for data (it hides all the network details).
      final posts = await _repository.getPosts();
      // 3a. Success: hand the data to the UI as a success state.
      emit(PostsSuccess(posts));
    } catch (error) {
      // 3b. Failure: turn the error into a state — never let it escape the
      //     Bloc as an uncaught exception.
      emit(PostsFailure(error.toString()));
    }
  }
}

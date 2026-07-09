import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/posts_bloc.dart';
import '../data/repositories/post_repository.dart';
import 'widgets/post_tile.dart';

/// Creates and provides the [PostsBloc].
///
/// Note how the Bloc is built: it pulls the [PostRepository] out of the widget
/// tree with `context.read<PostRepository>()` (the repository was provided way
/// up in `app.dart`). Then it immediately `add`s the first event to kick off
/// loading. This "create + dispatch initial event" is a very common pattern.
class PostsPage extends StatelessWidget {
  const PostsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => PostsBloc(
        repository: context.read<PostRepository>(),
      )..add(const PostsRequested()),
      child: const _PostsView(),
    );
  }
}

class _PostsView extends StatelessWidget {
  const _PostsView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Posts (async + repository)')),
      // BlocBuilder rebuilds the body for whichever state we're in. Because
      // PostsState is a `sealed` class, the switch is exhaustive — the
      // compiler guarantees we handled every phase.
      body: BlocBuilder<PostsBloc, PostsState>(
        builder: (context, state) {
          return switch (state) {
            PostsInitial() || PostsLoading() =>
              const Center(child: CircularProgressIndicator()),
            PostsFailure(:final message) => _ErrorView(message: message),
            PostsSuccess(:final posts) => RefreshIndicator(
                // Pull-to-refresh simply dispatches another event.
                onRefresh: () async =>
                    context.read<PostsBloc>().add(const PostsRefreshed()),
                child: ListView.builder(
                  itemCount: posts.length,
                  itemBuilder: (context, index) =>
                      PostTile(post: posts[index]),
                ),
              ),
          };
        },
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: 12),
            Text('Something went wrong', textAlign: TextAlign.center),
            const SizedBox(height: 4),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () =>
                  context.read<PostsBloc>().add(const PostsRequested()),
              icon: const Icon(Icons.refresh),
              label: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }
}

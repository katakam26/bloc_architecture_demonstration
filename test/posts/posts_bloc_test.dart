import 'package:bloc_test/bloc_test.dart';
import 'package:bloc_architecture_demonstration/features/posts/bloc/posts_bloc.dart';
import 'package:bloc_architecture_demonstration/features/posts/data/models/post.dart';
import 'package:bloc_architecture_demonstration/features/posts/data/repositories/post_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

/// A fake repository. Thanks to constructor injection, the Bloc can't tell it
/// apart from the real thing — so we test the Bloc's async logic (loading →
/// success/failure) with zero network access.
class MockPostRepository extends Mock implements PostRepository {}

void main() {
  group('PostsBloc', () {
    late PostRepository repository;

    const posts = [
      Post(id: 1, title: 'first', body: 'body one'),
      Post(id: 2, title: 'second', body: 'body two'),
    ];

    setUp(() {
      repository = MockPostRepository();
    });

    test('initial state is PostsInitial', () {
      expect(
        PostsBloc(repository: repository).state,
        const PostsInitial(),
      );
    });

    blocTest<PostsBloc, PostsState>(
      'emits [Loading, Success] when the repository returns posts',
      build: () {
        when(() => repository.getPosts()).thenAnswer((_) async => posts);
        return PostsBloc(repository: repository);
      },
      act: (bloc) => bloc.add(const PostsRequested()),
      expect: () => const [
        PostsLoading(),
        PostsSuccess(posts),
      ],
      verify: (_) => verify(() => repository.getPosts()).called(1),
    );

    blocTest<PostsBloc, PostsState>(
      'emits [Loading, Failure] when the repository throws',
      build: () {
        when(() => repository.getPosts()).thenThrow(Exception('boom'));
        return PostsBloc(repository: repository);
      },
      act: (bloc) => bloc.add(const PostsRequested()),
      expect: () => [
        const PostsLoading(),
        isA<PostsFailure>(),
      ],
    );

    blocTest<PostsBloc, PostsState>(
      'PostsRefreshed also reloads via the repository',
      build: () {
        when(() => repository.getPosts()).thenAnswer((_) async => posts);
        return PostsBloc(repository: repository);
      },
      act: (bloc) => bloc.add(const PostsRefreshed()),
      expect: () => const [
        PostsLoading(),
        PostsSuccess(posts),
      ],
    );
  });
}

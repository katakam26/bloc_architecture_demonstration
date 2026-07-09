import '../datasources/post_remote_data_source.dart';
import '../models/post.dart';

/// A REPOSITORY is the single entry point the business logic (the Bloc) uses
/// to get domain data. It sits between the Bloc and one-or-more data sources.
///
///     Bloc  ──►  Repository  ──►  RemoteDataSource (network)
///                            └─►  (could also add: LocalDataSource / cache)
///
/// Why bother with this extra layer?
///   * The Bloc depends on the repository's ABSTRACT capability
///     ("give me posts"), not on HTTP details. Swap the network for a local
///     cache tomorrow and the Bloc is unchanged.
///   * It's the natural seam for testing: in a Bloc test we hand the Bloc a
///     fake PostRepository and never touch the real network.
///   * It's where you'd combine/transform data from several sources.
class PostRepository {
  PostRepository({required PostRemoteDataSource remoteDataSource})
      : _remoteDataSource = remoteDataSource;

  final PostRemoteDataSource _remoteDataSource;

  /// Returns the posts to show. For this demo it simply delegates to the
  /// remote source, but this is exactly where caching, retries, mapping from
  /// data-models to domain-entities, etc. would live in a bigger app.
  Future<List<Post>> getPosts() => _remoteDataSource.fetchPosts();
}

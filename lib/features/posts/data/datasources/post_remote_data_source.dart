import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/post.dart';

/// Thrown when the remote API call fails. Giving failures a dedicated type
/// lets the repository/bloc react to them cleanly instead of catching raw
/// strings or generic exceptions.
class PostRemoteException implements Exception {
  const PostRemoteException(this.message);
  final String message;

  @override
  String toString() => 'PostRemoteException: $message';
}

/// A DATA SOURCE is the lowest layer. It talks to exactly ONE external system
/// — here, the network — and returns models. It knows about HTTP, URLs and
/// JSON. It knows nothing about Blocs or widgets.
///
/// We use https://jsonplaceholder.typicode.com, a free fake REST API, so the
/// demo works out of the box with no keys or backend.
class PostRemoteDataSource {
  PostRemoteDataSource({required http.Client client}) : _client = client;

  final http.Client _client;

  static final Uri _endpoint =
      Uri.parse('https://jsonplaceholder.typicode.com/posts');

  /// Fetches the list of posts. Throws [PostRemoteException] on any failure
  /// so the layer above can translate that into an error State.
  Future<List<Post>> fetchPosts() async {
    final http.Response response;
    try {
      response = await _client.get(_endpoint);
    } catch (error) {
      throw PostRemoteException('Network error: $error');
    }

    if (response.statusCode != 200) {
      throw PostRemoteException(
        'Unexpected status code: ${response.statusCode}',
      );
    }

    final decoded = jsonDecode(response.body) as List<dynamic>;
    return decoded
        .map((dynamic item) => Post.fromJson(item as Map<String, dynamic>))
        // Keep the demo list short and readable.
        .take(20)
        .toList();
  }
}

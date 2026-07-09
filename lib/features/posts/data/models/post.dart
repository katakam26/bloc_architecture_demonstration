import 'package:equatable/equatable.dart';

/// A MODEL is a plain, immutable representation of a piece of domain data.
///
/// It lives in the DATA LAYER and knows how to convert itself to/from the
/// wire format (JSON here). It deliberately contains no UI code and no
/// business rules — just data plus (de)serialization.
class Post extends Equatable {
  const Post({
    required this.id,
    required this.title,
    required this.body,
  });

  final int id;
  final String title;
  final String body;

  /// Factory that builds a [Post] from a decoded JSON map. Keeping parsing
  /// here means the rest of the app never touches raw maps.
  factory Post.fromJson(Map<String, dynamic> json) {
    return Post(
      id: json['id'] as int,
      title: json['title'] as String,
      body: json['body'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'body': body,
      };

  @override
  List<Object?> get props => [id, title, body];
}

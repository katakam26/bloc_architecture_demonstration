import 'package:flutter/material.dart';

import '../../data/models/post.dart';

/// A pure presentation widget: it receives a [Post] and draws it. It has no
/// knowledge of Blocs, events or states. Keeping "dumb" widgets dumb makes
/// them reusable and easy to preview/test in isolation.
class PostTile extends StatelessWidget {
  const PostTile({required this.post, super.key});

  final Post post;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ListTile(
        leading: CircleAvatar(child: Text('${post.id}')),
        title: Text(
          post.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          post.body,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../features/counter/view/counter_page.dart';
import '../features/posts/view/posts_page.dart';

/// A plain landing screen that links to the two demonstrations. It has no
/// Bloc of its own — it just navigates.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('BLoC Architecture Demo')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Two examples, from simplest to most complete.',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 16),
          _DemoCard(
            icon: Icons.exposure,
            title: '1 · Counter',
            subtitle: 'The minimal Event → Bloc → State loop. '
                'Start here to learn the fundamentals.',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const CounterPage()),
            ),
          ),
          _DemoCard(
            icon: Icons.cloud_download,
            title: '2 · Posts',
            subtitle: 'The full architecture: DataSource → Repository → '
                'Bloc → UI, with async loading / success / failure states.',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const PostsPage()),
            ),
          ),
        ],
      ),
    );
  }
}

class _DemoCard extends StatelessWidget {
  const _DemoCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Icon(icon, size: 32),
        title: Text(title, style: Theme.of(context).textTheme.titleLarge),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(subtitle),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}

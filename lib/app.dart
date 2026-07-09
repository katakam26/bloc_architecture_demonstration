import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;

import 'features/posts/data/datasources/post_remote_data_source.dart';
import 'features/posts/data/repositories/post_repository.dart';
import 'home/home_page.dart';

/// The root widget.
///
/// This is where we do DEPENDENCY INJECTION for things whose lifetime is the
/// whole app. We use [RepositoryProvider] to expose the [PostRepository] to
/// the entire widget tree.
///
/// Why inject the repository this high up (instead of `new`-ing it inside a
/// Bloc)?  Because the UI/Bloc should depend on the *abstraction*, not on how
/// the data is fetched. In a test we can provide a fake repository here; in
/// production we provide the real one. Neither the Bloc nor the widget changes.
class BlocArchitectureApp extends StatelessWidget {
  const BlocArchitectureApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Compose the dependency graph for the data layer:
    //   http.Client  ->  PostRemoteDataSource  ->  PostRepository
    final httpClient = http.Client();
    final remoteDataSource = PostRemoteDataSource(client: httpClient);

    return RepositoryProvider<PostRepository>(
      create: (_) => PostRepository(remoteDataSource: remoteDataSource),
      child: MaterialApp(
        title: 'BLoC Architecture Demonstration',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
          useMaterial3: true,
        ),
        home: const HomePage(),
      ),
    );
  }
}

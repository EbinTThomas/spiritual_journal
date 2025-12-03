import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../screens/main_navigation_screen.dart';
import '../screens/episode_detail_screen.dart';
import '../bloc/playback/playback_bloc.dart';
import '../services/podcast_service.dart';
import '../widgets/navigation_wrapper.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/home',
    routes: [
      GoRoute(
        path: '/home',
        name: 'home',
        builder: (context, state) => const MainNavigationScreen(),
      ),
      GoRoute(
        path: '/episode/:episodeId',
        name: 'episode',
        builder: (context, state) {
          final episodeId = state.pathParameters['episodeId']!;
          // Load podcast data to find the episode synchronously
          // In production, you'd want to handle this better
          return FutureBuilder(
            future: PodcastService.loadPodcastData(),
            builder: (context, snapshot) {
              if (snapshot.hasData) {
                final episode = snapshot.data!.episodes.firstWhere(
                  (e) => e.id == episodeId,
                  orElse: () => snapshot.data!.episodes.first,
                );
                return BlocProvider.value(
                  value: context.read<PlaybackBloc>(),
                  child: NavigationWrapper(
                    child: EpisodeDetailScreen(episode: episode),
                  ),
                );
              }
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            },
          );
        },
      ),
    ],
  );
}

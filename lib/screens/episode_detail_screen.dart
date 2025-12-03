import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../models/podcast_model.dart';
import '../services/podcast_service.dart';
import '../bloc/playback/playback_bloc.dart';
import '../bloc/playback/playback_event.dart';
import '../bloc/playback/playback_state.dart';

class EpisodeDetailScreen extends StatefulWidget {
  final Episode episode;

  const EpisodeDetailScreen({
    super.key,
    required this.episode,
  });

  @override
  State<EpisodeDetailScreen> createState() => _EpisodeDetailScreenState();
}

class _EpisodeDetailScreenState extends State<EpisodeDetailScreen> {
  PodcastData? _podcastData;

  @override
  void initState() {
    super.initState();
    _loadPodcastData();
  }

  Future<void> _loadPodcastData() async {
    try {
      final data = await PodcastService.loadPodcastData();
      setState(() {
        _podcastData = data;
      });
    } catch (e) {
      print('Error loading podcast data: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final podcast = _podcastData?.podcast;

    return Scaffold(
      backgroundColor: const Color(0xFF1A1A1A),
      body: Column(
        children: [
          Expanded(
            child: CustomScrollView(
              slivers: [
                // App Bar with gradient background
                SliverAppBar(
                  expandedHeight: 200,
                  pinned: true,
                  backgroundColor: const Color(0xFF8B0000),
                  leading: IconButton(
                    icon: const Icon(CupertinoIcons.back, color: Colors.white),
                    onPressed: () => context.pop(),
                  ),
                  flexibleSpace: FlexibleSpaceBar(
                    background: Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Color(0xFF8B0000),
                            Color(0xFF1A1A1A),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                // Episode Content
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 20),
                      // Episode Title
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          widget.episode.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Podcast Info with thumbnail
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          children: [
                            Container(
                              width: 50,
                              height: 50,
                              decoration: BoxDecoration(
                                color: const Color(0xFF8B4513),
                                borderRadius: BorderRadius.circular(25),
                                image: DecorationImage(
                                  image: NetworkImage(widget.episode.thumbnailUrl),
                                  fit: BoxFit.cover,
                                  onError: (_, __) {},
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    podcast?.title ?? 'The Bible in a Year - Malayalam',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${widget.episode.date} • ${widget.episode.duration.isNotEmpty ? widget.episode.duration : "Loading..."}',
                                    style: TextStyle(
                                      color: Colors.grey[400],
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Action Icons
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            IconButton(
                              icon: Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white, width: 1.5),
                                ),
                                child: const Icon(
                                  CupertinoIcons.add,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                              onPressed: () {},
                            ),
                            IconButton(
                              icon: Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white, width: 1.5),
                                ),
                                child: const Icon(
                                  CupertinoIcons.arrow_down_circle,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                              onPressed: () {},
                            ),
                            IconButton(
                              icon: Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white, width: 1.5),
                                ),
                                child: const Icon(
                                  CupertinoIcons.share,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                              onPressed: () {},
                            ),
                            IconButton(
                              icon: Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white, width: 1.5),
                                ),
                                child: const Icon(
                                  CupertinoIcons.ellipsis_vertical,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                              onPressed: () {},
                            ),
                            const SizedBox(width: 8),
                            BlocBuilder<PlaybackBloc, PlaybackState>(
                              builder: (context, state) {
                                final isCurrentEpisode = state.currentEpisode?.id == widget.episode.id;
                                final isPlaying = state.isPlaying && isCurrentEpisode;

                                return GestureDetector(
                                  onTap: () {
                                    if (isCurrentEpisode) {
                                      if (isPlaying) {
                                        // If this episode is playing, pause it
                                        context.read<PlaybackBloc>().add(const PlaybackPauseRequested());
                                      } else {
                                        // Episode is loaded but paused, resume it
                                        context.read<PlaybackBloc>().add(const PlaybackPlayRequested());
                                      }
                                    } else {
                                      // Load and play this episode
                                      context.read<PlaybackBloc>().add(PlaybackEpisodeRequested(widget.episode));
                                      Future.delayed(const Duration(milliseconds: 800), () {
                                        context.read<PlaybackBloc>().add(const PlaybackPlayRequested());
                                      });
                                    }
                                  },
                                  child: Container(
                                    width: 60,
                                    height: 60,
                                    decoration: BoxDecoration(
                                      color: Colors.green,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      isCurrentEpisode && isPlaying
                                          ? CupertinoIcons.pause_fill
                                          : CupertinoIcons.play_fill,
                                      color: Colors.white,
                                      size: 30,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Episode Description
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.episode.description,
                              style: TextStyle(
                                color: Colors.grey[300],
                                fontSize: 14,
                                height: 1.5,
                              ),
                            ),
                            const SizedBox(height: 16),
                            // See all episodes link
                            GestureDetector(
                              onTap: () {
                                context.pop();
                              },
                              child: Row(
                                children: [
                                  const Text(
                                    'See all episodes',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  const Icon(
                                    CupertinoIcons.chevron_right,
                                    color: Colors.white,
                                    size: 16,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      // Bottom spacing for nav bar and mini player
                      const SizedBox(height: 140),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}


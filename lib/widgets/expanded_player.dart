import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/podcast_model.dart';
import '../services/podcast_service.dart';
import '../bloc/playback/playback_bloc.dart';
import '../bloc/playback/playback_event.dart';
import '../bloc/playback/playback_state.dart';

class ExpandedPlayer extends StatefulWidget {
  final ScrollController? scrollController;

  const ExpandedPlayer({
    super.key,
    this.scrollController,
  });

  @override
  State<ExpandedPlayer> createState() => _ExpandedPlayerState();
}

class _ExpandedPlayerState extends State<ExpandedPlayer> {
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

  void _toggleSpeed(PlaybackState state) {
    double newSpeed;
    if (state.playbackSpeed == 1.0) {
      newSpeed = 1.5;
    } else if (state.playbackSpeed == 1.5) {
      newSpeed = 2.0;
    } else {
      newSpeed = 1.0;
    }
    print('Toggling speed from ${state.playbackSpeed}x to ${newSpeed}x');
    context.read<PlaybackBloc>().add(PlaybackSpeedChanged(newSpeed));
    
    // Verify after a delay
    Future.delayed(const Duration(milliseconds: 500), () {
      final currentState = context.read<PlaybackBloc>().state;
      print('Speed after toggle: ${currentState.playbackSpeed}x');
    });
  }

  String _formatDuration(Duration? duration) {
    if (duration == null) return '0:00';
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return '${minutes.toString()}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final podcast = _podcastData?.podcast;

    return BlocBuilder<PlaybackBloc, PlaybackState>(
      builder: (context, state) {
        final episode = state.currentEpisode;
        final progress = state.duration != null && state.duration!.inMilliseconds > 0
            ? state.position.inMilliseconds / state.duration!.inMilliseconds
            : 0.0;

        if (episode == null) {
          return Container(
            decoration: const BoxDecoration(
              color: Color(0xFF1A1A1A),
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: const Center(
              child: Padding(
                padding: EdgeInsets.all(32.0),
                child: Text(
                  'No episode selected',
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
            ),
          );
        }

        return Container(
          decoration: const BoxDecoration(
            color: Color(0xFF1A1A1A),
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              // Drag Handle
              Container(
                margin: const EdgeInsets.only(top: 8, bottom: 8),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[600],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              // Header Section
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: const BoxDecoration(
                  color: Color(0xFF8B0000),
                ),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(CupertinoIcons.chevron_down, color: Colors.white),
                      onPressed: () {
                        Navigator.pop(context);
                      },
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(CupertinoIcons.ellipsis_vertical, color: Colors.white),
                      onPressed: () {},
                    ),
                  ],
                ),
              ),
              // Scrollable Content
              Expanded(
                child: SingleChildScrollView(
                  controller: widget.scrollController,
                  child: Column(
                    children: [
                      const SizedBox(height: 8),
                      const Text(
                        'PLAYING FROM PODCAST',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        podcast?.title ?? 'The Bible in a Year - Malayalam',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 20),
                      // Podcast Cover Art
                      Container(
                        width: MediaQuery.of(context).size.width * 0.85,
                        height: MediaQuery.of(context).size.width * 0.85,
                        decoration: BoxDecoration(
                          color: const Color(0xFF8B4513),
                          borderRadius: BorderRadius.circular(12),
                          image: DecorationImage(
                            image: NetworkImage(
                              podcast?.coverArtUrl ?? 'https://via.placeholder.com/400x400/8B4513/FFFFFF?text=Bible+in+a+Year',
                            ),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),
                      // Episode Title Section
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        podcast?.publisher ?? 'Ascension',
                                        style: TextStyle(
                                          color: Colors.grey[400],
                                          fontSize: 12,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        episode.title,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    CupertinoIcons.add,
                                    color: Colors.black,
                                    size: 24,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 32),
                            // Progress Bar
                            Column(
                              children: [
                                SliderTheme(
                                  data: SliderTheme.of(context).copyWith(
                                    trackHeight: 2,
                                    thumbShape: const RoundSliderThumbShape(
                                      enabledThumbRadius: 6,
                                    ),
                                    overlayShape: const RoundSliderOverlayShape(
                                      overlayRadius: 12,
                                    ),
                                    activeTrackColor: Colors.white,
                                    inactiveTrackColor: Colors.grey[700],
                                    thumbColor: Colors.white,
                                  ),
                                  child: Slider(
                                    value: progress.clamp(0.0, 1.0),
                                    onChanged: state.isLoading
                                        ? null
                                        : (value) {
                                            if (state.duration != null) {
                                              final newPosition = Duration(
                                                milliseconds: (value * state.duration!.inMilliseconds).round(),
                                              );
                                              context.read<PlaybackBloc>().add(PlaybackSeekRequested(newPosition));
                                            }
                                          },
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 16),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        _formatDuration(state.position),
                                        style: TextStyle(
                                          color: Colors.grey[400],
                                          fontSize: 12,
                                        ),
                                      ),
                                      Text(
                                        _formatDuration(state.duration),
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
                            // Error message display
                            if (state.hasError)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 16, top: 16),
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.red[900],
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        CupertinoIcons.exclamationmark_triangle,
                                        color: Colors.white,
                                        size: 20,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          state.errorMessage ?? 'Error loading audio',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                      GestureDetector(
                                        onTap: () {
                                          if (episode.audioUrl.isNotEmpty) {
                                            context.read<PlaybackBloc>().add(PlaybackEpisodeRequested(episode));
                                          }
                                        },
                                        child: const Icon(
                                          CupertinoIcons.arrow_clockwise,
                                          color: Colors.white,
                                          size: 20,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            const SizedBox(height: 24),
                            // Playback Controls
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                GestureDetector(
                                  onTap: () => _toggleSpeed(state),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.green,
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: Text(
                                      '${state.playbackSpeed}x',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () {
                                    context.read<PlaybackBloc>().add(const PlaybackSkipBackwardRequested());
                                  },
                                  child: Container(
                                    width: 50,
                                    height: 50,
                                    decoration: BoxDecoration(
                                      color: Colors.grey[800],
                                      shape: BoxShape.circle,
                                    ),
                                    child: Stack(
                                      alignment: Alignment.center,
                                      children: [
                                        const Icon(
                                          CupertinoIcons.arrow_counterclockwise,
                                          color: Colors.white,
                                          size: 24,
                                        ),
                                        Positioned(
                                          bottom: 4,
                                          child: Text(
                                            '15',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                GestureDetector(
                                  onTap: state.hasError
                                      ? () {
                                          if (episode.audioUrl.isNotEmpty) {
                                            context.read<PlaybackBloc>().add(PlaybackEpisodeRequested(episode));
                                          }
                                        }
                                      : () {
                                          if (state.isPlaying) {
                                            context.read<PlaybackBloc>().add(const PlaybackPauseRequested());
                                          } else {
                                            context.read<PlaybackBloc>().add(const PlaybackPlayRequested());
                                          }
                                        },
                                  child: Container(
                                    width: 70,
                                    height: 70,
                                    decoration: const BoxDecoration(
                                      color: Colors.white,
                                      shape: BoxShape.circle,
                                    ),
                                    child: state.isLoading
                                        ? const SizedBox(
                                            width: 30,
                                            height: 30,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: Colors.black,
                                            ),
                                          )
                                        : Icon(
                                            state.isPlaying
                                                ? CupertinoIcons.pause_fill
                                                : CupertinoIcons.play_fill,
                                            color: Colors.black,
                                            size: 40,
                                          ),
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () {
                                    context.read<PlaybackBloc>().add(const PlaybackSkipForwardRequested());
                                  },
                                  child: Container(
                                    width: 50,
                                    height: 50,
                                    decoration: BoxDecoration(
                                      color: Colors.grey[800],
                                      shape: BoxShape.circle,
                                    ),
                                    child: Stack(
                                      alignment: Alignment.center,
                                      children: [
                                        const Icon(
                                          CupertinoIcons.forward_fill,
                                          color: Colors.white,
                                          size: 24,
                                        ),
                                        Positioned(
                                          bottom: 4,
                                          child: Text(
                                            '15',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                Container(
                                  width: 50,
                                  height: 50,
                                  decoration: BoxDecoration(
                                    color: Colors.grey[800],
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    CupertinoIcons.timer,
                                    color: Colors.white,
                                    size: 24,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 32),
                            // Bottom Action Icons
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                IconButton(
                                  icon: const Icon(
                                    CupertinoIcons.device_desktop,
                                    color: Colors.white,
                                    size: 28,
                                  ),
                                  onPressed: () {},
                                ),
                                const SizedBox(width: 32),
                                IconButton(
                                  icon: const Icon(
                                    CupertinoIcons.share,
                                    color: Colors.white,
                                    size: 28,
                                  ),
                                  onPressed: () {},
                                ),
                                const SizedBox(width: 32),
                                IconButton(
                                  icon: const Icon(
                                    CupertinoIcons.music_note_list,
                                    color: Colors.white,
                                    size: 28,
                                  ),
                                  onPressed: () {},
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 40),
                      // About the Episode Section
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 16),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.grey[900],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            const Text(
                              'About the episode',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              episode.date,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(
                              CupertinoIcons.chevron_right,
                              color: Colors.white70,
                              size: 20,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}


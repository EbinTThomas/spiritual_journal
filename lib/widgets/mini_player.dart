import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/playback/playback_bloc.dart';
import '../bloc/playback/playback_event.dart';
import '../bloc/playback/playback_state.dart';
import '../widgets/marquee_text.dart';

class MiniPlayer extends StatelessWidget {
  final String podcastTitle;
  final VoidCallback? onTap;

  const MiniPlayer({
    super.key,
    required this.podcastTitle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PlaybackBloc, PlaybackState>(
      builder: (context, playbackState) {
        final currentEpisode = playbackState.currentEpisode;
        final progress = playbackState.duration != null && 
                         playbackState.duration!.inMilliseconds > 0
            ? playbackState.position.inMilliseconds / playbackState.duration!.inMilliseconds
            : 0.0;

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Progress bar as border
            Container(
              height: 2,
              child: Stack(
                children: [
                  // Background
                  Container(
                    color: Colors.grey[800],
                  ),
                  // Progress
                  FractionallySizedBox(
                    widthFactor: progress.clamp(0.0, 1.0),
                    child: Container(
                      color: Colors.green,
                    ),
                  ),
                ],
              ),
            ),
            // Mini Player
            GestureDetector(
              onTap: currentEpisode != null ? onTap : null,
              child: Container(
                height: 70,
                decoration: BoxDecoration(
                  color: Colors.grey[900],
                ),
                child: ListTile(
                  title: MarqueeText(
                    text: currentEpisode?.title ?? 'No episode selected',
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                    maxLines: 1,
                  ),
                  subtitle: Row(
                    children: [
                      Text(
                        currentEpisode != null ? podcastTitle : 'Tap an episode to play',
                        style: const TextStyle(color: Colors.white70, fontSize: 12),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(width: 4),
                      if (playbackState.isPlaying)
                        Container(
                          width: 12,
                          height: 12,
                          decoration: const BoxDecoration(
                            color: Colors.green,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  leading: Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: const Color(0xFF8B4513),
                      borderRadius: BorderRadius.circular(4),
                      image: currentEpisode != null
                          ? DecorationImage(
                              image: NetworkImage(currentEpisode.thumbnailUrl),
                              fit: BoxFit.cover,
                              onError: (_, __) {},
                            )
                          : null,
                    ),
                  ),
                  trailing: currentEpisode != null
                      ? IconButton(
                          icon: Container(
                            width: 40,
                            height: 40,
                            decoration: const BoxDecoration(
                              color: Colors.black,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              playbackState.isPlaying
                                  ? CupertinoIcons.pause_fill
                                  : CupertinoIcons.play_fill,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                          onPressed: () {
                            if (playbackState.isPlaying) {
                              context.read<PlaybackBloc>().add(const PlaybackPauseRequested());
                            } else {
                              context.read<PlaybackBloc>().add(const PlaybackPlayRequested());
                            }
                          },
                        )
                      : const SizedBox(width: 40),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}


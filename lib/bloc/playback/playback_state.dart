import 'package:equatable/equatable.dart';
import '../../models/podcast_model.dart';

class PlaybackState extends Equatable {
  final Episode? currentEpisode;
  final bool isPlaying;
  final bool isLoading;
  final bool hasError;
  final String? errorMessage;
  final Duration position;
  final Duration? duration;
  final double playbackSpeed;

  const PlaybackState({
    this.currentEpisode,
    this.isPlaying = false,
    this.isLoading = false,
    this.hasError = false,
    this.errorMessage,
    this.position = Duration.zero,
    this.duration,
    this.playbackSpeed = 1.0,
  });

  PlaybackState copyWith({
    Episode? currentEpisode,
    bool? isPlaying,
    bool? isLoading,
    bool? hasError,
    String? errorMessage,
    Duration? position,
    Duration? duration,
    double? playbackSpeed,
  }) {
    return PlaybackState(
      currentEpisode: currentEpisode ?? this.currentEpisode,
      isPlaying: isPlaying ?? this.isPlaying,
      isLoading: isLoading ?? this.isLoading,
      hasError: hasError ?? this.hasError,
      errorMessage: errorMessage ?? this.errorMessage,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      playbackSpeed: playbackSpeed ?? this.playbackSpeed,
    );
  }

  @override
  List<Object?> get props => [
        currentEpisode,
        isPlaying,
        isLoading,
        hasError,
        errorMessage,
        position,
        duration,
        playbackSpeed,
      ];
}


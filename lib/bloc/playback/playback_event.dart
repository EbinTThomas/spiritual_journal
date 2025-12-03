import 'package:equatable/equatable.dart';
import '../../models/podcast_model.dart';

abstract class PlaybackEvent extends Equatable {
  const PlaybackEvent();

  @override
  List<Object?> get props => [];
}

class PlaybackEpisodeRequested extends PlaybackEvent {
  final Episode episode;

  const PlaybackEpisodeRequested(this.episode);

  @override
  List<Object?> get props => [episode];
}

class PlaybackPlayRequested extends PlaybackEvent {
  const PlaybackPlayRequested();
}

class PlaybackPauseRequested extends PlaybackEvent {
  const PlaybackPauseRequested();
}

class PlaybackStopRequested extends PlaybackEvent {
  const PlaybackStopRequested();
}

class PlaybackSeekRequested extends PlaybackEvent {
  final Duration position;

  const PlaybackSeekRequested(this.position);

  @override
  List<Object?> get props => [position];
}

class PlaybackSkipForwardRequested extends PlaybackEvent {
  const PlaybackSkipForwardRequested();
}

class PlaybackSkipBackwardRequested extends PlaybackEvent {
  const PlaybackSkipBackwardRequested();
}

class PlaybackSpeedChanged extends PlaybackEvent {
  final double speed;

  const PlaybackSpeedChanged(this.speed);

  @override
  List<Object?> get props => [speed];
}

class PlaybackPositionUpdated extends PlaybackEvent {
  final Duration position;

  const PlaybackPositionUpdated(this.position);

  @override
  List<Object?> get props => [position];
}

class PlaybackDurationUpdated extends PlaybackEvent {
  final Duration? duration;

  const PlaybackDurationUpdated(this.duration);

  @override
  List<Object?> get props => [duration];
}

class PlaybackPlayingStateChanged extends PlaybackEvent {
  final bool isPlaying;

  const PlaybackPlayingStateChanged(this.isPlaying);

  @override
  List<Object?> get props => [isPlaying];
}


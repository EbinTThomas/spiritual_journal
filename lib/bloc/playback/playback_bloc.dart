import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'playback_event.dart';
import 'playback_state.dart';
import '../../services/audio_player_service.dart';
import '../../services/preferences_service.dart';

class PlaybackBloc extends Bloc<PlaybackEvent, PlaybackState> {
  final AudioPlayerService _audioPlayer = AudioPlayerService();
  
  StreamSubscription<Duration>? _positionSubscription;
  StreamSubscription<Duration?>? _durationSubscription;
  StreamSubscription<bool>? _playingSubscription;

  PlaybackBloc() : super(const PlaybackState()) {
    on<PlaybackEpisodeRequested>(_onPlaybackEpisodeRequested);
    on<PlaybackPlayRequested>(_onPlaybackPlayRequested);
    on<PlaybackPauseRequested>(_onPlaybackPauseRequested);
    on<PlaybackStopRequested>(_onPlaybackStopRequested);
    on<PlaybackSeekRequested>(_onPlaybackSeekRequested);
    on<PlaybackSkipForwardRequested>(_onPlaybackSkipForward);
    on<PlaybackSkipBackwardRequested>(_onPlaybackSkipBackward);
    on<PlaybackSpeedChanged>(_onPlaybackSpeedChanged);
    on<PlaybackPositionUpdated>(_onPlaybackPositionUpdated);
    on<PlaybackDurationUpdated>(_onPlaybackDurationUpdated);
    on<PlaybackPlayingStateChanged>(_onPlaybackPlayingStateChanged);

    _setupListeners();
    _loadSavedPlaybackSpeed();
  }

  Future<void> _loadSavedPlaybackSpeed() async {
    final savedSpeed = await PreferencesService.getPlaybackSpeed();
    // Dispatch event to update state with saved speed
    add(PlaybackSpeedChanged(savedSpeed));
  }

  void _setupListeners() {
    _positionSubscription = _audioPlayer.positionStream.listen((position) {
      add(PlaybackPositionUpdated(position));
    });

    _durationSubscription = _audioPlayer.durationStream.listen((duration) {
      add(PlaybackDurationUpdated(duration));
    });

    _playingSubscription = _audioPlayer.playingStream.listen((playing) {
      add(PlaybackPlayingStateChanged(playing));
    });
  }

  Future<void> _onPlaybackEpisodeRequested(
    PlaybackEpisodeRequested event,
    Emitter<PlaybackState> emit,
  ) async {
    try {
      emit(state.copyWith(
        currentEpisode: event.episode,
        isLoading: true,
        hasError: false,
        errorMessage: null,
      ));

      if (event.episode.audioUrl.isEmpty) {
        emit(state.copyWith(
          isLoading: false,
          hasError: true,
          errorMessage: 'No audio URL available',
        ));
        return;
      }

      // Stop any currently playing audio
      if (_audioPlayer.playing) {
        await _audioPlayer.stop();
      }

      await _audioPlayer.setUrl(event.episode.audioUrl);
      
      // Wait for duration to ensure audio is loaded
      int attempts = 0;
      while (_audioPlayer.duration == null && attempts < 15) {
        await Future.delayed(const Duration(milliseconds: 300));
        attempts++;
      }
      
      // Apply saved playback speed after audio is loaded
      if (_audioPlayer.duration != null) {
        await _audioPlayer.setSpeed(state.playbackSpeed);
        print('Applied playback speed ${state.playbackSpeed}x after loading audio');
      }

      emit(state.copyWith(
        isLoading: false,
        duration: _audioPlayer.duration,
        position: _audioPlayer.position,
      ));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        hasError: true,
        errorMessage: 'Failed to load audio: $e',
      ));
    }
  }

  Future<void> _onPlaybackPlayRequested(
    PlaybackPlayRequested event,
    Emitter<PlaybackState> emit,
  ) async {
    try {
      // Ensure audio is loaded before playing
      if (_audioPlayer.duration != null) {
        // Set speed before playing
        await _audioPlayer.setSpeed(state.playbackSpeed);
      }
      
      await _audioPlayer.play();
      
      // Ensure speed is set after play starts
      if (_audioPlayer.duration != null) {
        await Future.delayed(const Duration(milliseconds: 150));
        await _audioPlayer.setSpeed(state.playbackSpeed);
      }
      
      emit(state.copyWith(isPlaying: true));
    } catch (e) {
      emit(state.copyWith(
        hasError: true,
        errorMessage: 'Failed to play: $e',
      ));
    }
  }

  Future<void> _onPlaybackPauseRequested(
    PlaybackPauseRequested event,
    Emitter<PlaybackState> emit,
  ) async {
    try {
      await _audioPlayer.pause();
      emit(state.copyWith(isPlaying: false));
    } catch (e) {
      // Handle error if needed
    }
  }

  Future<void> _onPlaybackStopRequested(
    PlaybackStopRequested event,
    Emitter<PlaybackState> emit,
  ) async {
    try {
      await _audioPlayer.stop();
      emit(state.copyWith(
        isPlaying: false,
        position: Duration.zero,
      ));
    } catch (e) {
      // Handle error if needed
    }
  }

  Future<void> _onPlaybackSeekRequested(
    PlaybackSeekRequested event,
    Emitter<PlaybackState> emit,
  ) async {
    try {
      await _audioPlayer.seek(event.position);
      emit(state.copyWith(position: event.position));
    } catch (e) {
      // Handle error if needed
    }
  }

  Future<void> _onPlaybackSkipForward(
    PlaybackSkipForwardRequested event,
    Emitter<PlaybackState> emit,
  ) async {
    try {
      await _audioPlayer.seekRelative(const Duration(seconds: 15));
    } catch (e) {
      // Handle error if needed
    }
  }

  Future<void> _onPlaybackSkipBackward(
    PlaybackSkipBackwardRequested event,
    Emitter<PlaybackState> emit,
  ) async {
    try {
      await _audioPlayer.seekRelative(const Duration(seconds: -15));
    } catch (e) {
      // Handle error if needed
    }
  }

  Future<void> _onPlaybackSpeedChanged(
    PlaybackSpeedChanged event,
    Emitter<PlaybackState> emit,
  ) async {
    try {
      // Always update state first so UI reflects the change immediately
      emit(state.copyWith(playbackSpeed: event.speed));
      
      // Save to preferences
      await PreferencesService.setPlaybackSpeed(event.speed);
      
      // Apply speed to audio player if audio is loaded
      // just_audio supports changing speed while playing, so we can do it directly
      if (_audioPlayer.duration != null) {
        try {
          await _audioPlayer.setSpeed(event.speed);
          print('Speed changed to ${event.speed}x (while ${_audioPlayer.playing ? "playing" : "paused"})');
        } catch (e) {
          print('Error setting speed on audio player: $e');
          // Don't fail the whole operation, state is already updated
        }
      } else {
        print('Audio not loaded yet, speed ${event.speed}x will be applied when audio loads');
      }
    } catch (e) {
      print('Error in speed change handler: $e');
      // State is already updated, so UI will show the change
    }
  }

  void _onPlaybackPositionUpdated(
    PlaybackPositionUpdated event,
    Emitter<PlaybackState> emit,
  ) {
    emit(state.copyWith(position: event.position));
  }

  void _onPlaybackDurationUpdated(
    PlaybackDurationUpdated event,
    Emitter<PlaybackState> emit,
  ) {
    emit(state.copyWith(duration: event.duration));
  }

  void _onPlaybackPlayingStateChanged(
    PlaybackPlayingStateChanged event,
    Emitter<PlaybackState> emit,
  ) {
    emit(state.copyWith(isPlaying: event.isPlaying));
  }

  @override
  Future<void> close() {
    _positionSubscription?.cancel();
    _durationSubscription?.cancel();
    _playingSubscription?.cancel();
    return super.close();
  }
}


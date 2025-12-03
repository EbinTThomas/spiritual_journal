import 'dart:async';
import '../models/podcast_model.dart';

class PlaybackStateService {
  static final PlaybackStateService _instance = PlaybackStateService._internal();
  factory PlaybackStateService() => _instance;
  PlaybackStateService._internal();

  Episode? _currentEpisode;
  bool _isPlaying = false;
  
  final _playbackStateController = StreamController<PlaybackState>.broadcast();
  
  Stream<PlaybackState> get playbackStateStream => _playbackStateController.stream;
  
  Episode? get currentEpisode => _currentEpisode;
  bool get isPlaying => _isPlaying;
  
  void setCurrentEpisode(Episode? episode) {
    _currentEpisode = episode;
    _notifyListeners();
  }
  
  void setPlaying(bool playing) {
    _isPlaying = playing;
    _notifyListeners();
  }
  
  void _notifyListeners() {
    _playbackStateController.add(PlaybackState(
      episode: _currentEpisode,
      isPlaying: _isPlaying,
    ));
  }
  
  void dispose() {
    _playbackStateController.close();
  }
}

class PlaybackState {
  final Episode? episode;
  final bool isPlaying;
  
  PlaybackState({
    required this.episode,
    required this.isPlaying,
  });
}


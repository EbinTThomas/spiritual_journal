import 'package:just_audio/just_audio.dart';
import 'package:audio_session/audio_session.dart';
import 'dart:async';
import 'playback_state_service.dart';

class AudioPlayerService {
  static final AudioPlayerService _instance = AudioPlayerService._internal();
  factory AudioPlayerService() => _instance;
  
  final AudioPlayer _audioPlayer = AudioPlayer();
  AudioSession? _audioSession;
  bool _isInitialized = false;
  StreamSubscription<bool>? _playingStreamSubscription;

  AudioPlayerService._internal() {
    // Listen to playing stream to keep playback state in sync
    _playingStreamSubscription = _audioPlayer.playingStream.listen((playing) {
      PlaybackStateService().setPlaying(playing);
    });
  }

  Future<void> _initializeAudioSession() async {
    if (_isInitialized) return;
    
    try {
      _audioSession = await AudioSession.instance;
      await _audioSession!.configure(const AudioSessionConfiguration(
        avAudioSessionCategory: AVAudioSessionCategory.playback,
        avAudioSessionCategoryOptions: AVAudioSessionCategoryOptions.none,
        avAudioSessionMode: AVAudioSessionMode.spokenAudio,
        avAudioSessionRouteSharingPolicy: AVAudioSessionRouteSharingPolicy.defaultPolicy,
        avAudioSessionSetActiveOptions: AVAudioSessionSetActiveOptions.none,
        androidAudioAttributes: AndroidAudioAttributes(
          contentType: AndroidAudioContentType.music,
          flags: AndroidAudioFlags.none,
          usage: AndroidAudioUsage.media,
        ),
        androidAudioFocusGainType: AndroidAudioFocusGainType.gain,
        androidWillPauseWhenDucked: false,
      ));
      
      // Activate the audio session to ensure proper routing
      await _audioSession!.setActive(true);
      
      _isInitialized = true;
      print('Audio session initialized successfully');
    } catch (e) {
      print('Error initializing audio session: $e');
    }
  }
  StreamSubscription<Duration>? _positionSubscription;
  StreamSubscription<Duration?>? _durationSubscription;
  StreamSubscription<PlayerState>? _playerStateSubscription;

  // Streams
  Stream<Duration> get positionStream => _audioPlayer.positionStream;
  Stream<Duration?> get durationStream => _audioPlayer.durationStream;
  Stream<PlayerState> get playerStateStream => _audioPlayer.playerStateStream;
  Stream<bool> get playingStream => _audioPlayer.playingStream;

  // Getters
  Duration get position => _audioPlayer.position;
  Duration? get duration => _audioPlayer.duration;
  bool get playing => _audioPlayer.playing;
  PlayerState get playerState => _audioPlayer.playerState;
  double get speed => _audioPlayer.speed;

  // Initialize audio
  Future<void> setUrl(String url) async {
    try {
      // Normalize URL - convert http to https for better compatibility
      String normalizedUrl = url.trim();
      if (normalizedUrl.startsWith('http://')) {
        normalizedUrl = normalizedUrl.replaceFirst('http://', 'https://');
        print('Converted HTTP to HTTPS: $normalizedUrl');
      }
      
      // Initialize audio session in background (non-blocking)
      _initializeAudioSession().catchError((e) {
        print('Audio session initialization error (non-critical): $e');
      });
      
      // Stop any currently playing audio first to ensure only one plays at a time
      if (_audioPlayer.playing) {
        await _audioPlayer.pause();
      }
      await _audioPlayer.stop();
      // Update playback state
      PlaybackStateService().setPlaying(false);
      
      // Set the new URL with timeout
      await _audioPlayer.setUrl(normalizedUrl).timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          throw TimeoutException('Connection timeout', const Duration(seconds: 30));
        },
      );
    } on TimeoutException {
      rethrow;
    } catch (e) {
      print('Error in setUrl: $e');
      if (e is TimeoutException) {
        throw Exception('Connection timeout. Please check your internet connection.');
      } else if (e.toString().contains('SocketException') || 
                 e.toString().contains('Failed host lookup') ||
                 e.toString().contains('Network is unreachable')) {
        throw Exception('Network error. Please check your internet connection.');
      } else {
        throw Exception('Error loading audio: ${e.toString()}');
      }
    }
  }

  // Playback controls
  Future<void> play() async {
    try {
      // Ensure audio session is initialized
      await _initializeAudioSession();
      // Activate audio session
      await _audioSession?.setActive(true);
      
      // Check if audio is already loaded and ready
      if (_audioPlayer.playerState.processingState == ProcessingState.idle) {
        // If idle, audio hasn't been loaded yet - can't play
        print('Audio not loaded yet, cannot play');
        return;
      }
      
      // Play the audio (only one can play at a time since we use a single AudioPlayer instance)
      await _audioPlayer.play();
      // Update playback state service
      PlaybackStateService().setPlaying(true);
    } catch (e) {
      print('Error playing audio: $e');
      PlaybackStateService().setPlaying(false);
      rethrow;
    }
  }

  Future<void> pause() async {
    await _audioPlayer.pause();
    // Update playback state service
    PlaybackStateService().setPlaying(false);
  }

  Future<void> stop() async {
    await _audioPlayer.stop();
    // Update playback state service
    PlaybackStateService().setPlaying(false);
  }

  Future<void> seek(Duration position) async {
    await _audioPlayer.seek(position);
  }

  Future<void> seekRelative(Duration offset) async {
    final newPosition = _audioPlayer.position + offset;
    final duration = _audioPlayer.duration;
    if (duration != null) {
      if (newPosition < Duration.zero) {
        await _audioPlayer.seek(Duration.zero);
      } else if (newPosition > duration) {
        await _audioPlayer.seek(duration);
      } else {
        await _audioPlayer.seek(newPosition);
      }
    }
  }

  Future<void> setSpeed(double speed) async {
    try {
      // Ensure speed is within valid range (0.25 to 4.0 for just_audio)
      final clampedSpeed = speed.clamp(0.25, 4.0);
      
      // Check player state
      final playerState = _audioPlayer.playerState;
      print('Setting speed to ${clampedSpeed}x - State: ${playerState.processingState}, Playing: ${_audioPlayer.playing}');
      
      // Wait if player is in loading/buffering state
      if (playerState.processingState == ProcessingState.loading || 
          playerState.processingState == ProcessingState.buffering) {
        print('Player is loading/buffering, waiting...');
        await Future.delayed(const Duration(milliseconds: 100));
      }
      
      // Set speed using setSpeed method
      await _audioPlayer.setSpeed(clampedSpeed);
      
      // Verify it was set
      await Future.delayed(const Duration(milliseconds: 100));
      final actualSpeed = _audioPlayer.speed;
      print('Speed set - Requested: ${clampedSpeed}x, Actual: ${actualSpeed}x');
      
      // If speed didn't match and audio is playing, try pausing and resuming
      if ((actualSpeed - clampedSpeed).abs() > 0.01 && _audioPlayer.playing) {
        print('⚠️ Speed mismatch while playing! Trying pause/resume approach...');
        final currentPosition = _audioPlayer.position;
        await _audioPlayer.pause();
        await Future.delayed(const Duration(milliseconds: 50));
        await _audioPlayer.setSpeed(clampedSpeed);
        await Future.delayed(const Duration(milliseconds: 50));
        await _audioPlayer.seek(currentPosition);
        await _audioPlayer.play();
        
        await Future.delayed(const Duration(milliseconds: 100));
        final retrySpeed = _audioPlayer.speed;
        print('After pause/resume - Actual: ${retrySpeed}x');
      }
    } catch (e, stackTrace) {
      print('Error setting audio player speed: $e');
      print('Stack: $stackTrace');
      rethrow;
    }
  }

  // Cleanup
  void dispose() {
    _positionSubscription?.cancel();
    _durationSubscription?.cancel();
    _playerStateSubscription?.cancel();
    _playingStreamSubscription?.cancel();
    _audioPlayer.dispose();
  }
}


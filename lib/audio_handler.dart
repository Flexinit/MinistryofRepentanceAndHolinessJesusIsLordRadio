import 'dart:async';
import 'package:audio_service/audio_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:repent_and_prepare/main.dart';
import 'services/firebase_service.dart';

Future<MyAudioHandler> initAudioService() async {
  return await AudioService.init(
    builder: () => MyAudioHandler(),
    config: const AudioServiceConfig(
      androidNotificationChannelId: 'com.jesusislordradio.org.channel.audio',
      androidNotificationChannelName: 'Jesus is Lord Radio',
      androidNotificationOngoing: false, 
      androidStopForegroundOnPause: false, 
      androidNotificationIcon: 'mipmap/ic_launcher',
    ),
  );
}

class MyAudioHandler extends BaseAudioHandler {
  final _player = AudioPlayer();
  Timer? _fadeTimer;
  final Connectivity _connectivity = Connectivity();
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
  bool _wasPlayingBeforeDisconnect = false;
  bool _isInitializing = false;
  DateTime? _lastSyncTime;

  // Stream for custom error events
  final _errorController = StreamController<String>.broadcast();
  Stream<String> get errorStream => _errorController.stream;

  MyAudioHandler() {
    // Broadcast state changes
    _player.playbackEventStream.map(_transformEvent).pipe(playbackState);
    
    // Listen for player errors and attempt recovery
    _player.playbackEventStream.listen((event) {
      if (event.processingState == ProcessingState.idle && _player.playing) {
        final now = DateTime.now();
        // Prevent rapid re-sync loops (at least 5 seconds between syncs)
        if (_lastSyncTime == null || now.difference(_lastSyncTime!) > const Duration(seconds: 5)) {
          _lastSyncTime = now;
          debugPrint("### Player became idle while playing. Attempting auto-recovery...");
          play();
        }
      }
    }, onError: (Object e, StackTrace st) {
      if (e is PlayerException) {
        _logError("####Player Error: ${e.message}");
        _handleRecovery();
      } else if (e is PlayerInterruptedException) {
        debugPrint("###Player interrupted: ${e.message}");
      } else if (e is PlatformException && (e.code == 'abort' || e.message?.contains('abort') == true)) {
        debugPrint("###Playback aborted.");
      } else {
        _handleRecovery();
      }
    });

    mediaItem.add(const MediaItem(
      id: 'radio_stream',
      album: "Ministry of Repentance and Holiness",
      title: "Jesus is Lord Radio",
      artUri: null,
    ));
    
    _initPlayer();
    _initConnectivity();
  }

  void _logError(String message) {
    debugPrint("###### [AUDIO_HANDLER_ERROR]: $message");
    _errorController.add(message);
  }

  void _handleRecovery() {
    if (!_isInitializing) {
      Future.delayed(const Duration(seconds: 5), () {
        play();
      });
    }
  }

  Future<void> _initPlayer() async {
    if (_isInitializing) return;
    _isInitializing = true;
    
    try {
      final url = FirebaseService().radioUrl;
      debugPrint("##### INITIALIZING RADIO URL: $url");
      
      // Fully stop and reset the player to clear all buffers and existing connections
      await _player.stop();
      
      await _player.setAudioSource(
        AudioSource.uri(Uri.parse(url)),
        preload: false,
      );
      
      debugPrint("##### Player source reset successfully.");
    } catch (e) {
      if (e is PlatformException && e.code == 'abort') {
         debugPrint("##### Initialization aborted.");
      } else {
         _logError("###Error initializing player URL: $e");
      }
    } finally {
      _isInitializing = false;
    }
  }

  void _initConnectivity() {
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen((results) {
      if (results.isEmpty) return;
      final result = results.first;
      if (result == ConnectivityResult.none) {
        if (_player.playing || 
            _player.processingState == ProcessingState.buffering || 
            _player.processingState == ProcessingState.loading) {
          _wasPlayingBeforeDisconnect = true;
          debugPrint("### Connectivity lost while active. Resume flag set.");
          _player.stop(); // Clear buffer immediately on network loss
        }
      } else {
        debugPrint("Network connection restored: $result");
        if (_wasPlayingBeforeDisconnect) {
          _wasPlayingBeforeDisconnect = false;
          
          if (scaffoldMessengerKey.currentState != null) {
            scaffoldMessengerKey.currentState!.showSnackBar(
              const SnackBar(
                content: Text("Network connection restored. Resuming..."),
                backgroundColor: Colors.green,
                duration: Duration(seconds: 3),
              ),
            );
          }

          // Delay slightly to let network interface stabilize
          Future.delayed(const Duration(seconds: 2), () async {
            await play(); // Refresh and play
          });
        }
      }
    });
  }

  @override
  Future<void> play() async {
    try {
      // Always refresh the live stream if we are not currently playing
      // This ensures we don't resume from an old buffer after focus loss or interruption
      if (!_player.playing) {
        await _initPlayer();
      }
      await _player.play();
    } catch (e) {
      if (e is PlatformException && e.code == 'abort') {
         debugPrint("##### Play call aborted.");
      } else {
         _logError("Failed to start playback: $e");
         _handleRecovery();
      }
    }
  }

  @override
  Future<void> pause() async {
    // For live radio, we stop the player instead of pausing to clear the buffer
    // This ensures that when the user (or system) hits Play again, it starts fresh
    await _player.stop();
  }

  @override
  Future<void> stop() async {
    _fadeTimer?.cancel();
    await _player.stop();
    await super.stop();
    // Exit the app completely when the stop button is pressed
    SystemNavigator.pop();
  }

  Future<void> setVolume(double volume) => _player.setVolume(volume);

  PlaybackState _transformEvent(PlaybackEvent event) {
    return PlaybackState(
      controls: [
        MediaControl.pause,
        MediaControl.play,
        MediaControl.stop,
      ],
      systemActions: const {
        MediaAction.seek,
        MediaAction.playPause,
      },
      androidCompactActionIndices: const [0, 1, 2],
      processingState: const {
        ProcessingState.idle: AudioProcessingState.idle,
        ProcessingState.loading: AudioProcessingState.loading,
        ProcessingState.buffering: AudioProcessingState.buffering,
        ProcessingState.ready: AudioProcessingState.ready,
        ProcessingState.completed: AudioProcessingState.completed,
      }[_player.processingState] ?? AudioProcessingState.idle,
      playing: _player.playing,
      updatePosition: _player.position,
      bufferedPosition: _player.bufferedPosition,
      speed: _player.speed,
      queueIndex: event.currentIndex,
    );
  }
}

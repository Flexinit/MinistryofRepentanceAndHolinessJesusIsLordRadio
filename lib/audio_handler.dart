import 'dart:async';
import 'package:audio_service/audio_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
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
      androidNotificationOngoing: true,
      androidStopForegroundOnPause: true,
    //  androidNotificationIcon: "repentance_and_holiness",
    ),
  );
}

class MyAudioHandler extends BaseAudioHandler {
  final _player = AudioPlayer();
  Timer? _fadeTimer;
  final Connectivity _connectivity = Connectivity();
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
  bool _wasPlayingBeforeDisconnect = false;

  // Stream for custom error events
  final _errorController = StreamController<String>.broadcast();
  Stream<String> get errorStream => _errorController.stream;

  MyAudioHandler() {
    // Broadcast state changes
    _player.playbackEventStream.map(_transformEvent).pipe(playbackState);
    
    // Listen for player errors
    _player.playbackEventStream.listen((event) {}, onError: (Object e, StackTrace st) {
      if (e is PlayerException) {
        _logError("####Player Error: ${e.message}");
      } else if (e is PlayerInterruptedException) {
        _logError("###Player interrupted: ${e.message}");
      } else {
        _logError("###An unexpected error occurred: $e");
      }
    });

    // Set initial media item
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

  Future<void> _initPlayer() async {
    try {
      final url = FirebaseService().radioUrl;
      _logError("#####FIREBASE RADIO URL:  $url");
      await _player.setUrl(
        url,
        headers: {
          'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)',
          'Accept': '*/*',
          'Connection': 'keep-alive',
        },
      );
    } catch (e) {
      _logError("###Error initializing player URL: $e");
    }
  }

  void _initConnectivity() {
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen((results) {
      if (results.isEmpty) return;
      final result = results.first;
      if (result == ConnectivityResult.none) {
        _logError("Network connection lost.");
        if (_player.playing) {
          _wasPlayingBeforeDisconnect = true;
          pause();
        }
      } else {
        debugPrint("Network connection restored: $result");
        if (_wasPlayingBeforeDisconnect) {
         scaffoldMessengerKey.currentState!.showSnackBar(
              SnackBar(
                content: Text("Network connection restored."),
                backgroundColor: Colors.green,
              ));
          _wasPlayingBeforeDisconnect = false;
          Future.delayed(const Duration(seconds: 2), () => play());
        }
      }
    });
  }

  @override
  Future<void> play() async {
    try {
      await _player.play();
    } catch (e) {
      _logError("Failed to start playback: $e");
    }
  }

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> stop() async {
    await _connectivitySubscription?.cancel();
    //await _player.stop();
     stopGracefully();
    return super.stop();
  }


  Future<void> stopGracefully({int duration = 2000}) async {
    _fadeTimer?.cancel();
    final initialVolume = _player.volume;
    int steps = 20;
    int stepDuration = (duration / steps).round();
    double volumeStep = initialVolume / steps;

    int currentStep = 0;
    _fadeTimer = Timer.periodic(Duration(milliseconds: stepDuration), (timer) {
      currentStep++;
      double newVolume = (initialVolume - volumeStep * currentStep).clamp(0.0, 1.0);
      _player.setVolume(newVolume);
      if (currentStep >= steps) {
        timer.cancel();
        _player.stop();
        _player.setVolume(initialVolume); // reset volume for next play
      }
    });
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
      }[_player.processingState]!,
      playing: _player.playing,
      updatePosition: _player.position,
      bufferedPosition: _player.bufferedPosition,
      speed: _player.speed,
      queueIndex: event.currentIndex,
    );
  }
}

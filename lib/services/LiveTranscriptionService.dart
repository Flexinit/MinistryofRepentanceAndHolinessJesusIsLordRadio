/*
import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:flutter/foundation.dart';
import 'package:vosk_flutter_2/vosk_flutter_2.dart';
import 'package:path_provider/path_provider.dart';
import 'package:http/http.dart' as http;

class LiveTranscriptionService {
  static final LiveTranscriptionService _instance =
  LiveTranscriptionService._internal();

  factory LiveTranscriptionService() => _instance;
  LiveTranscriptionService._internal();

  Model? _model;
  Recognizer? _recognizer;
  VoskFlutterPlugin? _vosk;

  bool _isInitialized = false;
  bool _isEnabled = false;

  File? _mp3File;
  File? _wavFile;
  IOSink? _sink;
  StreamSubscription? _subscription;

  final StreamController<String> _textController =
  StreamController.broadcast();

  Stream<String> get textStream => _textController.stream;

  final StringBuffer _fullTranscript = StringBuffer();

  /// INIT VOSK
  Future<void> init() async {
    if (_isInitialized) return;

    try {
      _vosk = VoskFlutterPlugin.instance();

      _model = await _vosk!.createModel(
        "assets/models/vosk-model-small-en-us-0.15",
      );

      _recognizer = await _vosk!.createRecognizer(
        model: _model!,
        sampleRate: 16000,
      );

      _isInitialized = true;
      debugPrint("✅ Vosk initialized");
    } catch (e) {
      debugPrint("❌ Vosk init error: $e");
    }
  }

  /// START TRANSCRIPTION
  Future<void> startTranscription(String radioUrl) async {
    if (!_isInitialized || _recognizer == null) {
      debugPrint("⚠️ Not initialized");
      return;
    }

    _isEnabled = true;

    final dir = await getTemporaryDirectory();

    _mp3File = File("${dir.path}/temp_stream.mp3");
    _wavFile = File("${dir.path}/temp_stream.wav");

    _sink = _mp3File!.openWrite();

    final request = http.Request("GET", Uri.parse(radioUrl));
    final response = await request.send();

    if (response.statusCode != 200) {
      throw Exception("Stream failed: ${response.statusCode}");
    }

    _subscription = response.stream.listen(
          (data) {
        if (!_isEnabled) return;

        _sink?.add(data); // Save MP3
      },
      onError: (e) {
        debugPrint("❌ Stream error: $e");
        stopTranscription();
      },
    );

    /// Process every few seconds
    Timer.periodic(const Duration(seconds: 6), (_) async {
      if (!_isEnabled) return;

      await _processAudio();
    });

    debugPrint("🎙️ Transcription started");
  }

  /// CONVERT + TRANSCRIBE
  Future<void> _processAudio() async {
    try {
      if (_mp3File == null || !_mp3File!.existsSync()) return;

      /// Convert MP3 → WAV
      await FFmpegKit.execute(
        "-y -i ${_mp3File!.path} -ar 16000 -ac 1 -f wav ${_wavFile!.path}",
      );

      if (!_wavFile!.existsSync()) return;

      final bytes = await _wavFile!.readAsBytes();

      int chunkSize = 4096;
      int pos = 0;

      while (pos + chunkSize < bytes.length) {
        final chunk = Uint8List.fromList(
          bytes.getRange(pos, pos + chunkSize).toList(),
        );

        final resultReady =
        await _recognizer!.acceptWaveformBytes(chunk);

        pos += chunkSize;

        if (resultReady) {
          final res = await _recognizer!.getResult();
          if (res.isNotEmpty) {
            _fullTranscript.write("$res ");
            _textController.add(res);
            debugPrint("📝 FINAL: $res");
          }
        } else {
          final partial = await _recognizer!.getPartialResult();
          if (partial.isNotEmpty) {
            _textController.add(partial);
          }
        }
      }
    } catch (e) {
      debugPrint("❌ Process error: $e");
    }
  }

  /// STOP
  Future<void> stopTranscription() async {
    _isEnabled = false;

    await _subscription?.cancel();
    await _sink?.flush();
    await _sink?.close();

    if (_recognizer != null) {
      final finalResult = await _recognizer!.getFinalResult();
      if (finalResult.isNotEmpty) {
        _fullTranscript.write(finalResult);
        _textController.add(finalResult);
      }
    }

    await _saveTranscript();
    await _cleanup();

    _fullTranscript.clear();

    debugPrint("🛑 Transcription stopped");
  }

  /// SAVE TEXT FILE
  Future<void> _saveTranscript() async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final file = File(
          "${dir.path}/transcript_${DateTime.now().millisecondsSinceEpoch}.txt");

      await file.writeAsString(_fullTranscript.toString());

      debugPrint("💾 Saved: ${file.path}");
    } catch (e) {
      debugPrint("❌ Save error: $e");
    }
  }

  /// CLEAN FILES
  Future<void> _cleanup() async {
    if (_mp3File != null && _mp3File!.existsSync()) {
      await _mp3File!.delete();
    }

    if (_wavFile != null && _wavFile!.existsSync()) {
      await _wavFile!.delete();
    }

    debugPrint("🗑️ Temp files deleted");
  }

  void dispose() {
    _textController.close();
  }
}*/

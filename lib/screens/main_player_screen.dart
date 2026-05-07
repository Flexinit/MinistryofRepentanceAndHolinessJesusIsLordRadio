import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
//import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:http/http.dart' as http;
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:audio_service/audio_service.dart';
import 'package:shimmer/shimmer.dart';
import '../l10n/app_localizations.dart';
import '../widgets/player_background.dart';
import '../widgets/custom_drawer.dart';
import '../widgets/player_controls.dart';
import '../constants/app_colors.dart';
import '../constants/app_strings.dart';
import '../main.dart';

class MainPlayerScreen extends StatefulWidget {
  const MainPlayerScreen({super.key});

  @override
  State<MainPlayerScreen> createState() => _MainPlayerScreenState();
}

class _MainPlayerScreenState extends State<MainPlayerScreen> {
  bool _isRecording = false;
  double _volume = 1.0;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  StreamSubscription? _recordingSubscription;
  StreamSubscription? _errorSubscription;
  IOSink? _recordSink;
  File? _recordedFile;
  http.Client? _recordClient;
  final TextEditingController _fileNameController = TextEditingController();

  DateTime? _lastPressedAt;

  @override
  void initState() {
    super.initState();
    // Listen for global audio errors
    _errorSubscription = audioHandler.errorStream.listen((errorMessage) {
      if (mounted) {
        final l10n = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: Colors.redAccent,
            duration: const Duration(seconds: 5),
            action: SnackBarAction(
              label: l10n.retry,
              textColor: Colors.white,
              onPressed: () => audioHandler.play(),
            ),
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _cleanupRecording();
    _fileNameController.dispose();
    _errorSubscription?.cancel();
    super.dispose();
  }

  Future<void> _cleanupRecording() async {
    await _recordingSubscription?.cancel();
    _recordClient?.close();
    try {
      await _recordSink?.close();
    } catch (e) {
      debugPrint("Error closing sink in dispose: $e");
    }
  }

  void _togglePlayback() {
    if (audioHandler.playbackState.value.playing) {
      audioHandler.stop();
    } else {
      audioHandler.play();
    }
  }

  void _handleShare() {
    Share.share(AppStrings.shareMessage);
  }

  void _onVolumeChanged(double value) {
    setState(() {
      _volume = value;
      audioHandler.setVolume(_volume);
    });
  }

  Future<void> _showFileNameDialog() async {
    final l10n = AppLocalizations.of(context)!;
    _fileNameController.text =
        "Recording_${DateTime.now().millisecondsSinceEpoch}";

    return showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.midnightBlue,
          title: Text(
            l10n.nameYourRecording,
            style: const TextStyle(
              color: AppColors.gold,
              fontFamily: 'Arial',
              fontWeight: FontWeight.bold,
            ),
          ),
          content: TextField(
            controller: _fileNameController,
            style: const TextStyle(
              color: Colors.white,
              fontFamily: 'Arial',
              fontWeight: FontWeight.bold,
            ),
            decoration: InputDecoration(
              hintText: l10n.enterFileName,
              hintStyle: TextStyle(
                  color: Colors.white.withOpacity(0.5),
                  fontFamily: 'Arial',
                  fontWeight: FontWeight.bold),
              enabledBorder: const UnderlineInputBorder(
                borderSide: BorderSide(color: AppColors.gold),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                l10n.cancel,
                style: const TextStyle(
                  color: Colors.white70,
                  fontFamily: 'Arial',
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.gold),
              onPressed: () {
                final name = _fileNameController.text.trim();
                if (name.isNotEmpty) {
                  Navigator.pop(context);
                  _startRecording(name);
                }
              },
              child: Text(
                l10n.start,
                style: const TextStyle(
                  color: AppColors.black,
                  fontFamily: 'Arial',
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _startRecording(String fileName) async {
    final l10n = AppLocalizations.of(context)!;
    try {
      Directory? directory;
      if (Platform.isAndroid) {
        directory = Directory('/storage/emulated/0/Download');
        if (!directory.existsSync()) {
          directory.createSync(recursive: true);
        }
      } else {
        directory = await getApplicationDocumentsDirectory();
      }

      final sanitizedName =
          fileName.endsWith(".mp3") ? fileName : "$fileName.mp3";
      final filePath = '${directory.path}/$sanitizedName';

      _recordedFile = File(filePath);
      _recordSink = _recordedFile!.openWrite();

      _recordClient = http.Client();
      final request = http.Request('GET', Uri.parse(AppStrings.radioUrl))
        ..headers.addAll({
          'User-Agent': 'Mozilla/5.0',
          'Accept': '*/*',
        });

      final response = await _recordClient!.send(request);

      if (response.statusCode != 200) {
        throw Exception("HTTP ${response.statusCode}");
      }

      _recordingSubscription = response.stream.listen(
        (data) => _recordSink?.add(data),
        onError: (e) {
          debugPrint("Recording stream error: $e");
          _stopRecording();
        },
        cancelOnError: true,
      );

      setState(() => _isRecording = true);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.recordingStarted(sanitizedName)),
            backgroundColor: AppColors.recordingRed,
          ),
        );
      }
    } catch (e) {
      debugPrint("Failed to start recording: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.somethingWentWrong(fileName))),
        );
      }
    }
  }

  Future<void> _stopRecording() async {
    final l10n = AppLocalizations.of(context)!;
    try {
      await _recordingSubscription?.cancel();
      _recordingSubscription = null;

      _recordClient?.close();
      _recordClient = null;

      if (_recordSink != null) {
        await _recordSink!.flush();
        await _recordSink!.close();
        _recordSink = null;
      }

      if (mounted) {
        setState(() => _isRecording = false);
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              l10n.recordingSaved(_recordedFile?.path.split('/').last ?? ""),
            ),
            backgroundColor: Colors.green,
            action: SnackBarAction(
              label: l10n.ok,
              textColor: AppColors.white,
              onPressed: () {},
            ),
          ),
        );
      }
    } catch (e) {
      debugPrint("Error stopping recording: $e");
      if (mounted) {
        setState(() => _isRecording = false);
      }
    }
  }

  void _toggleRecording() {
    if (_isRecording) {
      _stopRecording();
    } else {
      _showFileNameDialog();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, dynamic result) async {
        if (didPop) return;

        final now = DateTime.now();
        const doubleTapDuration = Duration(seconds: 2);

        if (_lastPressedAt == null ||
            now.difference(_lastPressedAt!) > doubleTapDuration) {
          _lastPressedAt = now;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(l10n.pressBackAgainToExit),
              duration: doubleTapDuration,
            ),
          );
        } else {
          // Double tap detected
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF0D0821),
        key: _scaffoldKey,
        drawer: const CustomDrawer(),
        body: Stack(
          children: [
            const PlayerBackground(),
            SafeArea(
              child: Column(
                children: [
                  _buildAppBar(l10n),
                  const Spacer(flex: 2),
                  Center(
                    child: Container(
                      width: 160,
                      height: 160,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: AppColors.recordingRed.withOpacity(0.5),
                            width: 3),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.6),
                            blurRadius: 30,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: const ClipOval(
                        child: Image(
                          image:
                              AssetImage('assets/images/microphone_on_air.png'),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),
                  StreamBuilder<PlaybackState>(
                    stream: audioHandler.playbackState,
                    builder: (context, snapshot) {
                      final playing = snapshot.data?.playing ?? false;
                      if (playing) {
                        return Center(
                          child: LoadingAnimationWidget.staggeredDotsWave(
                            color: AppColors.gold,
                            size: 60,
                          ),
                        );
                      }
                      return const SizedBox(height: 60);
                    },
                  ),
                  const Spacer(flex: 2),
                  _buildTrackInfo(l10n),
                  const Spacer(flex: 3),
                  StreamBuilder<PlaybackState>(
                    stream: audioHandler.playbackState,
                    builder: (context, snapshot) {
                      final playing = snapshot.data?.playing ?? false;
                      return PlayerControls(
                        isPlaying: playing,
                        isRecording: _isRecording,
                        volume: _volume,
                        onPlayPause: _togglePlayback,
                        onShare: _handleShare,
                        onVolumeChanged: _onVolumeChanged,
                        onRecordToggle: _toggleRecording,
                      );
                    },
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        children: [
          IconButton(
            icon:
                const Icon(Icons.menu_rounded, color: AppColors.white, size: 28),
            onPressed: () => _scaffoldKey.currentState?.openDrawer(),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              l10n.appName,
              style: const TextStyle(
                fontFamily: 'Arial',
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: AppColors.gold,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrackInfo(AppLocalizations l10n) {
    return Column(
      children: [
        Text(
          l10n.ministryName,
          style: const TextStyle(
            fontFamily: 'Arial',
            fontWeight: FontWeight.bold,
            color: AppColors.gold,
            fontSize: 12,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          l10n.radioStation,
          style: const TextStyle(
            fontFamily: 'Arial',
            fontWeight: FontWeight.bold,
            fontSize: 28,
            color: AppColors.white,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.whiteOpacity10,
            borderRadius: BorderRadius.circular(20),
          ),
          child: StreamBuilder<PlaybackState>(
            stream: audioHandler.playbackState,
            builder: (context, snapshot) {
              final processingState =
                  snapshot.data?.processingState ?? AudioProcessingState.idle;
              if (processingState == AudioProcessingState.loading ||
                  processingState == AudioProcessingState.buffering) {
                return Text(
                  l10n.buffering,
                  style: const TextStyle(
                    fontFamily: 'Arial',
                    fontWeight: FontWeight.bold,
                    color: AppColors.bufferingOrange,
                    fontSize: 10,
                  ),
                );
              }
              return Shimmer.fromColors(
                baseColor: AppColors.recordingRed,
                highlightColor: Colors.white,
                period: const Duration(seconds: 5),
                child: Text(
                  l10n.liveStream,
                  style: const TextStyle(
                    fontFamily: 'Arial',
                    fontWeight: FontWeight.bold,
                    fontSize: 10,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

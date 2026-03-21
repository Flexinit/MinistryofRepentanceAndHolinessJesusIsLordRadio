import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:http/http.dart' as http;
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:audio_service/audio_service.dart';
import 'package:shimmer/shimmer.dart';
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
  final TextEditingController _fileNameController = TextEditingController();


  @override
  void initState() {
    super.initState();
    // Listen for global audio errors to show them to the user
    _errorSubscription = audioHandler.errorStream.listen((errorMessage) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: Colors.redAccent,
            duration: const Duration(seconds: 5),
            action: SnackBarAction(
              label: "RETRY",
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
    _stopRecording();
    _fileNameController.dispose();
    _errorSubscription?.cancel();
    super.dispose();
  }

  void _togglePlayback() {
    if (audioHandler.playbackState.value.playing) {
      audioHandler.pause();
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
    _fileNameController.text = "Recording_${DateTime.now().millisecondsSinceEpoch}";

    return showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.midnightBlue,
          title: const Text(
            "Name your recording",
            style: TextStyle(color: AppColors.gold),
          ),
          content: TextField(
            controller: _fileNameController,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: "Enter filename",
              hintStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
              enabledBorder: const UnderlineInputBorder(
                borderSide: BorderSide(color: AppColors.gold),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel", style: TextStyle(color: Colors.white70)),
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
              child: const Text("Start", style: TextStyle(color: AppColors.black)),
            ),
          ],
        );
      },
    );
  }

  Future<void> _startRecording(String fileName ) async {
    try {
      // Get a directory that the user can access (Downloads on Android)
      Directory? directory;
      if (Platform.isAndroid) {
        directory = Directory('/storage/emulated/0/Download'); // User-visible Downloads folder
        if (!directory.existsSync()) {
          directory.createSync(recursive: true);
        }
      } else {
        directory = await getApplicationDocumentsDirectory();
      }

      final sanitizedName = fileName.endsWith(".mp3") ? fileName : "$fileName.mp3";
      final filePath = '${directory.path}/$sanitizedName';

      _recordedFile = File(filePath);
      _recordSink = _recordedFile!.openWrite();

      final client = http.Client();
      final request = http.Request('GET', Uri.parse(AppStrings.radioUrl))
        ..headers.addAll({
          'User-Agent': 'Mozilla/5.0',
          'Accept': '*/*',
        });

      final response = await client.send(request);

      if (response.statusCode != 200) {
        throw Exception("HTTP ${response.statusCode}");
      }

      _recordingSubscription = response.stream.listen(
            (data) => _recordSink?.add(data),
        onError: (e) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text("Something went wrong: $sanitizedName"),
                backgroundColor: AppColors.recordingRed,
              ),
            );
          }
          debugPrint("Recording error: $e");
          _stopRecording();
        },
        cancelOnError: true,
      );

      setState(() => _isRecording = true);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Recording started: $sanitizedName"),
            backgroundColor: AppColors.recordingRed,
          ),
        );
      }
    } catch (e) {
      debugPrint("Failed to start recording: $e");
    }
  }

  Future<void> _stopRecording() async {
    await _recordingSubscription?.cancel();
    await _recordSink?.flush();
    await _recordSink?.close();

    _recordingSubscription = null;
    _recordSink = null;

    setState(() => _isRecording = false);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "${AppStrings.recordingSaved}${_recordedFile?.path.split('/').last}",
          ),
          backgroundColor: Colors.green,
          action: SnackBarAction(
            label: "OK",
            textColor: AppColors.white,
            onPressed: () {},
          ),
        ),
      );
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
    return Scaffold(
      backgroundColor: const Color(0xFF0D0821),
      key: _scaffoldKey,
      drawer: const CustomDrawer(),
      body: Stack(
        children: [
          const PlayerBackground(),
          SafeArea(
            child: Column(
              children: [
                _buildAppBar(),
                const Spacer(flex: 2),

                // Microphone Image
                Center(
                  child: Container(
                    width: 160,
                    height: 160,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      //color: const Color(0xFF0D0821), // Replaced white with dark background
                      border: Border.all(color: AppColors.recordingRed.withOpacity(0.5), width: 3),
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
                        image: AssetImage('assets/images/microphone_on_air.png'),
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
                  }
                ),

                const Spacer(flex: 2),
                _buildTrackInfo(),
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
                  }
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.menu_open, color: AppColors.white, size: 28),
            onPressed: () => _scaffoldKey.currentState?.openDrawer(),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              AppStrings.appName,
              style: GoogleFonts.cinzel(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.gold,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrackInfo() {
    return Column(
      children: [
        const Text(
          AppStrings.ministryName,
          style: TextStyle(
            color: AppColors.gold,
            fontSize: 12,
            letterSpacing: 2,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          AppStrings.radioStation,
          style: GoogleFonts.poppins(
            fontSize: 28,
            fontWeight: FontWeight.w600,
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
              final processingState = snapshot.data?.processingState ?? AudioProcessingState.idle;
              if (processingState == AudioProcessingState.loading ||
                  processingState == AudioProcessingState.buffering) {
                return const Text(
                  AppStrings.buffering,
                  style: TextStyle(
                    color: AppColors.bufferingOrange,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                );
              }
              return Shimmer.fromColors(
                baseColor: AppColors.recordingRed,      // The normal color
                highlightColor: Colors.white,        // The shimmer color
                period: const Duration(seconds: 5),  // Duration for full shimmer cycle
                child: const Text(
                  AppStrings.liveStream,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    // color is ignored because shimmer overrides it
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

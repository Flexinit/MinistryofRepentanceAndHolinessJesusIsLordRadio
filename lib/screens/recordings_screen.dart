import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:just_audio/just_audio.dart';
import 'package:intl/intl.dart';
//import 'package:flutter_gen/gen_l10n/app_localizations.dart';

import '../l10n/app_localizations.dart';

class RecordingsScreen extends StatefulWidget {
  const RecordingsScreen({super.key});

  @override
  State<RecordingsScreen> createState() => _RecordingsScreenState();
}

class _RecordingsScreenState extends State<RecordingsScreen> {
  List<File> _recordings = [];
  final AudioPlayer _audioPlayer = AudioPlayer();
  String? _currentlyPlayingPath;

  @override
  void initState() {
    super.initState();
    _loadRecordings();
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _loadRecordings() async {
    Directory directory;
    if (Platform.isAndroid) {
      directory = Directory('/storage/emulated/0/Download');
    } else {
      directory = await getApplicationDocumentsDirectory();
    }

    if (!directory.existsSync()) {
      directory.createSync(recursive: true);
    }

    final files = directory.listSync().whereType<File>().where((file) {
      return file.path.endsWith('.mp3');
    }).toList();

    files.sort((a, b) => b.lastModifiedSync().compareTo(a.lastModifiedSync()));

    setState(() {
      _recordings = files;
    });
  }

  Future<void> _playRecording(String path) async {
    try {
      if (_currentlyPlayingPath == path && _audioPlayer.playing) {
        await _audioPlayer.pause();
        setState(() {
          _currentlyPlayingPath = null;
        });
      } else {
        await _audioPlayer.setFilePath(path);
        _audioPlayer.play();
        setState(() {
          _currentlyPlayingPath = path;
        });
      }
    } catch (e) {
      debugPrint("Error playing recording: $e");
    }
  }

  Future<void> _deleteRecording(File file, AppLocalizations l10n) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteRecording),
        content: Text(l10n.deleteConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.delete, style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      if (_currentlyPlayingPath == file.path) {
        await _audioPlayer.stop();
      }
      await file.delete();
      _loadRecordings();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.myRecordings),
        backgroundColor: const Color(0xFF0D0821),
        foregroundColor: const Color(0xFFFFD700),
      ),
      backgroundColor: const Color(0xFF0D0821),
      body: _recordings.isEmpty
          ? Center(
              child: Text(
                l10n.noRecordingsFound,
                style: const TextStyle(color: Colors.white70),
              ),
            )
          : ListView.builder(
              itemCount: _recordings.length,
              itemBuilder: (context, index) {
                final file = _recordings[index];
                final fileName = file.path.split('/').last;
                final date = file.lastModifiedSync();
                final formattedDate = DateFormat('MMM d, yyyy HH:mm').format(date);
                final isPlaying = _currentlyPlayingPath == file.path;

                return Card(
                  color: Colors.white.withOpacity(0.05),
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: isPlaying ? Colors.red : const Color(0xFFFFD700),
                      child: Icon(
                        isPlaying ? Icons.pause : Icons.play_arrow,
                        color: Colors.white,
                      ),
                    ),
                    title: Text(
                      fileName,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      formattedDate,
                      style: const TextStyle(color: Colors.white70),
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.redAccent),
                      onPressed: () => _deleteRecording(file, l10n),
                    ),
                    onTap: () => _playRecording(file.path),
                  ),
                );
              },
            ),
    );
  }
}

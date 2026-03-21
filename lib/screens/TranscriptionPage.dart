/*
import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_strings.dart';
import '../services/LiveTranscriptionService.dart';

class LiveTranscriptionPage extends StatefulWidget {
  const LiveTranscriptionPage({super.key});

  @override
  State<LiveTranscriptionPage> createState() =>
      _LiveTranscriptionPageState();
}

class _LiveTranscriptionPageState extends State<LiveTranscriptionPage> {
  final service = LiveTranscriptionService();

  bool isRunning = false;
  String transcript = "";

  @override
  void initState() {
    super.initState();

    service.init();

    service.textStream.listen((text) {
      setState(() {
        transcript = text;
      });
    });
  }

  void start() async {
    setState(() => isRunning = true);
    await service.startTranscription(AppStrings.radioUrl);
  }

  void stop() async {
    await service.stopTranscription();
    setState(() {
      isRunning = false;
      transcript = "";
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0821),
      appBar: AppBar(
        title: const Text("Live Transcription"),
        centerTitle: true,
        backgroundColor: AppColors.midnightBlue,
        foregroundColor: AppColors.gold,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              isRunning ? "🎙️ Transcribing..." : "Press Start",
              style: const TextStyle(
                color: AppColors.gold,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.whiteOpacity10,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: SingleChildScrollView(
                  child: Text(
                    transcript.isNotEmpty
                        ? transcript
                        : "Transcript will appear here...",
                    style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: isRunning ? null : start,
                  child: const Text("Start"),
                ),
                const SizedBox(width: 20),
                ElevatedButton(
                  onPressed: isRunning ? stop : null,
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red),
                  child: const Text("Stop"),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}*/

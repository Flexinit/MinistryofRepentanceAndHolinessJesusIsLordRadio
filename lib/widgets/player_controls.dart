import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../constants/app_colors.dart';

class PlayerControls extends StatefulWidget {
  final bool isPlaying;
  final bool isRecording;
  final double volume;
  final VoidCallback onPlayPause;
  final VoidCallback onShare;
  final ValueChanged<double> onVolumeChanged;
  final VoidCallback onRecordToggle;

  const PlayerControls({
    super.key,
    required this.isPlaying,
    required this.isRecording,
    required this.volume,
    required this.onPlayPause,
    required this.onShare,
    required this.onVolumeChanged,
    required this.onRecordToggle,
  });

  @override
  State<PlayerControls> createState() => _PlayerControlsState();
}

class _PlayerControlsState extends State<PlayerControls>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
      lowerBound: 0.95,
      upperBound: 1.1,
    );

    if (widget.isRecording) {
      _pulseController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant PlayerControls oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.isRecording) {
      _pulseController.repeat(reverse: true);
    } else {
      _pulseController.stop();
      _pulseController.value = 1.0;
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _showExitConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF0D0821),
        title: const Text(
          'Exit App',
          style: TextStyle(color: AppColors.gold, fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'Are you sure you want to exit the app?',
          style: TextStyle(color: Colors.white),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Colors.white70)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.recordingRed),
            onPressed: () {
              Navigator.pop(context);
              SystemNavigator.pop();
            },
            child: const Text('Exit', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.white.withOpacity(0.12),
                  Colors.white.withOpacity(0.05),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                  vertical: 20.0, horizontal: 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  /// 🔊 VOLUME
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        Icon(
                          widget.volume == 0
                              ? Icons.volume_off
                              : Icons.volume_down,
                          color: AppColors.gold.withOpacity(0.9),
                          size: 20,
                        ),
                        Expanded(
                          child: SliderTheme(
                            data: SliderTheme.of(context).copyWith(
                              trackHeight: 2,
                              activeTrackColor: AppColors.gold,
                              inactiveTrackColor:
                              Colors.white.withOpacity(0.2),
                              thumbColor: AppColors.white,
                              overlayColor:
                              AppColors.white.withOpacity(0.2),
                              thumbShape: const RoundSliderThumbShape(
                                  enabledThumbRadius: 6),
                            ),
                            child: Slider(
                              value: widget.volume,
                              onChanged: widget.onVolumeChanged,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.volume_up,
                          color: AppColors.gold.withOpacity(0.9),
                          size: 20,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  /// 🎮 CONTROLS
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildSmallButton(
                        Icons.share_outlined,
                        widget.onShare,
                      ),

                      _buildPlayButton(),

                      _buildRecordButton(),

                      _buildSmallButton(
                        Icons.power_settings_new_rounded,
                        () => _showExitConfirmation(context),
                        color: Colors.redAccent.withOpacity(0.8),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// 🔘 SMALL BUTTON
  Widget _buildSmallButton(IconData icon, VoidCallback onTap, {Color? color}) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(25),
        child: Ink(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [
                Colors.white.withOpacity(0.1),
                Colors.white.withOpacity(0.02),
              ],
            ),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          child: Icon(icon, color: color ?? Colors.white, size: 22),
        ),
      ),
    );
  }

  /// ▶️ PLAY BUTTON (Animated)
  Widget _buildPlayButton() {
    return GestureDetector(
      onTap: widget.onPlayPause,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 65,
        height: 65,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            colors: [Color(0xFFE53935), Color(0xFFB71C1C)],
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.red.withOpacity(0.5),
              blurRadius: 25,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Icon(
          widget.isPlaying
              ? Icons.pause_rounded
              : Icons.play_arrow_rounded,
          size: 48,
          color: Colors.white,
        ),
      ),
    );
  }

  /// 🔴 RECORD BUTTON (Pulsing)
  Widget _buildRecordButton() {
    return ScaleTransition(
      scale: _pulseController,
      child: _buildSmallButton(
        widget.isRecording
            ? Icons.stop_circle_rounded
            : Icons.fiber_manual_record_rounded,
        widget.onRecordToggle,
      ),
    );
  }
}

import 'dart:ui';
import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class PlayerControls extends StatelessWidget {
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
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(35),
        border: Border.all(color: Colors.white.withOpacity(0.15)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 25,
            offset: const Offset(0, 15),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(35),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20.0, horizontal: 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // 🔊 Volume
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Row(
                    children: [
                      Icon(
                        volume == 0 ? Icons.volume_off : Icons.volume_down,
                        color: AppColors.gold.withOpacity(0.8),
                        size: 20,
                      ),
                      Expanded(
                        child: SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            activeTrackColor: AppColors.white,
                            inactiveTrackColor: Colors.white.withOpacity(0.2),
                            thumbColor: AppColors.white.withOpacity(1),
                            overlayColor: AppColors.white.withOpacity(0.2),
                            trackHeight: 1,
                          ),
                          child: Slider(
                            value: volume,
                            divisions: 100,
                            onChanged: onVolumeChanged,
                          ),
                        ),
                      ),
                      Icon(
                        Icons.volume_up,
                        color: AppColors.gold.withOpacity(0.8),
                        size: 20,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 15),

                // 🎮 Controls
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildSmallButton(
                      Icons.share_outlined,
                      "Share",
                      onShare,
                    ),
                    _buildPlayButton(),
                    _buildSmallButton(
                      isRecording
                          ? Icons.stop_circle_rounded
                          : Icons.fiber_manual_record_rounded,
                      "Record",
                      onRecordToggle,
                      iconColor: isRecording ? AppColors.recordingRed : Colors.white,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSmallButton(
      IconData icon,
      String tooltip,
      VoidCallback onTap, {
        Color? iconColor,
      }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          child: Icon(icon, color: iconColor ?? Colors.white, size: 24),
        ),
      ),
    );
  }

  Widget _buildPlayButton() {
    return GestureDetector(
      onTap: onPlayPause,
      child: Container(
        width: 75,
        height: 75,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFE53935), Color(0xFFB71C1C)],
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFB71C1C).withOpacity(0.5),
              blurRadius: 20,
              spreadRadius: 2,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Icon(
          isPlaying
              ? Icons.pause_rounded
              : Icons.play_arrow_rounded,
          size: 45,
          color: Colors.white,
        ),
      ),
    );
  }
}

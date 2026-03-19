import 'package:flutter/material.dart';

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
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // 🔊 Volume
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30.0, vertical: 15.0),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(25),
              border: Border.all(color: Colors.white.withOpacity(0.1)),
            ),
            child: Row(
              children: [
                Icon(
                  volume == 0 ? Icons.volume_off : Icons.volume_down,
                  color: const Color(0xFFFFD700).withOpacity(0.7),
                  size: 20,
                ),
                Expanded(
                  child: Slider(
                    value: volume,
                    divisions: 100,
                    label: '${(volume * 100).toInt()}%',
                    onChanged: onVolumeChanged,
                  ),
                ),
                Icon(
                  Icons.volume_up,
                  color: const Color(0xFFFFD700).withOpacity(0.7),
                  size: 20,
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 10),

        // 🎮 Controls (PLAY IN CENTER)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // LEFT
              _buildSmallButton(
                Icons.share,
                "Share",
                onShare,
              ),

              // CENTER (PLAY)
              _buildPlayButton(),

              // RIGHT
              _buildSmallButton(
                isRecording
                    ? Icons.stop_circle
                    : Icons.fiber_manual_record,
                "Record",
                onRecordToggle,
                iconColor: isRecording ? Colors.red : Colors.white,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSmallButton(
      IconData icon,
      String tooltip,
      VoidCallback onTap, {
        Color? iconColor,
      }) {
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: IconButton(
        icon: Icon(icon, color: iconColor ?? Colors.white, size: 22),
        onPressed: onTap,
        tooltip: tooltip,
      ),
    );
  }

  Widget _buildPlayButton() {
    return GestureDetector(
      onTap: onPlayPause,
      child: Container(
        width: 65,
        height: 65,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            colors: [Color(0xFFD32F2F), Color(0xFFB71C1C)],
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFD32F2F).withOpacity(0.3),
              blurRadius: 20,
              spreadRadius: 4,
            ),
          ],
        ),
        child: Icon(
          isPlaying
              ? Icons.pause_rounded
              : Icons.play_arrow_rounded,
          size: 50,
          color: Colors.white,
        ),
      ),
    );
  }
}
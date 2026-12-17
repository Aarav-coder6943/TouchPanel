import 'package:flutter/material.dart';
import '../../app/theme.dart';
import '../../widgets/media_controls.dart';
import '../../widgets/volume_control.dart';
import '../../widgets/press_animation.dart';
import '../../services/media_service.dart';
import '../../services/volume_service.dart';

class MediaScreen extends StatefulWidget {
  const MediaScreen({super.key});

  @override
  State<MediaScreen> createState() => _MediaScreenState();
}

class _MediaScreenState extends State<MediaScreen> {
  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isLandscape = screenWidth > 500;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: isLandscape ? _buildLandscape() : _buildPortrait(),
      ),
    );
  }

  Widget _buildLandscape() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            children: [
              const MediaControls(),
              const SizedBox(height: 12),
              _buildQuickBar(),
            ],
          ),
        ),
        const SizedBox(width: 12),
        const VerticalVolumeBar(),
      ],
    );
  }

  Widget _buildPortrait() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            children: [
              const MediaControls(),
              const SizedBox(height: 12),
              _buildQuickBar(),
            ],
          ),
        ),
        const SizedBox(width: 12),
        const VerticalVolumeBar(),
      ],
    );
  }

  Widget _buildQuickBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: AppTheme.cardDecoration,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _QuickBtn(
            icon: Icons.volume_down,
            label: '-Vol',
            onTap: () => VolumeService.volumeDown(),
          ),
          _QuickBtn(
            icon: Icons.volume_up,
            label: '+Vol',
            onTap: () => VolumeService.volumeUp(),
          ),
          _QuickBtn(
            icon: Icons.volume_off,
            label: 'Mute',
            onTap: () => VolumeService.toggleMute(),
          ),
          _QuickBtn(
            icon: Icons.skip_previous,
            label: 'Prev',
            onTap: () => MediaService.sendMediaKey('previous'),
          ),
          _QuickBtn(
            icon: Icons.skip_next,
            label: 'Next',
            onTap: () => MediaService.sendMediaKey('next'),
          ),
        ],
      ),
    );
  }
}

class _QuickBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickBtn({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return PressAnimation(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppTheme.darkSurface,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 18, color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(color: AppTheme.textMuted, fontSize: 9),
          ),
        ],
      ),
    );
  }
}

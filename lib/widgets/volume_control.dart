import 'dart:async';
import 'package:flutter/material.dart';
import '../app/theme.dart';
import '../services/volume_service.dart';
import 'press_animation.dart';

class VolumeControl extends StatefulWidget {
  const VolumeControl({super.key});

  @override
  State<VolumeControl> createState() => _VolumeControlState();
}

class _VolumeControlState extends State<VolumeControl> {
  late StreamSubscription _volumeSub;
  int _volume = 50;
  bool _isMuted = false;

  @override
  void initState() {
    super.initState();
    _volume = VolumeService.currentVolume;
    _isMuted = VolumeService.isMuted;
    _volumeSub = VolumeService.volumeStream.listen((data) {
      if (mounted) {
        setState(() {
          _volume = data['volume'] ?? _volume;
          _isMuted = data['muted'] ?? _isMuted;
        });
      }
    });
  }

  @override
  void dispose() {
    _volumeSub.cancel();
    super.dispose();
  }

  IconData get _volumeIcon {
    if (_isMuted || _volume == 0) return Icons.volume_off;
    if (_volume < 30) return Icons.volume_down;
    return Icons.volume_up;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.darkCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.darkBorder, width: 1),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(_volumeIcon, color: AppTheme.accentColor, size: 20),
              const SizedBox(width: 10),
              Text(
                'VOLUME',
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.0,
                ),
              ),
              const Spacer(),
              PressAnimation(
                onTap: () => VolumeService.toggleMute(),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _isMuted
                        ? const Color(0xFFEF4444).withValues(alpha: 0.15)
                        : AppTheme.darkSurface,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    _isMuted ? 'MUTED' : '$_volume%',
                    style: TextStyle(
                      color: _isMuted
                          ? const Color(0xFFEF4444)
                          : AppTheme.accentColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: AppTheme.accentColor,
              inactiveTrackColor: AppTheme.darkBorder,
              thumbColor: AppTheme.accentColor,
              overlayColor: AppTheme.accentColor.withValues(alpha: 0.2),
              trackHeight: 4,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
            ),
            child: Slider(
              value: _isMuted ? 0 : _volume.toDouble(),
              onChanged: (value) {
                VolumeService.setVolume(value.round());
              },
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              PressAnimation(
                onTap: () => VolumeService.volumeDown(),
                child: _SmallButton(icon: Icons.remove, label: '-10'),
              ),
              PressAnimation(
                onTap: () => VolumeService.toggleMute(),
                child: _SmallButton(
                  icon: _isMuted ? Icons.volume_up : Icons.volume_off,
                  label: _isMuted ? 'UNMUTE' : 'MUTE',
                ),
              ),
              PressAnimation(
                onTap: () => VolumeService.volumeUp(),
                child: _SmallButton(icon: Icons.add, label: '+10'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SmallButton extends StatelessWidget {
  final IconData icon;
  final String label;

  const _SmallButton({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.darkSurface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.darkBorder, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppTheme.textSecondary),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: AppTheme.textMuted,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class VerticalVolumeBar extends StatefulWidget {
  const VerticalVolumeBar({super.key});

  @override
  State<VerticalVolumeBar> createState() => _VerticalVolumeBarState();
}

class _VerticalVolumeBarState extends State<VerticalVolumeBar> {
  late StreamSubscription _volumeSub;
  int _volume = 50;
  bool _isMuted = false;
  bool _isDragging = false;

  @override
  void initState() {
    super.initState();
    _volume = VolumeService.currentVolume;
    _isMuted = VolumeService.isMuted;
    _volumeSub = VolumeService.volumeStream.listen((data) {
      if (mounted && !_isDragging) {
        setState(() {
          _volume = data['volume'] ?? _volume;
          _isMuted = data['muted'] ?? _isMuted;
        });
      }
    });
  }

  @override
  void dispose() {
    _volumeSub.cancel();
    super.dispose();
  }

  void _handleDrag(DragUpdateDetails details, BoxConstraints constraints) {
    final dy = details.localPosition.dy;
    final height = constraints.maxHeight;
    final fraction = 1.0 - (dy / height).clamp(0.0, 1.0);
    final newVolume = (fraction * 100).round().clamp(0, 100);
    setState(() {
      _volume = newVolume;
      _isDragging = true;
    });
    VolumeService.setVolume(newVolume);
  }

  void _handleDragEnd(DragEndDetails details) {
    setState(() => _isDragging = false);
  }

  void _handleTap(TapDownDetails details, BoxConstraints constraints) {
    final dy = details.localPosition.dy;
    final height = constraints.maxHeight;
    final fraction = 1.0 - (dy / height).clamp(0.0, 1.0);
    final newVolume = (fraction * 100).round().clamp(0, 100);
    setState(() {
      _volume = newVolume;
      _isDragging = true;
    });
    VolumeService.setVolume(newVolume);
  }

  void _handleTapUp(TapUpDetails details) {
    setState(() => _isDragging = false);
  }

  IconData get _volumeIcon {
    if (_isMuted || _volume == 0) return Icons.volume_off;
    if (_volume < 30) return Icons.volume_down;
    return Icons.volume_up;
  }

  @override
  Widget build(BuildContext context) {
    final displayVolume = _isMuted ? 0 : _volume;

    return Container(
      width: 80,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.darkCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.darkBorder, width: 1),
      ),
      child: Column(
        children: [
          PressAnimation(
            onTap: () => VolumeService.toggleMute(),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: _isMuted
                    ? const Color(0xFFEF4444).withValues(alpha: 0.15)
                    : AppTheme.accentColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                _isMuted ? Icons.volume_off : _volumeIcon,
                color: _isMuted ? const Color(0xFFEF4444) : AppTheme.accentColor,
                size: 20,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '$_volume%',
            style: TextStyle(
              color: AppTheme.accentColor,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return GestureDetector(
                  onVerticalDragUpdate: (d) => _handleDrag(d, constraints),
                  onVerticalDragEnd: _handleDragEnd,
                  onTapDown: (d) => _handleTap(d, constraints),
                  onTapUp: _handleTapUp,
                  child: Container(
                    width: 36,
                    decoration: BoxDecoration(
                      color: AppTheme.darkSurface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppTheme.darkBorder, width: 1),
                    ),
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 100),
                        width: 36,
                        height: (displayVolume / 100) * constraints.maxHeight,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            colors: [
                              AppTheme.accentColor,
                              AppTheme.accentColor.withValues(alpha: 0.6),
                            ],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.accentColor.withValues(alpha: 0.3),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                        child: Center(
                          child: Container(
                            width: 20,
                            height: 4,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.6),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          PressAnimation(
            onTap: () => VolumeService.volumeDown(),
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AppTheme.darkSurface,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.remove, size: 16, color: AppTheme.textMuted),
            ),
          ),
          const SizedBox(height: 6),
          PressAnimation(
            onTap: () => VolumeService.volumeUp(),
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AppTheme.darkSurface,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.add, size: 16, color: AppTheme.textMuted),
            ),
          ),
        ],
      ),
    );
  }
}

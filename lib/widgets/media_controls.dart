import 'dart:async';
import 'package:flutter/material.dart';
import '../app/theme.dart';
import '../services/media_service.dart';
import 'press_animation.dart';

class MediaControls extends StatefulWidget {
  const MediaControls({super.key});

  @override
  State<MediaControls> createState() => _MediaControlsState();
}

class _MediaControlsState extends State<MediaControls>
    with SingleTickerProviderStateMixin {
  late StreamSubscription _mediaSub;
  Map<String, dynamic> _media = {
    'title': 'No media playing',
    'artist': '',
    'available': false,
  };

  bool _isPlaying = false;
  late AnimationController _playAnimController;
  late Animation<double> _playScale;

  @override
  void initState() {
    super.initState();
    _media = MediaService.currentMedia;
    _mediaSub = MediaService.mediaStream.listen((data) {
      if (mounted) setState(() => _media = data);
    });

    _playAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _playScale = Tween<double>(begin: 1.0, end: 0.85).animate(
      CurvedAnimation(parent: _playAnimController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _mediaSub.cancel();
    _playAnimController.dispose();
    super.dispose();
  }

  void _handlePlayPause() async {
    _playAnimController.forward().then((_) => _playAnimController.reverse());
    setState(() => _isPlaying = !_isPlaying);
    await MediaService.sendMediaKey('play_pause');
  }

  @override
  Widget build(BuildContext context) {
    final isAvailable = _media['available'] == true;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.darkCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isAvailable
              ? AppTheme.accentColor.withValues(alpha: 0.3)
              : AppTheme.darkBorder,
          width: 1,
        ),
        boxShadow: isAvailable
            ? [
                BoxShadow(
                  color: AppTheme.accentColor.withValues(alpha: 0.1),
                  blurRadius: 16,
                ),
              ]
            : null,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: isAvailable
                      ? AppTheme.accentColor.withValues(alpha: 0.15)
                      : AppTheme.darkSurface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.music_note,
                  color: isAvailable ? AppTheme.accentColor : AppTheme.textMuted,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _media['title'] ?? 'No media playing',
                      style: const TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isAvailable ? 'Now Playing' : 'No active player',
                      style: TextStyle(
                        color: isAvailable ? AppTheme.accentColor : AppTheme.textMuted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _ControlButton(
                icon: Icons.skip_previous_rounded,
                size: 44,
                onTap: () => MediaService.sendMediaKey('previous'),
              ),
              const SizedBox(width: 16),
              ScaleTransition(
                scale: _playScale,
                child: GestureDetector(
                  onTap: _handlePlayPause,
                  child: Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: AppTheme.accentColor,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.accentColor.withValues(alpha: 0.4),
                          blurRadius: 16,
                        ),
                      ],
                    ),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      transitionBuilder: (child, anim) => ScaleTransition(
                        scale: anim,
                        child: child,
                      ),
                      child: Icon(
                        _isPlaying
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        key: ValueKey(_isPlaying),
                        size: 32,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              _ControlButton(
                icon: Icons.skip_next_rounded,
                size: 44,
                onTap: () => MediaService.sendMediaKey('next'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ControlButton extends StatefulWidget {
  final IconData icon;
  final double size;
  final VoidCallback onTap;

  const _ControlButton({
    required this.icon,
    required this.size,
    required this.onTap,
  });

  @override
  State<_ControlButton> createState() => _ControlButtonState();
}

class _ControlButtonState extends State<_ControlButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
    );
    _scale = Tween<double>(begin: 1.0, end: 0.88).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) {
        _controller.reverse();
        widget.onTap();
      },
      onTapCancel: () => _controller.reverse(),
      child: ScaleTransition(
        scale: _scale,
        child: Container(
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            color: AppTheme.darkSurface,
            shape: BoxShape.circle,
            border: Border.all(color: AppTheme.darkBorder, width: 1),
          ),
          child: Icon(widget.icon, color: AppTheme.textSecondary, size: widget.size * 0.5),
        ),
      ),
    );
  }
}

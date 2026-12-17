import 'dart:async';
import 'package:flutter/material.dart';
import '../../app/theme.dart';

class ToolsScreen extends StatefulWidget {
  const ToolsScreen({super.key});

  @override
  State<ToolsScreen> createState() => _ToolsScreenState();
}

class _ToolsScreenState extends State<ToolsScreen> {
  int _selectedTool = 0;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('TOOLS', style: AppTheme.sectionTitle),
            const SizedBox(height: 12),
            _buildToolSelector(),
            const SizedBox(height: 16),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: _buildSelectedTool(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildToolSelector() {
    final tools = [
      {'icon': Icons.timer, 'label': 'Pomodoro'},
      {'icon': Icons.timer_outlined, 'label': 'Timer'},
      {'icon': Icons.av_timer, 'label': 'Stopwatch'},
    ];

    return Row(
      children: List.generate(tools.length, (index) {
        final tool = tools[index];
        final isSelected = _selectedTool == index;
        return Expanded(
          child: GestureDetector(
            onTap: () => setState(() => _selectedTool = index),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppTheme.accentColor.withValues(alpha: 0.15)
                    : AppTheme.darkCard,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected ? AppTheme.accentColor : AppTheme.darkBorder,
                ),
              ),
              child: Column(
                children: [
                  Icon(tool['icon'] as IconData, size: 20, color: isSelected ? AppTheme.accentColor : AppTheme.textMuted),
                  const SizedBox(height: 6),
                  Text(tool['label'] as String, style: TextStyle(
                    fontSize: 10,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    color: isSelected ? AppTheme.accentColor : AppTheme.textMuted,
                  )),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildSelectedTool() {
    switch (_selectedTool) {
      case 0:
        return const PomodoroTool(key: ValueKey('pomodoro'));
      case 1:
        return const TimerTool(key: ValueKey('timer'));
      case 2:
        return const StopwatchTool(key: ValueKey('stopwatch'));
      default:
        return const PomodoroTool(key: ValueKey('pomodoro'));
    }
  }
}

class PomodoroTool extends StatefulWidget {
  const PomodoroTool({super.key});

  @override
  State<PomodoroTool> createState() => _PomodoroToolState();
}

class _PomodoroToolState extends State<PomodoroTool> {
  int _selectedMinutes = 25;
  int _remainingSeconds = 0;
  bool _isRunning = false;
  bool _isPaused = false;
  Timer? _timer;

  final List<int> _presets = [5, 15, 25, 45, 60];

  @override
  void initState() {
    super.initState();
    _remainingSeconds = _selectedMinutes * 60;
  }

  void _start() {
    setState(() {
      _isRunning = true;
      _isPaused = false;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        setState(() => _remainingSeconds--);
      } else {
        _pause();
      }
    });
  }

  void _pause() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _isPaused = true;
    });
  }

  void _reset() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _isPaused = false;
      _remainingSeconds = _selectedMinutes * 60;
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String get _timeDisplay {
    final minutes = _remainingSeconds ~/ 60;
    final seconds = _remainingSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildPresets(),
        const SizedBox(height: 20),
        _buildTimerDisplay(),
        const SizedBox(height: 20),
        _buildControls(),
      ],
    );
  }

  Widget _buildPresets() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: _presets.map((minutes) {
        final isSelected = _selectedMinutes == minutes;
        return GestureDetector(
          onTap: _isRunning ? null : () {
            setState(() {
              _selectedMinutes = minutes;
              _remainingSeconds = minutes * 60;
            });
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.symmetric(horizontal: 6),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: isSelected ? AppTheme.accentColor : AppTheme.darkCard,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '${minutes}m',
              style: TextStyle(
                color: isSelected ? Colors.white : AppTheme.textMuted,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildTimerDisplay() {
    final progress = _remainingSeconds / (_selectedMinutes * 60);
    return Container(
      width: 180,
      height: 180,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppTheme.darkCard,
        border: Border.all(color: AppTheme.darkBorder),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 160,
            height: 160,
            child: CircularProgressIndicator(
              value: progress,
              strokeWidth: 6,
              backgroundColor: AppTheme.darkBorder,
              valueColor: AlwaysStoppedAnimation<Color>(
                _remainingSeconds > 0 ? AppTheme.accentColor : const Color(0xFF10B981),
              ),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _timeDisplay,
                style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 36,
                  fontWeight: FontWeight.w700,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _isRunning ? 'RUNNING' : _isPaused ? 'PAUSED' : 'READY',
                style: TextStyle(
                  color: _isRunning ? AppTheme.accentColor : AppTheme.textMuted,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.0,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildControls() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (!_isRunning)
          _buildControlButton(
            icon: Icons.refresh,
            onTap: _reset,
          ),
        if (_isRunning)
          _buildControlButton(
            icon: Icons.pause,
            onTap: _pause,
            primary: true,
          )
        else
          _buildControlButton(
            icon: Icons.play_arrow,
            onTap: _start,
            primary: true,
          ),
      ],
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required VoidCallback onTap,
    bool primary = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: primary ? 56 : 44,
        height: primary ? 56 : 44,
        decoration: BoxDecoration(
          color: primary ? AppTheme.accentColor : AppTheme.darkCard,
          shape: BoxShape.circle,
          border: primary ? null : Border.all(color: AppTheme.darkBorder),
        ),
        child: Icon(icon, color: primary ? Colors.white : AppTheme.textSecondary, size: primary ? 28 : 22),
      ),
    );
  }
}

class TimerTool extends StatefulWidget {
  const TimerTool({super.key});

  @override
  State<TimerTool> createState() => _TimerToolState();
}

class _TimerToolState extends State<TimerTool> {
  int _minutes = 5;
  int _seconds = 0;
  int _remainingSeconds = 0;
  bool _isRunning = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _remainingSeconds = _minutes * 60 + _seconds;
  }

  void _start() {
    if (_remainingSeconds <= 0) return;
    setState(() => _isRunning = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        setState(() => _remainingSeconds--);
      } else {
        _timer?.cancel();
        setState(() => _isRunning = false);
      }
    });
  }

  void _pause() {
    _timer?.cancel();
    setState(() => _isRunning = false);
  }

  void _reset() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _remainingSeconds = _minutes * 60 + _seconds;
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String get _timeDisplay {
    final m = _remainingSeconds ~/ 60;
    final s = _remainingSeconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (!_isRunning)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildAdjuster('Min', _minutes, (v) => setState(() { _minutes = v; _remainingSeconds = _minutes * 60 + _seconds; })),
              const SizedBox(width: 24),
              Text(':', style: TextStyle(color: AppTheme.textMuted, fontSize: 24)),
              const SizedBox(width: 24),
              _buildAdjuster('Sec', _seconds, (v) => setState(() { _seconds = v; _remainingSeconds = _minutes * 60 + _seconds; })),
            ],
          ),
        const SizedBox(height: 24),
        Text(
          _timeDisplay,
          style: const TextStyle(
            color: AppTheme.textPrimary,
            fontSize: 48,
            fontWeight: FontWeight.w700,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_isRunning)
              _buildButton(Icons.pause, _pause)
            else
              _buildButton(Icons.play_arrow, _start),
            const SizedBox(width: 16),
            _buildButton(Icons.refresh, _reset),
          ],
        ),
      ],
    );
  }

  Widget _buildAdjuster(String label, int value, ValueChanged<int> onChanged) {
    return Column(
      children: [
        GestureDetector(
          onTap: () => onChanged((value + 1).clamp(0, 59)),
          child: Container(
            width: 44,
            height: 36,
            decoration: BoxDecoration(
              color: AppTheme.darkCard,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppTheme.darkBorder),
            ),
            child: const Icon(Icons.add, size: 18, color: AppTheme.textSecondary),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: 44,
          child: Text(
            value.toString().padLeft(2, '0'),
            style: const TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 24,
              fontWeight: FontWeight.w700,
            ),
            textAlign: TextAlign.center,
          ),
        ),
        GestureDetector(
          onTap: () => onChanged((value - 1).clamp(0, 59)),
          child: Container(
            width: 44,
            height: 36,
            decoration: BoxDecoration(
              color: AppTheme.darkCard,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppTheme.darkBorder),
            ),
            child: const Icon(Icons.remove, size: 18, color: AppTheme.textSecondary),
          ),
        ),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(color: AppTheme.textMuted, fontSize: 10)),
      ],
    );
  }

  Widget _buildButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: AppTheme.accentColor,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: 28),
      ),
    );
  }
}

class StopwatchTool extends StatefulWidget {
  const StopwatchTool({super.key});

  @override
  State<StopwatchTool> createState() => _StopwatchToolState();
}

class _StopwatchToolState extends State<StopwatchTool> {
  int _elapsedMs = 0;
  bool _isRunning = false;
  Timer? _timer;
  List<int> _laps = [];

  @override
  void initState() {
    super.initState();
  }

  void _start() {
    setState(() => _isRunning = true);
    _timer = Timer.periodic(const Duration(milliseconds: 10), (timer) {
      setState(() => _elapsedMs += 10);
    });
  }

  void _pause() {
    _timer?.cancel();
    setState(() => _isRunning = false);
  }

  void _reset() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _elapsedMs = 0;
      _laps.clear();
    });
  }

  void _lap() {
    setState(() => _laps.insert(0, _elapsedMs));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _formatTime(int ms) {
    final minutes = ms ~/ 60000;
    final seconds = (ms % 60000) ~/ 1000;
    final centiseconds = (ms % 1000) ~/ 10;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}.${centiseconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          _formatTime(_elapsedMs),
          style: const TextStyle(
            color: AppTheme.textPrimary,
            fontSize: 48,
            fontWeight: FontWeight.w700,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_isRunning)
              _buildButton(Icons.flag, _lap)
            else
              _buildButton(Icons.refresh, _reset),
            const SizedBox(width: 16),
            if (_isRunning)
              _buildButton(Icons.pause, _pause, primary: true)
            else
              _buildButton(Icons.play_arrow, _start, primary: true),
            const SizedBox(width: 16),
            if (_elapsedMs > 0)
              _buildButton(Icons.stop, _reset)
            else
              const SizedBox(width: 48),
          ],
        ),
        if (_laps.isNotEmpty) ...[
          const SizedBox(height: 20),
          Expanded(
            child: ListView.builder(
              itemCount: _laps.length,
              itemBuilder: (context, index) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  margin: const EdgeInsets.only(bottom: 4),
                  decoration: AppTheme.cardDecoration,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Lap ${_laps.length - index}', style: TextStyle(color: AppTheme.textMuted)),
                      Text(_formatTime(_laps[index]), style: const TextStyle(
                        color: AppTheme.textPrimary,
                        fontWeight: FontWeight.w600,
                        fontFeatures: [FontFeature.tabularFigures()],
                      )),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildButton(IconData icon, VoidCallback onTap, {bool primary = false}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: primary ? 56 : 44,
        height: primary ? 56 : 44,
        decoration: BoxDecoration(
          color: primary ? AppTheme.accentColor : AppTheme.darkCard,
          shape: BoxShape.circle,
          border: primary ? null : Border.all(color: AppTheme.darkBorder),
        ),
        child: Icon(icon, color: primary ? Colors.white : AppTheme.textSecondary, size: primary ? 28 : 22),
      ),
    );
  }
}

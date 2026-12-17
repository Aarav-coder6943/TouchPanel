import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import '../../app/theme.dart';
import '../../services/system_stats_service.dart';
import '../../services/app_launcher_service.dart';
import '../../services/volume_service.dart';
import '../../services/media_service.dart';
import '../../services/storage_service.dart';
import '../../widgets/macropad_button.dart';
import '../../widgets/volume_control.dart';
import '../../widgets/media_controls.dart';
import '../../widgets/press_animation.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Timer _clockTimer;
  String _time = '';
  String _date = '';
  String _computerName = 'PC';
  Map<String, dynamic> _stats = {};
  int _volume = 50;
  bool _isMuted = false;
  Map<String, dynamic> _media = {'title': 'No media', 'available': false, 'isPlaying': false};
  List<Map<String, dynamic>> _apps = [];

  bool _systemExpanded = false;

  @override
  void initState() {
    super.initState();
    _updateClock();
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) => _updateClock());
    _computerName = Platform.environment['COMPUTERNAME'] ?? 'PC';
    SystemStatsService.startMonitoring(interval: const Duration(seconds: 3));
    SystemStatsService.statsStream.listen((stats) {
      if (mounted) setState(() => _stats = stats);
    });
    VolumeService.volumeStream.listen((data) {
      if (mounted) {
        setState(() {
          _volume = data['volume'] ?? _volume;
          _isMuted = data['muted'] ?? _isMuted;
        });
      }
    });
    MediaService.mediaStream.listen((data) {
      if (mounted) setState(() => _media = data);
    });
    _apps = StorageService.getApps().take(6).toList();
  }

  void _updateClock() {
    final now = DateTime.now();
    setState(() {
      _time = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
      final months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
      final days = ['Sun','Mon','Tue','Wed','Thu','Fri','Sat'];
      _date = '${days[now.weekday % 7]}, ${months[now.month - 1]} ${now.day}';
    });
  }

  @override
  void dispose() {
    _clockTimer.cancel();
    SystemStatsService.stopMonitoring();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isPortrait = screenWidth < 500;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 12),
            Expanded(
              child: isPortrait ? _buildPortraitLayout() : _buildLandscapeLayout(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _time,
                style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 36,
                  fontWeight: FontWeight.w700,
                  height: 1.0,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                _date,
                style: TextStyle(color: AppTheme.textMuted, fontSize: 12),
              ),
            ],
          ),
        ),
        Row(
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: Colors.green,
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: Colors.green.withValues(alpha: 0.5), blurRadius: 4)],
              ),
            ),
            const SizedBox(width: 6),
            Text(
              _computerName,
              style: TextStyle(color: AppTheme.textMuted, fontSize: 10),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPortraitLayout() {
    return SingleChildScrollView(
      child: Column(
        children: [
          _buildControlGrid(2),
          const SizedBox(height: 12),
          _buildSystemStatsBar(),
        ],
      ),
    );
  }

  Widget _buildLandscapeLayout() {
    return Column(
      children: [
        Expanded(
          child: _buildControlGrid(3),
        ),
        const SizedBox(height: 10),
        _buildSystemStatsBar(),
      ],
    );
  }

  Widget _buildControlGrid(int crossAxisCount) {
    return GridView.count(
      crossAxisCount: crossAxisCount,
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: crossAxisCount == 2 ? 1.3 : 1.2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        ExpandableMacropadButton(
          icon: Icons.volume_up,
          label: 'VOLUME',
          value: _isMuted ? 'MUTED' : '$_volume%',
          color: AppTheme.accentColor,
          builder: (isExpanded) => const VolumeControl(),
        ),
        ExpandableMacropadButton(
          icon: Icons.music_note,
          label: 'MEDIA',
          value: _media['available'] == true
              ? (_media['isPlaying'] == true ? 'Playing' : 'Paused')
              : 'None',
          color: const Color(0xFF8B5CF6),
          builder: (isExpanded) => const MediaControls(),
        ),
        _SystemStatsButton(
          stats: _stats,
          isExpanded: _systemExpanded,
          onTap: () => setState(() => _systemExpanded = !_systemExpanded),
        ),
        for (var app in _apps)
          _AppButton(
            app: app,
            onTap: () => AppLauncherService.launchApp(app['path']),
            onLongPress: () => _showAppOptions(app),
          ),
        if (_apps.length < 6)
          PressAnimation(
            onTap: () => Navigator.of(context).pushReplacement(
              PageRouteBuilder(
                pageBuilder: (_, _a, _b) => const _AppsNavigate(),
                transitionsBuilder: (_, _a, _b, child) => child,
              ),
            ),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.darkCard,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppTheme.darkBorder,
                  width: 1,
                  style: BorderStyle.solid,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppTheme.accentColor.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppTheme.accentColor.withValues(alpha: 0.2),
                        width: 1,
                        style: BorderStyle.solid,
                      ),
                    ),
                    child: Icon(Icons.add, color: AppTheme.accentColor.withValues(alpha: 0.5), size: 24),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'ADD APP',
                    style: TextStyle(
                      color: AppTheme.textMuted,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildSystemStatsBar() {
    return Container(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: AppTheme.cardDecoration,
      child: Row(
        children: [
          _StatChip(
            label: 'CPU',
            value: '${_getStatValue('cpu', 'usage')}%',
            color: const Color(0xFF3B82F6),
          ),
          const SizedBox(width: 8),
          _StatChip(
            label: 'RAM',
            value: '${_getStatValue('ram', 'usage')}%',
            color: const Color(0xFF8B5CF6),
          ),
          const SizedBox(width: 8),
          _StatChip(
            label: 'DISK',
            value: '${_getStatValue('disk', 'usage')}%',
            color: const Color(0xFF10B981),
          ),
          const Spacer(),
          PressAnimation(
            onTap: () => _confirmLock(),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppTheme.darkSurface,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.lock_outline, size: 14, color: AppTheme.textMuted),
                  const SizedBox(width: 4),
                  Text('LOCK', style: TextStyle(color: AppTheme.textMuted, fontSize: 10, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  dynamic _getStatValue(String category, String key) {
    final cat = _stats[category];
    if (cat is Map) {
      final val = cat[key];
      if (val is double) return val.toStringAsFixed(0);
      if (val is int) return val.toString();
      if (cat['available'] == false) return '--';
    }
    return '--';
  }

  Future<void> _confirmLock() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.darkCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Lock PC'),
        content: const Text('Are you sure you want to lock your computer?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: AppTheme.accentColor),
            child: const Text('Lock'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      AppLauncherService.lockPC();
    }
  }

  void _showAppOptions(Map<String, dynamic> app) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.darkCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.play_arrow),
              title: const Text('Launch'),
              onTap: () {
                Navigator.pop(context);
                AppLauncherService.launchApp(app['path']);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: Color(0xFFEF4444)),
              title: const Text('Remove', style: TextStyle(color: Color(0xFFEF4444))),
              onTap: () {
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _AppsNavigate extends StatelessWidget {
  const _AppsNavigate();

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Navigator.of(context).pop();
    });
    return const SizedBox.shrink();
  }
}

class _SystemStatsButton extends StatelessWidget {
  final Map<String, dynamic> stats;
  final bool isExpanded;
  final VoidCallback onTap;

  const _SystemStatsButton({
    required this.stats,
    required this.isExpanded,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cpu = _getStat(stats, 'cpu', 'usage');
    final ram = _getStat(stats, 'ram', 'usage');

    return PressAnimation(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isExpanded
              ? const Color(0xFF06B6D4).withValues(alpha: 0.1)
              : AppTheme.darkCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isExpanded
                ? const Color(0xFF06B6D4).withValues(alpha: 0.3)
                : AppTheme.darkBorder,
            width: 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: const Color(0xFF06B6D4).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.monitor, color: Color(0xFF06B6D4), size: 24),
            ),
            const SizedBox(height: 8),
            const Text(
              'SYSTEM',
              style: TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'CPU $cpu%  RAM $ram%',
              style: const TextStyle(
                color: Color(0xFF06B6D4),
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getStat(Map<String, dynamic> stats, String cat, String key) {
    final c = stats[cat];
    if (c is Map) {
      final v = c[key];
      if (v is double) return v.toStringAsFixed(0);
      if (v is int) return v.toString();
    }
    return '--';
  }
}

class _AppButton extends StatelessWidget {
  final Map<String, dynamic> app;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const _AppButton({
    required this.app,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final color = Color(app['color'] ?? AppTheme.accentColor.toARGB32());

    return PressAnimation(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppTheme.darkCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.darkBorder, width: 1),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                IconData(app['icon'] ?? Icons.apps.codePoint, fontFamily: 'MaterialIcons'),
                color: color,
                size: 24,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              app['name'],
              style: const TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatChip({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              color: AppTheme.textMuted,
              fontSize: 9,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

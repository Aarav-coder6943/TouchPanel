import 'package:flutter/material.dart';
import '../../app/theme.dart';
import '../../app/app.dart';
import '../../services/storage_service.dart';
import '../../services/display_service.dart';
import '../../services/startup_service.dart';

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  int _currentStep = 0;
  int _selectedDisplay = 0;
  bool _fullscreen = false;
  bool _launchOnStartup = false;
  Color _accentColor = AppTheme.accentColor;
  List<Map<String, dynamic>> _displays = [];

  final List<Color> _accentColors = [
    const Color(0xFF3B82F6),
    const Color(0xFF8B5CF6),
    const Color(0xFFEC4899),
    const Color(0xFF10B981),
    const Color(0xFFF59E0B),
    const Color(0xFFEF4444),
    const Color(0xFF06B6D4),
    const Color(0xFF84CC16),
  ];

  @override
  void initState() {
    super.initState();
    _loadDisplays();
  }

  Future<void> _loadDisplays() async {
    final displays = await DisplayService.getConnectedDisplays();
    setState(() {
      _displays = displays.isEmpty
          ? [{'name': 'Default Display', 'width': 1920, 'height': 1080, 'x': 0, 'y': 0, 'primary': true}]
          : displays;
    });
  }

  void _nextStep() {
    if (_currentStep < 4) {
      setState(() => _currentStep++);
    } else {
      _finishSetup();
    }
  }

  void _prevStep() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
    }
  }

  Future<void> _finishSetup() async {
    await StorageService.updateSetting('isFirstRun', false);
    await StorageService.updateSetting('selectedDisplay', _selectedDisplay);
    await StorageService.updateSetting('fullscreen', _fullscreen);
    await StorageService.updateSetting('accentColor', _accentColor.toARGB32());
    await StorageService.updateSetting('launchOnStartup', _launchOnStartup);
    if (_launchOnStartup) {
      await StartupService.setLaunchOnStartup(true);
    }
    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => const _SetupCompleteShell(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.darkBg,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: _buildStep(),
              ),
            ),
            _buildProgressBar(),
            _buildNavigation(),
          ],
        ),
      ),
    );
  }

  Widget _buildStep() {
    switch (_currentStep) {
      case 0:
        return _buildWelcomeStep();
      case 1:
        return _buildDisplayStep();
      case 2:
        return _buildThemeStep();
      case 3:
        return _buildModeStep();
      case 4:
        return _buildStartupStep();
      default:
        return _buildWelcomeStep();
    }
  }

  Widget _buildWelcomeStep() {
    return Center(
      key: const ValueKey('welcome'),
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppTheme.accentColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Icon(Icons.touch_app, size: 40, color: AppTheme.accentColor),
            ),
            const SizedBox(height: 32),
            Text(
              'Welcome to TouchPanel',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              'Your personal computer control center\noptimized for touchscreen displays.',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDisplayStep() {
    return Padding(
      key: const ValueKey('display'),
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('SELECT DISPLAY', style: AppTheme.sectionTitle),
          const SizedBox(height: 8),
          Text('Choose which display TouchPanel should use',
              style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 24),
          Expanded(
            child: ListView.builder(
              itemCount: _displays.length,
              itemBuilder: (context, index) {
                final display = _displays[index];
                final isSelected = _selectedDisplay == index;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedDisplay = index),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppTheme.accentColor.withValues(alpha: 0.1)
                            : AppTheme.darkCard,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isSelected ? AppTheme.accentColor : AppTheme.darkBorder,
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.monitor,
                            color: isSelected ? AppTheme.accentColor : AppTheme.textMuted,
                            size: 32,
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  display['name'],
                                  style: TextStyle(
                                    color: isSelected ? AppTheme.accentColor : AppTheme.textPrimary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${display["width"]}x${display["height"]}${display["primary"] ? " (Primary)" : ""}',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          if (isSelected)
                            Icon(Icons.check_circle, color: AppTheme.accentColor),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildThemeStep() {
    return Padding(
      key: const ValueKey('theme'),
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('ACCENT COLOR', style: AppTheme.sectionTitle),
          const SizedBox(height: 8),
          Text('Choose your preferred accent color',
              style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 24),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: _accentColors.map((color) {
              final isSelected = _accentColor.toARGB32() == color.toARGB32();
              return GestureDetector(
                onTap: () {
                  setState(() => _accentColor = color);
                  AppTheme.setAccentColor(color);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isSelected ? Colors.white : Colors.transparent,
                      width: 3,
                    ),
                    boxShadow: isSelected
                        ? [BoxShadow(color: color.withValues(alpha: 0.5), blurRadius: 16)]
                        : [],
                  ),
                  child: isSelected ? const Icon(Icons.check, color: Colors.white) : null,
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 32),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: AppTheme.cardDecoration,
            child: Row(
              children: [
                Icon(Icons.palette, color: _accentColor),
                const SizedBox(width: 12),
                Text('Preview', style: Theme.of(context).textTheme.titleMedium),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _accentColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text('Accent', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModeStep() {
    return Padding(
      key: const ValueKey('mode'),
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('DISPLAY MODE', style: AppTheme.sectionTitle),
          const SizedBox(height: 8),
          Text('Choose how TouchPanel should display',
              style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 24),
          _buildModeOption(
            title: 'Fullscreen',
            subtitle: 'Fills the entire display',
            icon: Icons.fullscreen,
            isSelected: _fullscreen,
            onTap: () => setState(() => _fullscreen = true),
          ),
          const SizedBox(height: 12),
          _buildModeOption(
            title: 'Windowed',
            subtitle: 'Standard window with title bar',
            icon: Icons.crop_square,
            isSelected: !_fullscreen,
            onTap: () => setState(() => _fullscreen = false),
          ),
        ],
      ),
    );
  }

  Widget _buildModeOption({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.accentColor.withValues(alpha: 0.1)
              : AppTheme.darkCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppTheme.accentColor : AppTheme.darkBorder,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: isSelected ? AppTheme.accentColor : AppTheme.textMuted, size: 32),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(
                    color: isSelected ? AppTheme.accentColor : AppTheme.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  )),
                  const SizedBox(height: 4),
                  Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
            if (isSelected) Icon(Icons.check_circle, color: AppTheme.accentColor),
          ],
        ),
      ),
    );
  }

  Widget _buildStartupStep() {
    return Padding(
      key: const ValueKey('startup'),
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('STARTUP', style: AppTheme.sectionTitle),
          const SizedBox(height: 8),
          Text('Configure TouchPanel startup behavior',
              style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 24),
          _buildSwitchOption(
            title: 'Launch on Windows startup',
            subtitle: 'TouchPanel will start automatically when you log in',
            value: _launchOnStartup,
            onChanged: (value) => setState(() => _launchOnStartup = value),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: AppTheme.cardDecoration,
            child: Row(
              children: [
                Icon(Icons.info_outline, color: AppTheme.textMuted),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'You can change these settings later in the Settings page.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSwitchOption({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.cardDecoration,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontWeight: FontWeight.w600,
                )),
                const SizedBox(height: 4),
                Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: AppTheme.accentColor,
          ),
        ],
      ),
    );
  }

  Widget _buildProgressBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
      child: Row(
        children: List.generate(5, (index) {
          return Expanded(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.symmetric(horizontal: 2),
              height: 3,
              decoration: BoxDecoration(
                color: index <= _currentStep
                    ? AppTheme.accentColor
                    : AppTheme.darkBorder,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildNavigation() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Row(
        children: [
          if (_currentStep > 0)
            TextButton(
              onPressed: _prevStep,
              child: Text('Back', style: TextStyle(color: AppTheme.textMuted)),
            )
          else
            const SizedBox.shrink(),
          const Spacer(),
          FilledButton(
            onPressed: _nextStep,
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.accentColor,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: Text(_currentStep == 4 ? 'Get Started' : 'Next'),
          ),
        ],
      ),
    );
  }
}

class _SetupCompleteShell extends StatelessWidget {
  const _SetupCompleteShell();

  @override
  Widget build(BuildContext context) {
    return TouchPanelApp();
  }
}

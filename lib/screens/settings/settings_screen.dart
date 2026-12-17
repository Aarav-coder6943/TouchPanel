import 'package:flutter/material.dart';
import '../../app/theme.dart';
import '../../services/storage_service.dart';
import '../../services/startup_service.dart';
import '../../services/display_service.dart';
import '../../services/clipboard_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late Map<String, dynamic> _settings;
  List<Map<String, dynamic>> _displays = [];
  List<String> _clipboardHistory = [];
  bool _showClipboard = false;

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
    _settings = StorageService.getSettings();
    _loadDisplays();
    _loadClipboard();
  }

  Future<void> _loadDisplays() async {
    final displays = await DisplayService.getConnectedDisplays();
    setState(() => _displays = displays);
  }

  void _loadClipboard() {
    setState(() => _clipboardHistory = ClipboardService.history);
  }

  Future<void> _updateSetting(String key, dynamic value) async {
    await StorageService.updateSetting(key, value);
    setState(() => _settings = StorageService.getSettings());
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('SETTINGS', style: AppTheme.sectionTitle),
                const Spacer(),
                if (_showClipboard)
                  TextButton(
                    onPressed: () => setState(() => _showClipboard = false),
                    child: const Text('Back to Settings'),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: _showClipboard ? _buildClipboardPanel() : _buildSettingsList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsList() {
    return ListView(
      children: [
        _buildSection('APPEARANCE', [
          _buildSwitchTile(
            'Dark Mode',
            'Use dark theme',
            Icons.dark_mode,
            _settings['darkMode'] ?? true,
            (v) => _updateSetting('darkMode', v),
          ),
          _buildColorPicker(),
        ]),
        const SizedBox(height: 12),
        _buildSection('DISPLAY', [
          _buildDisplaySelector(),
          _buildOrientationTile(),
          _buildSwitchTile(
            'Rotate Windows Display',
            'Also rotate the Windows display orientation',
            Icons.screen_rotation,
            _settings['rotateWindowsDisplay'] ?? false,
            (v) => _updateSetting('rotateWindowsDisplay', v),
          ),
          _buildSwitchTile(
            'Fullscreen',
            'Launch in fullscreen mode',
            Icons.fullscreen,
            _settings['fullscreen'] ?? false,
            (v) => _updateSetting('fullscreen', v),
          ),
          _buildSwitchTile(
            'Borderless',
            'Remove window borders',
            Icons.crop_square,
            _settings['borderless'] ?? false,
            (v) => _updateSetting('borderless', v),
          ),
          _buildSwitchTile(
            'Remember Position',
            'Save window position on exit',
            Icons.save,
            _settings['rememberPosition'] ?? true,
            (v) => _updateSetting('rememberPosition', v),
          ),
        ]),
        const SizedBox(height: 12),
        _buildSection('STARTUP', [
          _buildSwitchTile(
            'Launch on Startup',
            'Start TouchPanel when Windows starts',
            Icons.power_settings_new,
            _settings['launchOnStartup'] ?? false,
            (v) {
              _updateSetting('launchOnStartup', v);
              StartupService.setLaunchOnStartup(v);
            },
          ),
          _buildSwitchTile(
            'Launch Minimized',
            'Start minimized to tray',
            Icons.minimize,
            _settings['launchMinimized'] ?? false,
            (v) => _updateSetting('launchMinimized', v),
          ),
        ]),
        const SizedBox(height: 12),
        _buildSection('SYSTEM', [
          _buildDropdownTile(
            'Refresh Rate',
            'How often to update statistics',
            Icons.speed,
            _settings['refreshRate'] ?? 2,
            {
              1: 'Fast (1s)',
              2: 'Normal (2s)',
              5: 'Slow (5s)',
            },
            (v) => _updateSetting('refreshRate', v),
          ),
          _buildSwitchTile(
            'Animations',
            'Enable smooth animations',
            Icons.animation,
            _settings['animationsEnabled'] ?? true,
            (v) => _updateSetting('animationsEnabled', v),
          ),
          _buildSwitchTile(
            'Clipboard History',
            'Track clipboard changes',
            Icons.content_paste,
            _settings['clipboardEnabled'] ?? true,
            (v) {
              _updateSetting('clipboardEnabled', v);
              if (v) {
                ClipboardService.startMonitoring();
              } else {
                ClipboardService.stopMonitoring();
              }
            },
          ),
        ]),
        const SizedBox(height: 12),
        _buildSection('CLIPBOARD', [
          _buildActionTile(
            'Clipboard History',
            'View copied text',
            Icons.content_paste,
            () => setState(() => _showClipboard = true),
          ),
        ]),
        const SizedBox(height: 12),
        _buildSection('ABOUT', [
          _buildInfoTile('Version', '2.0.0'),
          _buildInfoTile('Build', '2026.09'),
          _buildInfoTile('Platform', 'Windows x64'),
        ]),
        const SizedBox(height: 32),
      ],
    );
  }

  Widget _buildClipboardPanel() {
    return Column(
      children: [
        Row(
          children: [
            Text('CLIPBOARD HISTORY', style: AppTheme.sectionTitle),
            const Spacer(),
            if (_clipboardHistory.isNotEmpty)
              TextButton(
                onPressed: () {
                  ClipboardService.clearHistory();
                  _loadClipboard();
                },
                child: const Text('Clear All', style: TextStyle(color: Color(0xFFEF4444))),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Expanded(
          child: _clipboardHistory.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.content_paste, size: 48, color: AppTheme.textMuted),
                      const SizedBox(height: 16),
                      Text('No clipboard entries yet', style: Theme.of(context).textTheme.bodyMedium),
                    ],
                  ),
                )
              : ListView.builder(
                  itemCount: _clipboardHistory.length,
                  itemBuilder: (context, index) {
                    final entry = _clipboardHistory[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: GestureDetector(
                        onTap: () {
                          ClipboardService.copyToClipboard(entry);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Text('Copied to clipboard'),
                              backgroundColor: AppTheme.accentColor,
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: AppTheme.cardDecoration,
                          child: Text(
                            entry,
                            style: const TextStyle(color: AppTheme.textPrimary, fontSize: 13),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppTheme.sectionTitle),
        const SizedBox(height: 8),
        Container(
          decoration: AppTheme.cardDecoration,
          child: Column(
            children: [
              for (int i = 0; i < children.length; i++) ...[
                children[i],
                if (i < children.length - 1)
                  Divider(height: 1, color: AppTheme.darkBorder, indent: 16, endIndent: 16),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSwitchTile(
    String title,
    String subtitle,
    IconData icon,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return ListTile(
      leading: Icon(icon, color: AppTheme.textMuted, size: 22),
      title: Text(title, style: const TextStyle(color: AppTheme.textPrimary, fontSize: 14)),
      subtitle: Text(subtitle, style: TextStyle(color: AppTheme.textMuted, fontSize: 11)),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeThumbColor: AppTheme.accentColor,
      ),
    );
  }

  Widget _buildActionTile(
    String title,
    String subtitle,
    IconData icon,
    VoidCallback onTap,
  ) {
    return ListTile(
      leading: Icon(icon, color: AppTheme.textMuted, size: 22),
      title: Text(title, style: const TextStyle(color: AppTheme.textPrimary, fontSize: 14)),
      subtitle: Text(subtitle, style: TextStyle(color: AppTheme.textMuted, fontSize: 11)),
      trailing: Icon(Icons.chevron_right, color: AppTheme.textMuted, size: 22),
      onTap: onTap,
    );
  }

  Widget _buildInfoTile(String title, String value) {
    return ListTile(
      title: Text(title, style: const TextStyle(color: AppTheme.textPrimary, fontSize: 14)),
      trailing: Text(value, style: TextStyle(color: AppTheme.textMuted, fontSize: 13)),
    );
  }

  Widget _buildDisplaySelector() {
    return ListTile(
      leading: Icon(Icons.monitor, color: AppTheme.textMuted, size: 22),
      title: const Text('Target Display', style: TextStyle(color: AppTheme.textPrimary, fontSize: 14)),
      subtitle: Text(
        _displays.isEmpty ? 'No displays detected' : '${_displays.length} display(s) found',
        style: TextStyle(color: AppTheme.textMuted, fontSize: 11),
      ),
      trailing: DropdownButton<int>(
        value: _settings['selectedDisplay'] ?? 0,
        dropdownColor: AppTheme.darkCard,
        underline: const SizedBox(),
        items: List.generate(_displays.length, (i) {
          return DropdownMenuItem(
            value: i,
            child: Text(_displays[i]['name'] ?? 'Display ${i + 1}'),
          );
        }),
        onChanged: (v) {
          if (v != null) _updateSetting('selectedDisplay', v);
        },
      ),
    );
  }

  Widget _buildOrientationTile() {
    final currentOrientation = _settings['orientation'] ?? 'landscape';
    return ListTile(
      leading: Icon(Icons.screen_rotation, color: AppTheme.textMuted, size: 22),
      title: const Text('Display Orientation', style: TextStyle(color: AppTheme.textPrimary, fontSize: 14)),
      subtitle: Text('TouchPanel layout orientation', style: TextStyle(color: AppTheme.textMuted, fontSize: 11)),
      trailing: DropdownButton<String>(
        value: currentOrientation,
        dropdownColor: AppTheme.darkCard,
        underline: const SizedBox(),
        items: const [
          DropdownMenuItem(value: 'landscape', child: Text('Landscape')),
          DropdownMenuItem(value: 'portrait', child: Text('Portrait')),
        ],
        onChanged: (v) {
          if (v != null) _updateSetting('orientation', v);
        },
      ),
    );
  }

  Widget _buildDropdownTile(
    String title,
    String subtitle,
    IconData icon,
    dynamic value,
    Map<dynamic, String> options,
    ValueChanged<dynamic> onChanged,
  ) {
    return ListTile(
      leading: Icon(icon, color: AppTheme.textMuted, size: 22),
      title: Text(title, style: const TextStyle(color: AppTheme.textPrimary, fontSize: 14)),
      subtitle: Text(subtitle, style: TextStyle(color: AppTheme.textMuted, fontSize: 11)),
      trailing: DropdownButton<dynamic>(
        value: value,
        dropdownColor: AppTheme.darkCard,
        underline: const SizedBox(),
        items: options.entries.map((e) {
          return DropdownMenuItem(
            value: e.key,
            child: Text(e.value),
          );
        }).toList(),
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildColorPicker() {
    final currentColor = Color(_settings['accentColor'] ?? AppTheme.accentColor.toARGB32());
    return ListTile(
      leading: Icon(Icons.palette, color: AppTheme.textMuted, size: 22),
      title: const Text('Accent Color', style: TextStyle(color: AppTheme.textPrimary, fontSize: 14)),
      subtitle: Text('Choose your accent color', style: TextStyle(color: AppTheme.textMuted, fontSize: 11)),
      trailing: Wrap(
        spacing: 6,
        children: _accentColors.map((color) {
          final isSelected = currentColor.toARGB32() == color.toARGB32();
          return GestureDetector(
            onTap: () {
              _updateSetting('accentColor', color.toARGB32());
              AppTheme.setAccentColor(color);
            },
            child: Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? Colors.white : Colors.transparent,
                  width: 2,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

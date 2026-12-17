import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'theme.dart';
import '../services/storage_service.dart';
import '../screens/home/home_screen.dart';
import '../screens/apps/apps_screen.dart';
import '../screens/media/media_screen.dart';
import '../screens/network/network_screen.dart';
import '../screens/tools/tools_screen.dart';
import '../screens/projects/projects_screen.dart';
import '../screens/notes/notes_screen.dart';
import '../screens/settings/settings_screen.dart';
import '../screens/setup/setup_screen.dart';

class TouchPanelApp extends StatefulWidget {
  const TouchPanelApp({super.key});

  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  @override
  State<TouchPanelApp> createState() => _TouchPanelAppState();
}

class _TouchPanelAppState extends State<TouchPanelApp> {
  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final settings = StorageService.getSettings();
    final bool isFirstRun = settings['isFirstRun'] ?? true;

    if (settings['accentColor'] != null) {
      AppTheme.setAccentColor(Color(settings['accentColor']));
    }

    return MaterialApp(
      title: 'TouchPanel',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      navigatorKey: TouchPanelApp.navigatorKey,
      home: isFirstRun ? const SetupScreen() : const _MainShell(),
    );
  }
}

class _MainShell extends StatefulWidget {
  const _MainShell();

  @override
  State<_MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<_MainShell> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const HomeScreen(),
    const AppsScreen(),
    const MediaScreen(),
    const NetworkScreen(),
    const ToolsScreen(),
    const ProjectsScreen(),
    const NotesScreen(),
    const SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isCompact = screenWidth < 600;

    return Scaffold(
      body: Row(
        children: [
          if (!isCompact)
            _buildSideNav(context)
          else
            const SizedBox.shrink(),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: _screens[_currentIndex],
            ),
          ),
        ],
      ),
      bottomNavigationBar: isCompact ? _buildBottomNav(context) : null,
    );
  }

  Widget _buildSideNav(BuildContext context) {
    final items = _navItems();
    return Container(
      width: 72,
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        border: Border(
          right: BorderSide(color: AppTheme.darkBorder, width: 1),
        ),
      ),
      child: Column(
        children: [
          const SizedBox(height: 16),
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppTheme.accentColor.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.touch_app, color: AppTheme.accentColor, size: 22),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: ListView.builder(
              itemCount: items.length,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              itemBuilder: (context, index) {
                final item = items[index];
                final isSelected = _currentIndex == index;
                return _NavButton(
                  icon: item['icon'] as IconData,
                  label: item['label'] as String,
                  isSelected: isSelected,
                  onTap: () => setState(() => _currentIndex = index),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget? _buildBottomNav(BuildContext context) {
    final items = _navItems();
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        border: Border(
          top: BorderSide(color: AppTheme.darkBorder, width: 1),
        ),
      ),
      child: SafeArea(
        child: SizedBox(
          height: 64,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(items.length, (index) {
              final item = items[index];
              final isSelected = _currentIndex == index;
              return _BottomNavButton(
                icon: item['icon'] as IconData,
                label: item['label'] as String,
                isSelected: isSelected,
                onTap: () => setState(() => _currentIndex = index),
              );
            }),
          ),
        ),
      ),
    );
  }

  List<Map<String, dynamic>> _navItems() => [
    {'icon': Icons.home_rounded, 'label': 'Home'},
    {'icon': Icons.apps_rounded, 'label': 'Apps'},
    {'icon': Icons.music_note_rounded, 'label': 'Media'},
    {'icon': Icons.wifi_rounded, 'label': 'Network'},
    {'icon': Icons.build_rounded, 'label': 'Tools'},
    {'icon': Icons.dashboard_rounded, 'label': 'Projects'},
    {'icon': Icons.note_alt_rounded, 'label': 'Notes'},
    {'icon': Icons.settings_rounded, 'label': 'Settings'},
  ];
}

class _NavButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavButton({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppTheme.accentColor.withValues(alpha: 0.15)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 22,
                  color: isSelected ? AppTheme.accentColor : AppTheme.textMuted,
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    color: isSelected ? AppTheme.accentColor : AppTheme.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BottomNavButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _BottomNavButton({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 52,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 22,
              color: isSelected ? AppTheme.accentColor : AppTheme.textMuted,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 9,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: isSelected ? AppTheme.accentColor : AppTheme.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

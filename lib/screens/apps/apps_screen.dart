import 'dart:io';
import 'package:flutter/material.dart';
import '../../app/theme.dart';
import '../../services/storage_service.dart';
import '../../services/app_launcher_service.dart';
import '../../widgets/press_animation.dart';

class AppsScreen extends StatefulWidget {
  const AppsScreen({super.key});

  @override
  State<AppsScreen> createState() => _AppsScreenState();
}

class _AppsScreenState extends State<AppsScreen> {
  List<Map<String, dynamic>> _apps = [];

  @override
  void initState() {
    super.initState();
    _loadApps();
  }

  void _loadApps() {
    setState(() => _apps = StorageService.getApps());
  }

  Future<void> _addApp() async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => const _AddAppDialog(),
    );

    if (result != null) {
      final app = {
        'name': result['name'],
        'path': result['path'],
        'icon': result['icon'] ?? Icons.apps.codePoint,
        'color': result['color'] ?? AppTheme.accentColor.toARGB32(),
        'order': _apps.length,
      };
      await StorageService.addApp(app);
      _loadApps();
    }
  }

  Future<void> _editApp(int index) async {
    final app = _apps[index];
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => _AddAppDialog(
        initialName: app['name'],
        initialPath: app['path'],
        isEditing: true,
      ),
    );

    if (result != null) {
      final updated = {
        'name': result['name'],
        'path': result['path'],
        'icon': result['icon'] ?? app['icon'],
        'color': result['color'] ?? app['color'],
        'order': app['order'] ?? index,
      };
      await StorageService.updateApp(index, updated);
      _loadApps();
    }
  }

  Future<void> _removeApp(int index) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.darkCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Remove Application'),
        content: Text('Remove "${_apps[index]['name']}" from your apps?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFFEF4444)),
            child: const Text('Remove'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await StorageService.removeApp(index);
      _loadApps();
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isPortrait = screenWidth < 500;
    final crossAxisCount = isPortrait ? 3 : 4;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('APPS', style: AppTheme.sectionTitle),
                const Spacer(),
                PressAnimation(
                  onTap: _addApp,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppTheme.accentColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.add, size: 16, color: AppTheme.accentColor),
                        const SizedBox(width: 4),
                        Text(
                          'ADD',
                          style: TextStyle(
                            color: AppTheme.accentColor,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: _apps.isEmpty
                  ? _buildEmptyState()
                  : GridView.builder(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        mainAxisSpacing: 10,
                        crossAxisSpacing: 10,
                        childAspectRatio: 1.0,
                      ),
                      itemCount: _apps.length,
                      itemBuilder: (context, index) {
                        final app = _apps[index];
                        final color = Color(app['color'] ?? AppTheme.accentColor.toARGB32());
                        return PressAnimation(
                          onTap: () => AppLauncherService.launchApp(app['path']),
                          onLongPress: () => _showAppOptions(index),
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppTheme.darkCard,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppTheme.darkBorder, width: 1),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: color.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Icon(
                                    IconData(app['icon'] ?? Icons.apps.codePoint, fontFamily: 'MaterialIcons'),
                                    color: color,
                                    size: 26,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  app['name'],
                                  style: const TextStyle(
                                    color: AppTheme.textPrimary,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 11,
                                  ),
                                  textAlign: TextAlign.center,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: AppTheme.accentColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(Icons.apps, size: 36, color: AppTheme.accentColor.withValues(alpha: 0.5)),
          ),
          const SizedBox(height: 16),
          Text(
            'No apps yet',
            style: TextStyle(color: AppTheme.textMuted, fontSize: 14),
          ),
          const SizedBox(height: 4),
          Text(
            'Tap ADD to get started',
            style: TextStyle(color: AppTheme.textMuted, fontSize: 12),
          ),
          const SizedBox(height: 16),
          PressAnimation(
            onTap: _addApp,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: AppTheme.accentColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'ADD APPLICATION',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showAppOptions(int index) {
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
                AppLauncherService.launchApp(_apps[index]['path']);
              },
            ),
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text('Edit'),
              onTap: () {
                Navigator.pop(context);
                _editApp(index);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: Color(0xFFEF4444)),
              title: const Text('Remove', style: TextStyle(color: Color(0xFFEF4444))),
              onTap: () {
                Navigator.pop(context);
                _removeApp(index);
              },
            ),
          ],
        ),
      ),
    );
  }
}

Future<String?> pickExeFile(BuildContext context) async {
  try {
    final result = await Process.run('powershell', [
      '-NoProfile', '-Command',
      r"""
      Add-Type -AssemblyName System.Windows.Forms
      $dialog = New-Object System.Windows.Forms.OpenFileDialog
      $dialog.Title = 'Select Application'
      $dialog.Filter = 'Executables (*.exe)|*.exe|All Files (*.*)|*.*'
      $dialog.InitialDirectory = [Environment]::GetFolderPath('ProgramFiles')
      $dialog.Multiselect = $false
      if ($dialog.ShowDialog() -eq 'OK') {
          Write-Output $dialog.FileName
      }
      """
    ]);
    final path = result.stdout.toString().trim();
    if (path.isNotEmpty && path.endsWith('.exe')) {
      return path;
    }
    return null;
  } catch (_) {
    return null;
  }
}

class _AddAppDialog extends StatefulWidget {
  final String? initialName;
  final String? initialPath;
  final bool isEditing;

  const _AddAppDialog({
    this.initialName,
    this.initialPath,
    this.isEditing = false,
  });

  @override
  State<_AddAppDialog> createState() => _AddAppDialogState();
}

class _AddAppDialogState extends State<_AddAppDialog> {
  late TextEditingController _nameController;
  late TextEditingController _pathController;
  IconData? _detectedIcon;
  bool _isPicking = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName ?? '');
    _pathController = TextEditingController(text: widget.initialPath ?? '');
    if (_pathController.text.isNotEmpty) {
      _detectedIcon = _getIconForExe(_pathController.text);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _pathController.dispose();
    super.dispose();
  }

  Future<void> _pickExe() async {
    setState(() => _isPicking = true);
    try {
      final path = await pickExeFile(context);
      if (path != null && mounted) {
        setState(() {
          _pathController.text = path;
          _detectedIcon = _getIconForExe(path);
        });

        if (_nameController.text.isEmpty || _nameController.text == widget.initialName) {
          final name = AppLauncherService.getExeName(path);
          setState(() {
            _nameController.text = name;
          });
        }
      }
    } finally {
      if (mounted) setState(() => _isPicking = false);
    }
  }

  IconData _getIconForExe(String path) {
    final name = path.toLowerCase();
    if (name.contains('chrome')) return Icons.language;
    if (name.contains('firefox')) return Icons.language;
    if (name.contains('edge')) return Icons.language;
    if (name.contains('code') || name.contains('vscode')) return Icons.code;
    if (name.contains('spotify')) return Icons.music_note;
    if (name.contains('discord')) return Icons.chat;
    if (name.contains('steam')) return Icons.sports_esports;
    if (name.contains('notepad')) return Icons.edit_note;
    if (name.contains('explorer') || name.contains('file')) return Icons.folder;
    if (name.contains('terminal') || name.contains('cmd') || name.contains('powershell')) return Icons.terminal;
    if (name.contains('word')) return Icons.description;
    if (name.contains('excel')) return Icons.table_chart;
    if (name.contains('powerpoint') || name.contains('ppt')) return Icons.slideshow;
    if (name.contains('photoshop') || name.contains('ps')) return Icons.brush;
    if (name.contains('figma')) return Icons.design_services;
    if (name.contains('blender')) return Icons.view_in_ar;
    if (name.contains('unity')) return Icons.view_in_ar;
    if (name.contains('obs')) return Icons.videocam;
    if (name.contains('vlc')) return Icons.movie;
    if (name.contains('sublime') || name.contains('atom') || name.contains('vim')) return Icons.code;
    if (name.contains('git')) return Icons.account_tree;
    if (name.contains('docker')) return Icons.view_in_ar;
    if (name.contains('postman')) return Icons.send;
    if (name.contains('slack')) return Icons.chat;
    if (name.contains('teams')) return Icons.chat;
    if (name.contains('zoom') || name.contains('skype')) return Icons.video_call;
    return Icons.apps;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppTheme.darkCard,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(widget.isEditing ? 'Edit Application' : 'Add Application'),
      content: SizedBox(
        width: 340,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_detectedIcon != null && _pathController.text.isNotEmpty) ...[
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: AppTheme.accentColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(_detectedIcon, color: AppTheme.accentColor, size: 32),
              ),
              const SizedBox(height: 12),
            ],
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: 'Name',
                filled: true,
                fillColor: AppTheme.darkSurface,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _pathController,
              readOnly: true,
              decoration: InputDecoration(
                labelText: 'Executable',
                filled: true,
                fillColor: AppTheme.darkSurface,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                suffixIcon: _isPicking
                    ? const Padding(
                        padding: EdgeInsets.all(12),
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    : IconButton(
                        icon: const Icon(Icons.folder_open),
                        onPressed: _pickExe,
                      ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (_nameController.text.isNotEmpty && _pathController.text.isNotEmpty) {
              Navigator.pop(context, {
                'name': _nameController.text,
                'path': _pathController.text,
                'icon': _detectedIcon?.codePoint ?? Icons.apps.codePoint,
                'color': AppTheme.accentColor.toARGB32(),
              });
            }
          },
          style: FilledButton.styleFrom(backgroundColor: AppTheme.accentColor),
          child: Text(widget.isEditing ? 'Save' : 'Add'),
        ),
      ],
    );
  }
}

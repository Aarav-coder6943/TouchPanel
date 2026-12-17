import 'package:hive/hive.dart';

class StorageService {
  static late Box _settingsBox;
  static late Box _appsBox;
  static late Box _projectsBox;
  static late Box _notesBox;

  static const String _settingsBoxName = 'touchpanel_settings';
  static const String _appsBoxName = 'touchpanel_apps';
  static const String _projectsBoxName = 'touchpanel_projects';
  static const String _notesBoxName = 'touchpanel_notes';

  static Future<void> initialize() async {
    _settingsBox = await Hive.openBox(_settingsBoxName);
    _appsBox = await Hive.openBox(_appsBoxName);
    _projectsBox = await Hive.openBox(_projectsBoxName);
    _notesBox = await Hive.openBox(_notesBoxName);

    if (_settingsBox.get('isFirstRun') == null) {
      await _settingsBox.put('isFirstRun', true);
      await _settingsBox.put('darkMode', true);
      await _settingsBox.put('accentColor', 0xFF3B82F6);
      await _settingsBox.put('uiScale', 1.0);
      await _settingsBox.put('fullscreen', false);
      await _settingsBox.put('borderless', false);
      await _settingsBox.put('rememberPosition', true);
      await _settingsBox.put('launchOnStartup', false);
      await _settingsBox.put('launchMinimized', false);
      await _settingsBox.put('refreshRate', 2);
      await _settingsBox.put('animationsEnabled', true);
      await _settingsBox.put('clipboardEnabled', true);
      await _settingsBox.put('selectedDisplay', 0);
      await _settingsBox.put('windowWidth', 800);
      await _settingsBox.put('windowHeight', 480);
      await _settingsBox.put('windowX', 100);
      await _settingsBox.put('windowY', 100);
      await _settingsBox.put('orientation', 'landscape');
      await _settingsBox.put('rotateWindowsDisplay', false);
    }
  }

  static Map<String, dynamic> getSettings() {
    return Map<String, dynamic>.from(_settingsBox.toMap());
  }

  static Future<void> updateSetting(String key, dynamic value) async {
    await _settingsBox.put(key, value);
  }

  static dynamic getSetting(String key, {dynamic defaultValue}) {
    return _settingsBox.get(key, defaultValue: defaultValue);
  }

  static List<Map<String, dynamic>> getApps() {
    return _appsBox.values.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  static Future<void> addApp(Map<String, dynamic> app) async {
    await _appsBox.add(app);
  }

  static Future<void> updateApp(int index, Map<String, dynamic> app) async {
    await _appsBox.putAt(index, app);
  }

  static Future<void> removeApp(int index) async {
    await _appsBox.deleteAt(index);
  }

  static Future<void> reorderApps(int oldIndex, int newIndex) async {
    if (oldIndex < newIndex) newIndex -= 1;
    final apps = getApps();
    final item = apps.removeAt(oldIndex);
    apps.insert(newIndex, item);
    for (int i = 0; i < apps.length; i++) {
      apps[i]['order'] = i;
      await _appsBox.putAt(i, apps[i]);
    }
  }

  static List<Map<String, dynamic>> getProjects() {
    return _projectsBox.values.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  static Future<void> addProject(Map<String, dynamic> project) async {
    await _projectsBox.add(project);
  }

  static Future<void> updateProject(int index, Map<String, dynamic> project) async {
    await _projectsBox.putAt(index, project);
  }

  static Future<void> removeProject(int index) async {
    await _projectsBox.deleteAt(index);
  }

  static List<Map<String, dynamic>> getNotes() {
    return _notesBox.values.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  static Future<void> addNote(Map<String, dynamic> note) async {
    await _notesBox.add(note);
  }

  static Future<void> updateNote(int index, Map<String, dynamic> note) async {
    await _notesBox.putAt(index, note);
  }

  static Future<void> removeNote(int index) async {
    await _notesBox.deleteAt(index);
  }
}

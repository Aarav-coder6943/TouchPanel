import 'dart:async';
import 'dart:io';

class ClipboardService {
  static Timer? _timer;
  static List<String> _history = [];
  static String _lastContent = '';

  static List<String> get history => List.unmodifiable(_history);

  static void startMonitoring() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _checkClipboard());
  }

  static void stopMonitoring() {
    _timer?.cancel();
    _timer = null;
  }

  static Future<void> _checkClipboard() async {
    try {
      final result = await Process.run('powershell', [
        '-Command',
        'Get-Clipboard -Format Text -ErrorAction SilentlyContinue'
      ]);
      final content = result.stdout.toString().trim();
      if (content.isNotEmpty && content != _lastContent && content.length < 5000) {
        _lastContent = content;
        _history.insert(0, content);
        if (_history.length > 20) {
          _history = _history.sublist(0, 20);
        }
      }
    } catch (_) {}
  }

  static Future<void> copyToClipboard(String text) async {
    try {
      await Process.run('powershell', [
        '-Command',
        'Set-Clipboard -Value "$text"'
      ]);
      _lastContent = text;
    } catch (_) {}
  }

  static void clearHistory() {
    _history.clear();
  }

  static void dispose() {
    stopMonitoring();
  }
}

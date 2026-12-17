import 'dart:io';

class AppLauncherService {
  static Future<void> launchApp(String path) async {
    try {
      final file = File(path);
      if (await file.exists()) {
        await Process.start(path, [], runInShell: true);
      }
    } catch (e) {
      try {
        await Process.start('cmd', ['/c', 'start', '', '"$path"'], runInShell: true);
      } catch (_) {}
    }
  }

  static Future<void> openSettings() async {
    try {
      await Process.start('ms-settings:', [], runInShell: true);
    } catch (_) {}
  }

  static Future<void> openExplorer() async {
    try {
      await Process.start('explorer.exe', [], runInShell: true);
    } catch (_) {}
  }

  static Future<void> openTerminal() async {
    try {
      await Process.start('wt.exe', [], runInShell: true);
    } catch (_) {
      try {
        await Process.start('cmd.exe', [], runInShell: true);
      } catch (_) {}
    }
  }

  static Future<void> openTaskManager() async {
    try {
      await Process.start('taskmgr.exe', [], runInShell: true);
    } catch (_) {}
  }

  static Future<void> lockPC() async {
    try {
      await Process.run('rundll32.exe', ['user32.dll,LockWorkStation']);
    } catch (_) {}
  }

  static Future<void> sleepPC() async {
    try {
      await Process.run('powershell', [
        '-NoProfile', '-Command',
        r'Add-Type -AssemblyName System.Windows.Forms; [System.Windows.Forms.Application]::SetSuspendState("Suspend", $false, $false)'
      ]);
    } catch (_) {}
  }

  static String getExeName(String path) {
    final file = File(path);
    final name = file.uri.pathSegments.last;
    if (name.isNotEmpty) {
      final withoutExt = name.replaceAll(RegExp(r'\.exe$'), '');
      return withoutExt;
    }
    return 'App';
  }

  static Future<void> _sendSystemKey(int vkCode) async {
    try {
      await Process.run('powershell', [
        '-NoProfile', '-Command',
        r'''
        Add-Type @"
using System;
using System.Runtime.InteropServices;
public class KeySender {
    [DllImport("user32.dll")]
    public static extern void keybd_event(byte bVk, byte bScan, uint dwFlags, IntPtr dwExtraInfo);
    public static void SendKey(byte vk) {
        keybd_event(vk, 0, 0, IntPtr.Zero);
        keybd_event(vk, 0, 0x0002, IntPtr.Zero);
    }
}
"@
        [KeySender]::SendKey($vkCode)
        '''.replaceAll('\$vkCode', '0x${vkCode.toRadixString(16).toUpperCase()}'),
      ]);
    } catch (_) {}
  }

  // VK_VOLUME_UP   = 0xAF (175)
  // VK_VOLUME_DOWN = 0xAE (174)
  // VK_VOLUME_MUTE = 0xAD (173)
  // VK_MEDIA_PLAY_PAUSE = 0xB3 (179)
  // VK_MEDIA_NEXT_TRACK = 0xB0 (176)
  // VK_MEDIA_PREV_TRACK = 0xB1 (177)

  static Future<void> volumeUp() => _sendSystemKey(0xAF);
  static Future<void> volumeDown() => _sendSystemKey(0xAE);
  static Future<void> mute() => _sendSystemKey(0xAD);
  static Future<void> playPause() => _sendSystemKey(0xB3);
  static Future<void> nextTrack() => _sendSystemKey(0xB0);
  static Future<void> previousTrack() => _sendSystemKey(0xB1);
}

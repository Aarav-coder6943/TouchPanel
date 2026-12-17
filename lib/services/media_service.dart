import 'dart:async';
import 'dart:io';

class MediaService {
  static Timer? _pollTimer;
  static Map<String, dynamic> _currentMedia = {
    'title': 'No media playing',
    'artist': '',
    'available': false,
  };

  static final StreamController<Map<String, dynamic>> _controller =
      StreamController<Map<String, dynamic>>.broadcast();

  static Stream<Map<String, dynamic>> get mediaStream => _controller.stream;
  static Map<String, dynamic> get currentMedia => _currentMedia;

  static Future<void> initialize() async {
    await _fetchMediaInfo();
    _pollTimer = Timer.periodic(const Duration(seconds: 3), (_) => _fetchMediaInfo());
  }

  static Future<void> _fetchMediaInfo() async {
    try {
      final result = await Process.run('powershell', [
        '-NoProfile', '-Command',
        r"""
        $sessions = @()
        $mediaProcesses = @('Spotify', 'Chrome', 'Firefox', 'msedge', 'vlc', 'foobar2000', 'AIMP', 'MusicBee', 'iTunes', 'WinAmp')
        foreach ($proc in $mediaProcesses) {
            $found = Get-Process -Name $proc -ErrorAction SilentlyContinue
            if ($found) {
                $titles = $found | Where-Object { $_.MainWindowTitle -ne '' } | Select-Object -ExpandProperty MainWindowTitle
                foreach ($t in $titles) {
                    if ($t -and $t.Length -gt 3) {
                        $sessions += $t
                    }
                }
            }
        }
        $unique = $sessions | Select-Object -Unique | Select-Object -First 3
        if ($unique) {
            $output = $unique -join '|||'
            Write-Output "AVAILABLE|$output"
        } else {
            Write-Output "UNAVAILABLE|No media playing"
        }
        """
      ]);
      final output = result.stdout.toString().trim();
      if (output.startsWith('AVAILABLE|')) {
        final raw = output.substring(10);
        final parts = raw.split('|||');
        final title = parts.first.trim();
        String artist = '';
        if (parts.length > 1) artist = parts[1].trim();
        _currentMedia = {
          'title': title,
          'artist': artist,
          'available': true,
        };
      } else {
        _currentMedia = {
          'title': 'No media playing',
          'artist': '',
          'available': false,
        };
      }
      _controller.add(_currentMedia);
    } catch (_) {
      _controller.add(_currentMedia);
    }
  }

  static Future<void> sendMediaKey(String key) async {
    String vkCode;
    switch (key) {
      case 'play_pause':
        vkCode = '0xB3';
        break;
      case 'next':
        vkCode = '0xB0';
        break;
      case 'previous':
        vkCode = '0xB1';
        break;
      case 'stop':
        vkCode = '0xB2';
        break;
      default:
        return;
    }

    try {
      await Process.run('powershell', [
        '-NoProfile', '-Command',
        '''
        Add-Type @"
using System;
using System.Runtime.InteropServices;
public class MediaKeySender {
    [DllImport("user32.dll")]
    public static extern void keybd_event(byte bVk, byte bScan, uint dwFlags, IntPtr dwExtraInfo);
    public static void SendKey(byte vk) {
        keybd_event(vk, 0, 0x01, IntPtr.Zero);
        keybd_event(vk, 0, 0x01 | 0x02, IntPtr.Zero);
    }
}
"@
        [MediaKeySender]::SendKey($vkCode)
        '''.replaceAll('\$vkCode', vkCode),
      ]);
    } catch (_) {}
  }

  static void dispose() {
    _pollTimer?.cancel();
    _controller.close();
  }
}

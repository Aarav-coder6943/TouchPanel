import 'dart:io';

class DisplayService {
  static Future<List<Map<String, dynamic>>> getConnectedDisplays() async {
    try {
      final result = await Process.run('powershell', [
        '-Command',
        r"""
        Add-Type -AssemblyName System.Windows.Forms
        $screens = [System.Windows.Forms.Screen]::AllScreens
        $screens | ForEach-Object {
          Write-Output "$($_.DeviceName)|$($_.Bounds.Width)|$($_.Bounds.Height)|$($_.Bounds.X)|$($_.Bounds.Y)|$($_.Primary)"
        }
        """
      ]);
      final displays = <Map<String, dynamic>>[];
      final lines = result.stdout.toString().trim().split('\n');
      for (final line in lines) {
        final parts = line.trim().split('|');
        if (parts.length >= 6) {
          displays.add({
            'name': parts[0],
            'width': int.tryParse(parts[1]) ?? 0,
            'height': int.tryParse(parts[2]) ?? 0,
            'x': int.tryParse(parts[3]) ?? 0,
            'y': int.tryParse(parts[4]) ?? 0,
            'primary': parts[5].trim().toLowerCase() == 'true',
          });
        }
      }
      return displays;
    } catch (e) {
      return [];
    }
  }

  static Future<void> moveWindowToDisplay(int displayIndex) async {
    try {
      final displays = await getConnectedDisplays();
      if (displayIndex < displays.length) {
        final display = displays[displayIndex];
        final x = display['x'];
        final y = display['y'];
        await Process.run('powershell', [
          '-Command',
          r"""
          Add-Type @"
          using System;
          using System.Runtime.InteropServices;
          public class Win32 {
            [DllImport("user32.dll")]
            public static extern bool SetWindowPos(IntPtr hWnd, IntPtr hWndInsertAfter, int X, int Y, int cx, int cy, uint uFlags);
            [DllImport("kernel32.dll")]
            public static extern IntPtr GetConsoleWindow();
          }
"@
          """
        ]);
      }
    } catch (_) {}
  }
}

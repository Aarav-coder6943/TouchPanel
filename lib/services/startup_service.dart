import 'dart:io';

class StartupService {
  static Future<void> setLaunchOnStartup(bool enabled) async {
    try {
      final appName = 'TouchPanel';
      final exePath = Platform.resolvedExecutable;
      
      if (enabled) {
        await Process.run('powershell', [
          '-Command',
          r"""
          $regPath = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run'
          $appName = '""" + appName + r"""'
          $exePath = '""" + exePath + r"""'
          New-ItemProperty -Path $regPath -Name $appName -Value "`"$exePath`"" -PropertyType String -Force
          """
        ]);
      } else {
        await Process.run('powershell', [
          '-Command',
          r"""
          $regPath = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run'
          $appName = '""" + appName + r"""'
          Remove-ItemProperty -Path $regPath -Name $appName -ErrorAction SilentlyContinue
          """
        ]);
      }
    } catch (_) {}
  }

  static Future<bool> isLaunchOnStartupEnabled() async {
    try {
      final result = await Process.run('powershell', [
        '-Command',
        r"""
        $regPath = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run'
        $appName = 'TouchPanel'
        $value = Get-ItemProperty -Path $regPath -Name $appName -ErrorAction SilentlyContinue
        if ($value) { Write-Output 'true' } else { Write-Output 'false' }
        """
      ]);
      return result.stdout.toString().trim().toLowerCase() == 'true';
    } catch (e) {
      return false;
    }
  }
}

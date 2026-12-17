import 'dart:async';
import 'dart:io';

class SystemStatsService {
  static Timer? _timer;
  static final StreamController<Map<String, dynamic>> _controller =
      StreamController<Map<String, dynamic>>.broadcast();

  static Stream<Map<String, dynamic>> get statsStream => _controller.stream;

  static void startMonitoring({Duration interval = const Duration(seconds: 2)}) {
    _timer?.cancel();
    _timer = Timer.periodic(interval, (_) => _fetchStats());
    _fetchStats();
  }

  static void stopMonitoring() {
    _timer?.cancel();
    _timer = null;
  }

  static Future<void> _fetchStats() async {
    try {
      final stats = <String, dynamic>{
        'cpu': await _getCpuUsage(),
        'ram': await _getRamUsage(),
        'disk': await _getDiskUsage(),
        'battery': await _getBatteryInfo(),
        'network': await _getNetworkStatus(),
        'gpu': _getGpuUsage(),
      };
      _controller.add(stats);
    } catch (e) {
      _controller.add({'error': e.toString()});
    }
  }

  static Future<Map<String, dynamic>> _getCpuUsage() async {
    try {
      final result = await Process.run('powershell', [
        '-NoProfile', '-Command',
        "Get-Counter '\\Processor(_Total)\\% Processor Time' -SampleInterval 1 -MaxSamples 1 | Select-Object -ExpandProperty CounterSamples | Select-Object -ExpandProperty CookedValue"
      ]);
      final value = double.tryParse(result.stdout.toString().trim()) ?? 0;
      return {'usage': value, 'available': true};
    } catch (e) {
      return {'usage': 0.0, 'available': false};
    }
  }

  static Future<Map<String, dynamic>> _getRamUsage() async {
    try {
      final result = await Process.run('powershell', [
        '-NoProfile', '-Command',
        r"$os = Get-CimInstance Win32_OperatingSystem; " +
        r"$total = [math]::Round($os.TotalVisibleMemorySize/1MB, 2); " +
        r"$free = [math]::Round($os.FreePhysicalMemory/1MB, 2); " +
        r"$used = $total - $free; " +
        r"$pct = [math]::Round(($used/$total)*100, 1); " +
        r'Write-Output "$pct|$used|$total"'
      ]);
      final parts = result.stdout.toString().trim().split('|');
      if (parts.length >= 3) {
        return {
          'usage': double.tryParse(parts[0]) ?? 0,
          'usedGB': double.tryParse(parts[1]) ?? 0,
          'totalGB': double.tryParse(parts[2]) ?? 0,
          'available': true,
        };
      }
      return {'usage': 0.0, 'usedGB': 0.0, 'totalGB': 0.0, 'available': false};
    } catch (e) {
      return {'usage': 0.0, 'usedGB': 0.0, 'totalGB': 0.0, 'available': false};
    }
  }

  static Future<Map<String, dynamic>> _getDiskUsage() async {
    try {
      final result = await Process.run('powershell', [
        '-NoProfile', '-Command',
        r"$drive = Get-CimInstance Win32_LogicalDisk -Filter " + '"DeviceID=\'C:\'"' + "; " +
        r"$total = [math]::Round($drive.Size/1GB, 1); " +
        r"$free = [math]::Round($drive.FreeSpace/1GB, 1); " +
        r"$used = $total - $free; " +
        r"$pct = [math]::Round(($used/$total)*100, 1); " +
        r'Write-Output "$pct|$used|$total"'
      ]);
      final parts = result.stdout.toString().trim().split('|');
      if (parts.length >= 3) {
        return {
          'usage': double.tryParse(parts[0]) ?? 0,
          'usedGB': double.tryParse(parts[1]) ?? 0,
          'totalGB': double.tryParse(parts[2]) ?? 0,
          'available': true,
        };
      }
      return {'usage': 0.0, 'usedGB': 0.0, 'totalGB': 0.0, 'available': false};
    } catch (e) {
      return {'usage': 0.0, 'usedGB': 0.0, 'totalGB': 0.0, 'available': false};
    }
  }

  static Future<Map<String, dynamic>> _getBatteryInfo() async {
    try {
      final result = await Process.run('powershell', [
        '-NoProfile', '-Command',
        r"$batt = Get-CimInstance Win32_Battery -ErrorAction SilentlyContinue; " +
        r"if ($batt) { " +
        r"$pct = $batt.EstimatedChargeRemaining; " +
        r"$charging = $batt.BatteryStatus -ne 2; " +
        r'Write-Output "$pct|$charging" ' +
        r"} else { Write-Output 'N/A|N/A' }"
      ]);
      final output = result.stdout.toString().trim();
      final parts = output.split('|');
      if (parts[0] != 'N/A') {
        return {
          'percentage': int.tryParse(parts[0]) ?? 0,
          'charging': parts.length > 1 && parts[1].trim() == 'True',
          'available': true,
        };
      }
      return {'percentage': 0, 'charging': false, 'available': false};
    } catch (e) {
      return {'percentage': 0, 'charging': false, 'available': false};
    }
  }

  static Future<Map<String, dynamic>> _getNetworkStatus() async {
    try {
      final result = await Process.run('powershell', [
        '-NoProfile', '-Command',
        r"$adapter = Get-NetAdapter | Where-Object { $_.Status -eq 'Up' } | Select-Object -First 1; " +
        r"$ip = (Get-NetIPAddress -AddressFamily IPv4 | Where-Object { $_.InterfaceAlias -eq $adapter.Name } | Select-Object -First 1).IPAddress; " +
        r'Write-Output "$($adapter.Name)|$ip|$($adapter.LinkSpeed)"'
      ]);
      final parts = result.stdout.toString().trim().split('|');
      if (parts.length >= 3) {
        return {
          'name': parts[0],
          'ip': parts[1],
          'speed': parts[2],
          'connected': true,
        };
      }
      return {'name': 'Unknown', 'ip': 'N/A', 'speed': 'N/A', 'connected': false};
    } catch (e) {
      return {'name': 'Unknown', 'ip': 'N/A', 'speed': 'N/A', 'connected': false};
    }
  }

  static Map<String, dynamic> _getGpuUsage() {
    return {'usage': 0.0, 'available': false};
  }

  static void dispose() {
    stopMonitoring();
    _controller.close();
  }
}

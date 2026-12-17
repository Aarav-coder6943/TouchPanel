import 'dart:async';
import 'dart:io';

class NetworkService {
  static Timer? _timer;
  static final StreamController<Map<String, dynamic>> _controller =
      StreamController<Map<String, dynamic>>.broadcast();

  static Stream<Map<String, dynamic>> get networkStream => _controller.stream;

  static void startMonitoring({Duration interval = const Duration(seconds: 5)}) {
    _timer?.cancel();
    _timer = Timer.periodic(interval, (_) => _fetchNetworkInfo());
    _fetchNetworkInfo();
  }

  static void stopMonitoring() {
    _timer?.cancel();
    _timer = null;
  }

  static Future<void> _fetchNetworkInfo() async {
    try {
      final info = <String, dynamic>{
        'connection': await _getConnectionInfo(),
        'ping': await _getPing(),
        'ip': await _getLocalIp(),
      };
      _controller.add(info);
    } catch (e) {
      _controller.add({'error': e.toString()});
    }
  }

  static Future<Map<String, dynamic>> _getConnectionInfo() async {
    try {
      final result = await Process.run('powershell', [
        '-Command',
        r"""
        $adapter = Get-NetAdapter | Where-Object { $_.Status -eq 'Up' } | Select-Object -First 1
        $profile = Get-NetConnectionProfile -ErrorAction SilentlyContinue | Where-Object { $_.InterfaceAlias -eq $adapter.Name }
        Write-Output "$($adapter.Name)|$($adapter.LinkSpeed)|$($profile.IPv4Connectivity)|$($profile.NetCategory)"
        """
      ]);
      final parts = result.stdout.toString().trim().split('|');
      if (parts.length >= 2) {
        return {
          'name': parts[0],
          'speed': parts[1],
          'connected': true,
          'ipv4': parts.length > 2 ? parts[2] : 'Unknown',
          'category': parts.length > 3 ? parts[3] : 'Unknown',
        };
      }
      return {'name': 'Not connected', 'speed': 'N/A', 'connected': false};
    } catch (e) {
      return {'name': 'Not connected', 'speed': 'N/A', 'connected': false};
    }
  }

  static Future<int> _getPing() async {
    try {
      final result = await Process.run('powershell', [
        '-Command',
        r"(Test-Connection -ComputerName 8.8.8.8 -Count 1 -ErrorAction SilentlyContinue).ResponseTime"
      ]);
      final ping = int.tryParse(result.stdout.toString().trim()) ?? -1;
      return ping;
    } catch (e) {
      return -1;
    }
  }

  static Future<String> _getLocalIp() async {
    try {
      final result = await Process.run('powershell', [
        '-Command',
        r"(Get-NetIPAddress -AddressFamily IPv4 | Where-Object { $_.InterfaceAlias -notlike '*Loopback*' -and $_.IPAddress -ne '127.0.0.1' } | Select-Object -First 1).IPAddress"
      ]);
      return result.stdout.toString().trim();
    } catch (e) {
      return 'N/A';
    }
  }

  static void dispose() {
    stopMonitoring();
    _controller.close();
  }
}

import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import '../../app/theme.dart';
import '../../services/network_service.dart';

class NetworkScreen extends StatefulWidget {
  const NetworkScreen({super.key});

  @override
  State<NetworkScreen> createState() => _NetworkScreenState();
}

class _NetworkScreenState extends State<NetworkScreen> {
  Map<String, dynamic> _networkInfo = {};
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    _refreshNetwork();
    _refreshTimer = Timer.periodic(const Duration(seconds: 5), (_) => _refreshNetwork());
  }

  Future<void> _refreshNetwork() async {
    try {
      final connection = await _getConnectionInfo();
      final ping = await _getPing();
      final ip = await _getLocalIp();
      if (mounted) {
        setState(() {
          _networkInfo = {
            'connection': connection,
            'ping': ping,
            'ip': ip,
          };
        });
      }
    } catch (_) {}
  }

  Future<Map<String, dynamic>> _getConnectionInfo() async {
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

  Future<int> _getPing() async {
    try {
      final result = await Process.run('powershell', [
        '-Command',
        r"(Test-Connection -ComputerName 8.8.8.8 -Count 1 -ErrorAction SilentlyContinue).ResponseTime"
      ]);
      return int.tryParse(result.stdout.toString().trim()) ?? -1;
    } catch (e) {
      return -1;
    }
  }

  Future<String> _getLocalIp() async {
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

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final connection = _networkInfo['connection'] as Map<String, dynamic>? ?? {};
    final isConnected = connection['connected'] == true;
    final ping = _networkInfo['ping'] as int? ?? -1;
    final ip = _networkInfo['ip'] as String? ?? 'N/A';

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('NETWORK', style: AppTheme.sectionTitle),
            const SizedBox(height: 16),
            _buildConnectionStatus(isConnected, connection),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _buildInfoCard('Latency', ping >= 0 ? '$ping ms' : '--', Icons.speed)),
                const SizedBox(width: 12),
                Expanded(child: _buildInfoCard('IP Address', ip, Icons.language)),
              ],
            ),
            const SizedBox(height: 12),
            _buildDetailsCard(connection),
          ],
        ),
      ),
    );
  }

  Widget _buildConnectionStatus(bool isConnected, Map<String, dynamic> connection) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isConnected
            ? const Color(0xFF10B981).withValues(alpha: 0.1)
            : const Color(0xFFEF4444).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isConnected
              ? const Color(0xFF10B981).withValues(alpha: 0.3)
              : const Color(0xFFEF4444).withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: isConnected
                  ? const Color(0xFF10B981).withValues(alpha: 0.2)
                  : const Color(0xFFEF4444).withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isConnected ? Icons.wifi : Icons.wifi_off,
              color: isConnected ? const Color(0xFF10B981) : const Color(0xFFEF4444),
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isConnected ? 'CONNECTED' : 'DISCONNECTED',
                  style: TextStyle(
                    color: isConnected ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  connection['name'] ?? 'Unknown',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppTheme.textMuted),
          const SizedBox(height: 10),
          Text(label, style: TextStyle(
            color: AppTheme.textMuted,
            fontSize: 10,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          )),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(
            color: AppTheme.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          )),
        ],
      ),
    );
  }

  Widget _buildDetailsCard(Map<String, dynamic> connection) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Details', style: TextStyle(
            color: AppTheme.textPrimary,
            fontWeight: FontWeight.w600,
          )),
          const SizedBox(height: 12),
          _buildDetailRow('Network', connection['name'] ?? 'Unknown'),
          _buildDetailRow('Speed', connection['speed'] ?? 'Unknown'),
          _buildDetailRow('Type', connection['category'] ?? 'Unknown'),
          _buildDetailRow('IPv4', connection['ipv4'] ?? 'Unknown'),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: AppTheme.textMuted, fontSize: 13)),
          Text(value, style: const TextStyle(color: AppTheme.textPrimary, fontSize: 13)),
        ],
      ),
    );
  }
}

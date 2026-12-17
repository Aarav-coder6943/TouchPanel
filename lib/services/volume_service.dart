import 'dart:async';
import 'dart:io';

class VolumeService {
  static int _currentVolume = 50;
  static bool _isMuted = false;
  static Timer? _pollTimer;
  static Process? _psProcess;
  static final Completer<void> _ready = Completer<void>();

  static final StreamController<Map<String, dynamic>> _controller =
      StreamController<Map<String, dynamic>>.broadcast();

  static Stream<Map<String, dynamic>> get volumeStream => _controller.stream;
  static int get currentVolume => _currentVolume;
  static bool get isMuted => _isMuted;

  static Future<void> initialize() async {
    try {
      _psProcess = await Process.start('powershell', [
        '-NoProfile', '-NoLogo', '-NonInteractive',
      ]);

      _psProcess!.stdout.transform(const SystemEncoding().decoder).listen((data) {
        _handleOutput(data);
      });

      // Give PowerShell a moment then add the type definition
      await _sendCommand(r'''
$code = @"
using System;
using System.Runtime.InteropServices;

[Guid("5CDF2C82-841E-4546-9722-0CF74078229A"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface IAudioEndpointVolume {
    int NotImpl1(); int NotImpl2(); int NotImpl3(); int NotImpl4();
    int SetMasterVolumeLevelScalar(float fLevel, Guid pguidEventContext);
    int GetMasterVolumeLevelScalar(out float pfLevel);
    int SetMasterVolumeLevel(float fLevel, Guid pguidEventContext);
    int GetMasterVolumeLevel(out float pfLevel);
    int SetMute([MarshalAs(UnmanagedType.Bool)] bool pbMute, Guid pguidEventContext);
    int GetMute([MarshalAs(UnmanagedType.Bool)] out bool pbMute);
}

[Guid("D666063F-1587-4E43-81F1-B948E807363F"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface IMMDevice {
    int Activate(ref Guid iid, int dwClsCtx, IntPtr pActivationParams, [MarshalAs(UnmanagedType.IUnknown)] out object ppInterface);
}

[Guid("A95664D2-9614-4F35-A746-DE8DB63617E6"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface IMMDeviceEnumerator {
    int EnumAudioEndpoints(int dataFlow, int dwStateMask, [MarshalAs(UnmanagedType.IUnknown)] out object ppDevices);
    int GetDefaultAudioEndpoint(int dataFlow, int role, [MarshalAs(UnmanagedType.IUnknown)] out object ppEndpoint);
}

[ComImport, Guid("BCDE0395-E52F-467C-8E3D-C4579291692E")]
class MMDeviceEnumerator {}
"@
Add-Type -TypeDefinition $code -ErrorAction SilentlyContinue
''');

      await _sendCommand(r'''
$enumerator = New-Object MMDeviceEnumerator
$device = $null
$enumerator.GetDefaultAudioEndpoint(0, 1, [ref]$device)
$global:_volumeObj = $null
$volumeInterface = [Guid]"5CDF2C82-841E-4546-9722-0CF74078229A"
$device.Activate([ref]$volumeInterface, 1, [IntPtr]::Zero, [ref]$global:_volumeObj)
Write-Output "READY"
''');

      // Poll volume every 3 seconds
      _pollTimer = Timer.periodic(const Duration(seconds: 3), (_) => _getVolume());

      // Wait for READY
      await _ready.future.timeout(const Duration(seconds: 5), onTimeout: () {});
    } catch (_) {
      _ready.complete();
    }
  }

  static Future<void> _sendCommand(String command) async {
    if (_psProcess == null) return;
    _psProcess!.stdin.writeln(command);
    _psProcess!.stdin.writeln('Write-Output "CMD_DONE"');
  }

  static String _buffer = '';
  static bool _waitingForReady = false;

  static void _handleOutput(String data) {
    _buffer += data;
    final lines = _buffer.split('\n');
    _buffer = lines.removeLast();

    for (final line in lines) {
      final trimmed = line.trim();
      if (trimmed == 'CMD_DONE') continue;
      if (trimmed == 'READY') {
        if (!_ready.isCompleted) _ready.complete();
        _waitingForReady = false;
        _getVolume();
        continue;
      }
      if (trimmed.isEmpty) continue;

      // Parse volume output like "67|False"
      if (trimmed.contains('|')) {
        final parts = trimmed.split('|');
        final vol = int.tryParse(parts[0].trim());
        final muted = parts[1].trim().toLowerCase() == 'true';
        if (vol != null) {
          _currentVolume = vol;
          _isMuted = muted;
          _controller.add({'volume': _currentVolume, 'muted': _isMuted});
        }
      }
    }
  }

  static Future<void> _getVolume() async {
    await _sendCommand(r'''
[float]$level = 0
$global:_volumeObj.GetMasterVolumeLevelScalar([ref]$level)
[bool]$mute = $false
$global:_volumeObj.GetMute([ref]$mute)
Write-Output "$([math]::Round($level * 100))|$mute"
''');
  }

  static Future<void> setVolume(int level) async {
    final clamped = level.clamp(0, 100);
    final scalar = (clamped / 100.0).toStringAsFixed(4);
    _currentVolume = clamped;
    _controller.add({'volume': _currentVolume, 'muted': _isMuted});

    await _sendCommand(r'''
$global:_volumeObj.SetMasterVolumeLevelScalar($scalarValue, [Guid]::Empty)
'''.replaceAll(r'$scalarValue', scalar));
  }

  static Future<void> toggleMute() async {
    _isMuted = !_isMuted;
    _controller.add({'volume': _currentVolume, 'muted': _isMuted});

    await _sendCommand(r'''
[bool]$m = $false
$global:_volumeObj.GetMute([ref]$m)
$global:_volumeObj.SetMute(-not $m, [Guid]::Empty)
''');
  }

  static Future<void> volumeUp() async => setVolume(_currentVolume + 5);
  static Future<void> volumeDown() async => setVolume(_currentVolume - 5);

  static void dispose() {
    _pollTimer?.cancel();
    _psProcess?.kill();
    _controller.close();
  }
}

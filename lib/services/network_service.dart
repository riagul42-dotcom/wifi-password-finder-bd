import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:permission_handler/permission_handler.dart';
import 'package:network_info_plus/network_info_plus.dart';

import '../models.dart';

class NetworkSnapshot {
  const NetworkSnapshot({
    this.ssid,
    this.bssid,
    this.ip,
    this.ipv6,
    this.gateway,
    this.subnet,
    this.broadcast,
    this.interfaceIps = const [],
    this.connected = false,
    this.error,
  });

  final String? ssid;
  final String? bssid;
  final String? ip;
  final String? ipv6;
  final String? gateway;
  final String? subnet;
  final String? broadcast;
  final List<String> interfaceIps;
  final bool connected;
  final String? error;
}

class NetworkService {
  NetworkService._();

  static final NetworkInfo _info = NetworkInfo();

  static Future<void> ensureLocationPermission() async {
    final status = await Permission.locationWhenInUse.status;
    if (!status.isGranted) {
      await Permission.locationWhenInUse.request();
    }
  }

  static Future<NetworkSnapshot> currentNetwork() async {
    await ensureLocationPermission();
    final results = await Future.wait<String?>([
      _safe(() => _info.getWifiName()),
      _safe(() => _info.getWifiBSSID()),
      _safe(() => _info.getWifiIP()),
      _safe(() => _info.getWifiIPv6()),
      _safe(() => _info.getWifiGatewayIP()),
      _safe(() => _info.getWifiSubmask()),
      _safe(() => _info.getWifiBroadcast()),
    ]);
    final interfaces = await _interfaceIps();
    final connected = results[2] != null && results[2]!.isNotEmpty;
    return NetworkSnapshot(
      ssid: _clean(results[0]),
      bssid: _clean(results[1]),
      ip: _clean(results[2]),
      ipv6: _clean(results[3]),
      gateway: _clean(results[4]),
      subnet: _clean(results[5]),
      broadcast: _clean(results[6]),
      interfaceIps: interfaces,
      connected: connected,
    );
  }

  static Future<String?> _safe(Future<String?> Function() action) async {
    try {
      return await action().timeout(const Duration(seconds: 4));
    } catch (_) {
      return null;
    }
  }

  static String? _clean(String? value) {
    if (value == null) return null;
    var cleaned = value.trim();
    if (cleaned.startsWith('"') && cleaned.endsWith('"') && cleaned.length > 1) {
      cleaned = cleaned.substring(1, cleaned.length - 1);
    }
    if (cleaned.isEmpty || cleaned.toLowerCase() == '<unknown ssid>') {
      return null;
    }
    return cleaned;
  }

  static Future<List<String>> _interfaceIps() async {
    try {
      final interfaces = await NetworkInterface.list(
        type: InternetAddressType.IPv4,
        includeLinkLocal: false,
      );
      final ips = <String>[];
      for (final interface in interfaces) {
        for (final address in interface.addresses) {
          ips.add('${interface.name}: ${address.address}');
        }
      }
      return ips;
    } catch (_) {
      return [];
    }
  }

  static Future<bool> hasInternet({String host = '1.1.1.1', int port = 443}) async {
    try {
      final socket = await Socket.connect(host, port,
          timeout: const Duration(seconds: 4));
      await socket.close();
      return true;
    } catch (_) {
      return false;
    }
  }

  static Future<double> pingHost({
    String host = '1.1.1.1',
    int port = 443,
    int count = 5,
  }) async {
    final samples = <int>[];
    for (var i = 0; i < count; i++) {
      final sw = Stopwatch()..start();
      Socket? socket;
      try {
        socket = await Socket.connect(host, port,
            timeout: const Duration(seconds: 4));
        sw.stop();
        samples.add(sw.elapsedMilliseconds);
      } catch (_) {
        sw.stop();
      } finally {
        await socket?.close();
      }
    }
    if (samples.isEmpty) return -1;
    final avg = samples.reduce((a, b) => a + b) / samples.length;
    return avg;
  }

  static Future<SpeedResult> runSpeedTest({
    void Function(String phase)? onPhase,
  }) async {
    onPhase?.call('ping');
    var ping = await pingHost(count: 5);
    if (ping < 0) {
      ping = await pingHost(host: '8.8.8.8', port: 53, count: 5);
    }

    onPhase?.call('download');
    final downloadMbps = await _downloadSpeed(bytes: 8 * 1024 * 1024);

    onPhase?.call('upload');
    final uploadMbps = await _uploadSpeed(bytes: 1024 * 1024);

    final quality = _quality(downloadMbps, uploadMbps, ping);
    return SpeedResult(
      timestamp: DateTime.now(),
      pingMs: ping,
      downloadMbps: downloadMbps,
      uploadMbps: uploadMbps,
      quality: quality,
    );
  }

  static String _quality(double down, double up, double ping) {
    if (down <= 0 || up <= 0) return 'Unknown';
    final score = (down >= 50 ? 2 : down >= 10 ? 1 : 0) +
        (up >= 20 ? 2 : up >= 5 ? 1 : 0) +
        (ping >= 0 && ping < 80 ? 1 : 0);
    return switch (score) {
      >= 4 => 'Excellent',
      3 => 'Good',
      2 => 'Fair',
      _ => 'Poor',
    };
  }

  static Future<double> _downloadSpeed({required int bytes}) async {
    final uri = Uri.parse(
        'https://speed.cloudflare.com/__down?bytes=$bytes&appid=wifi_password_finder_bd');
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 10)
      ..userAgent = 'WiFiPasswordFinderBD/1.0';
    try {
      final request = await client.getUrl(uri);
      final response = await request.close();
      if (response.statusCode != 200) {
        throw HttpException('Download failed: ${response.statusCode}');
      }
      final sw = Stopwatch()..start();
      var received = 0;
      await for (final chunk in response) {
        received += chunk.length;
      }
      sw.stop();
      if (received <= 0 || sw.elapsedMilliseconds <= 0) return 0;
      return (received * 8) / sw.elapsedMilliseconds; // Mbps
    } finally {
      client.close(force: true);
    }
  }

  static Future<double> _uploadSpeed({required int bytes}) async {
    final uri = Uri.parse(
        'https://speed.cloudflare.com/__up?bytes=$bytes&appid=wifi_password_finder_bd');
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 10)
      ..userAgent = 'WiFiPasswordFinderBD/1.0';
    try {
      final request = await client.postUrl(uri);
      request.headers.contentType = ContentType.binary;
      request.contentLength = bytes;
      final payload = Uint8List(bytes);
      for (var i = 0; i < payload.length; i += 65536) {
        final end = (i + 65536).clamp(0, payload.length);
        request.add(payload.sublist(i, end));
      }
      final sw = Stopwatch()..start();
      final response = await request.close();
      await response.drain<void>();
      sw.stop();
      if (response.statusCode != 200 || sw.elapsedMilliseconds <= 0) return 0;
      return (bytes * 8) / sw.elapsedMilliseconds; // Mbps
    } finally {
      client.close(force: true);
    }
  }
}

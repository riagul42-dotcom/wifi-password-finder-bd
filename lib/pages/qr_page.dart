import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:gal/gal.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../models.dart';
import '../services/qr_utils.dart';
import '../state/app_state.dart';

class QrPage extends StatefulWidget {
  const QrPage({super.key});

  @override
  State<QrPage> createState() => _QrPageState();
}

class _QrPageState extends State<QrPage> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('WiFi QR Code', 'WiFi QR কোড'))),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: SegmentedButton<int>(
              segments: [
                ButtonSegment(
                  value: 0,
                  label: Text(context.tr('Generate', 'তৈরি')),
                  icon: const Icon(Icons.qr_code_2),
                ),
                ButtonSegment(
                  value: 1,
                  label: Text(context.tr('Scan', 'স্ক্যান')),
                  icon: const Icon(Icons.qr_code_scanner),
                ),
              ],
              selected: {_index},
              onSelectionChanged: (value) =>
                  setState(() => _index = value.first),
            ),
          ),
          Expanded(
            child: _index == 0 ? const _GenerateTab() : const _ScanTab(),
          ),
        ],
      ),
    );
  }
}

class _GenerateTab extends StatefulWidget {
  const _GenerateTab();

  @override
  State<_GenerateTab> createState() => _GenerateTabState();
}

class _GenerateTabState extends State<_GenerateTab> {
  final _ssidController = TextEditingController();
  final _passwordController = TextEditingController();
  final _qrKey = GlobalKey();
  String _security = 'WPA';
  bool _hidden = false;
  bool _includePassword = true;

  @override
  void dispose() {
    _ssidController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String get _payload {
    final password = _includePassword ? _passwordController.text : '';
    return WifiQrUtils.buildPayload(
      ssid: _ssidController.text.trim(),
      password: password,
      security: _security,
      hidden: _hidden,
    );
  }

  @override
  Widget build(BuildContext context) {
    final canGenerate = _ssidController.text.trim().isNotEmpty;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        TextField(
          controller: _ssidController,
          decoration: InputDecoration(
            labelText: context.tr('WiFi Name (SSID)', 'WiFi নাম (SSID)'),
            prefixIcon: const Icon(Icons.wifi),
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _passwordController,
          obscureText: true,
          decoration: InputDecoration(
            labelText: context.tr('Password', 'পাসওয়ার্ড'),
            prefixIcon: const Icon(Icons.lock_outline),
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: _security,
                decoration: InputDecoration(
                  labelText: context.tr('Security', 'সিকিউরিটি'),
                ),
                items: ['WPA', 'WEP', 'nopass']
                    .map(
                      (value) => DropdownMenuItem(value: value, child: Text(value)),
                    )
                    .toList(),
                onChanged: (value) =>
                    setState(() => _security = value ?? 'WPA'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: CheckboxListTile(
                value: _includePassword,
                onChanged: (value) =>
                    setState(() => _includePassword = value ?? true),
                title: Text(
                  context.tr('Include password', 'পাসওয়ার্ড যোগ'),
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ],
        ),
        CheckboxListTile(
          value: _hidden,
          onChanged: (value) => setState(() => _hidden = value ?? false),
          title: Text(context.tr('Hidden network', 'হিডেন নেটওয়ার্ক')),
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
        ),
        const SizedBox(height: 16),
        Center(
          child: RepaintBoundary(
            key: _qrKey,
            child: Container(
              color: Colors.white,
              padding: const EdgeInsets.all(16),
              child: QrImageView(
                data: _payload,
                version: QrVersions.auto,
                size: 240,
                backgroundColor: Colors.white,
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          alignment: WrapAlignment.center,
          children: [
            OutlinedButton.icon(
              onPressed: canGenerate
                  ? () {
                      Clipboard.setData(ClipboardData(text: _payload));
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            context.tr('QR payload copied', 'QR পে-লোড কপি হয়েছে'),
                          ),
                        ),
                      );
                    }
                  : null,
              icon: const Icon(Icons.copy),
              label: Text(context.tr('Copy', 'কপি')),
            ),
            OutlinedButton.icon(
              onPressed: canGenerate
                  ? () {
                      SharePlus.instance.share(
                        ShareParams(
                          text: _payload,
                          subject: context.tr('WiFi QR Code', 'WiFi QR কোড'),
                        ),
                      );
                    }
                  : null,
              icon: const Icon(Icons.share),
              label: Text(context.tr('Share', 'শেয়ার')),
            ),
            FilledButton.icon(
              onPressed: canGenerate ? _saveQrImage : null,
              icon: const Icon(Icons.download),
              label: Text(context.tr('Save', 'সেভ')),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _saveQrImage() async {
    try {
      final boundary = _qrKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;
      if (boundary == null) return;
      final image = await boundary.toImage(pixelRatio: 3);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return;
      final bytes = byteData.buffer.asUint8List();
      final granted = await Gal.requestPermission();
      if (!granted) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                context.tr('Gallery permission denied', 'গ্যালারি পারমিশন পাওয়া যায়নি'),
              ),
            ),
          );
        }
        return;
      }
      await Gal.putImageBytes(bytes, name: 'wifi-qr');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.tr('QR code saved to gallery', 'QR কোড গ্যালারিতে সেভ হয়েছে')),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    }
  }
}

class _ScanTab extends StatefulWidget {
  const _ScanTab();

  @override
  State<_ScanTab> createState() => _ScanTabState();
}

class _ScanTabState extends State<_ScanTab> {
  final MobileScannerController _controller = MobileScannerController();
  bool _handled = false;
  bool _showResult = false;
  WifiQrPayload? _payload;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _controller.start();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_handled || _showResult) return;
    final raw = capture.barcodes
        .map((barcode) => barcode.rawValue)
        .whereType<String>()
        .firstWhere((value) => value.trim().isNotEmpty, orElse: () => '');
    if (raw.isEmpty) return;
    final payload = WifiQrUtils.parsePayload(raw);
    if (payload == null) {
      _handled = true;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.tr('Not a WiFi QR code', 'WiFi QR কোড নয়'),
          ),
        ),
      );
      Future<void>.delayed(const Duration(seconds: 2), () {
        if (mounted) setState(() => _handled = false);
      });
      return;
    }
    setState(() {
      _handled = true;
      _payload = payload;
      _showResult = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        MobileScanner(controller: _controller, onDetect: _onDetect),
        if (_showResult && _payload != null)
          Positioned.fill(
            child: Container(
              color: Colors.black54,
              child: Center(
                child: Card(
                  margin: const EdgeInsets.all(24),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.tr('WiFi QR Detected', 'WiFi QR পাওয়া গেছে'),
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 12),
                        Text('${context.tr('SSID', 'SSID')}: ${_payload!.ssid}'),
                        Text('${context.tr('Security', 'সিকিউরিটি')}: ${_payload!.security}'),
                        if (_payload!.password.isNotEmpty)
                          Text('${context.tr('Password', 'পাসওয়ার্ড')}: ${_payload!.password}'),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            FilledButton.icon(
                              onPressed: _saveToManager,
                              icon: const Icon(Icons.save),
                              label: Text(context.tr('Save', 'সেভ')),
                            ),
                            OutlinedButton.icon(
                              onPressed: () {
                                Clipboard.setData(
                                  ClipboardData(text: _payload!.password),
                                );
                                Navigator.pop(context);
                              },
                              icon: const Icon(Icons.copy),
                              label: Text(context.tr('Copy password', 'পাসওয়ার্ড কপি')),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: Text(context.tr('Close', 'বন্ধ')),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _saveToManager() async {
    final payload = _payload;
    if (payload == null) return;
    await AppState.of(context).addCredential(
      WifiCredential(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        ssid: payload.ssid,
        password: payload.password,
        security: payload.security == 'nopass' ? 'nopass' : payload.security,
        category: 'Scanned',
      ),
    );
    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('Saved to Password Manager', 'পাসওয়ার্ড ম্যানেজারে সেভ হয়েছে')),
        ),
      );
    }
  }
}

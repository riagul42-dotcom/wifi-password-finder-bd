import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wifi_scan/wifi_scan.dart';

import '../services/network_service.dart';
import '../services/qr_utils.dart';
import '../state/app_state.dart';
import 'password_manager_page.dart';
import '../utils/ui.dart';

class WifiScannerPage extends StatefulWidget {
  const WifiScannerPage({super.key, this.initialTab = 0});

  final int initialTab;

  @override
  State<WifiScannerPage> createState() => _WifiScannerPageState();
}

class _WifiScannerPageState extends State<WifiScannerPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  bool _scanning = false;
  String? _scanError;
  List<WiFiAccessPoint> _results = [];
  NetworkSnapshot? _current;
  bool _loadingCurrent = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialTab.clamp(0, 1),
    );
    _refreshCurrent();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _refreshCurrent() async {
    setState(() => _loadingCurrent = true);
    final snapshot = await NetworkService.currentNetwork();
    if (!mounted) return;
    setState(() {
      _current = snapshot;
      _loadingCurrent = false;
    });
  }

  Future<void> _scan() async {
    setState(() {
      _scanning = true;
      _scanError = null;
      _results = [];
    });
    try {
      final can = await WiFiScan.instance.canStartScan(askPermissions: true);
      if (can != CanStartScan.yes) {
        setState(() {
          _scanError = context.tr(
            'Scan unavailable (${can.name}). On iPhone, nearby WiFi scanning is not publicly available.',
            'স্ক্যান অনুপলব্ধ (${can.name})। iPhone-এ আশপাশের WiFi স্ক্যানিং পাবলিক API-তে নেই।',
          );
          _scanning = false;
        });
        return;
      }
      final started = await WiFiScan.instance.startScan();
      if (!started) {
        setState(() {
          _scanError = context.tr('Scan failed to start', 'স্ক্যান শুরু করা যায়নি');
          _scanning = false;
        });
        return;
      }
      await Future<void>.delayed(const Duration(seconds: 3));
      final canGet = await WiFiScan.instance.canGetScannedResults(
        askPermissions: true,
      );
      if (canGet != CanGetScannedResults.yes) {
        setState(() {
          _scanError = context.tr(
            'Cannot read scan results (${canGet.name})',
            'স্ক্যান রেজাল্ট পড়া যায়নি (${canGet.name})',
          );
          _scanning = false;
        });
        return;
      }
      final results = await WiFiScan.instance.getScannedResults();
      if (!mounted) return;
      setState(() {
        _results = List<WiFiAccessPoint>.from(results)
          ..sort((a, b) => b.level.compareTo(a.level));
        _scanning = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _scanError = e.toString();
        _scanning = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('WiFi Networks', 'WiFi নেটওয়ার্ক')),
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: context.tr('Scan', 'স্ক্যান')),
            Tab(text: context.tr('My Networks', 'আমার নেটওয়ার্ক')),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [_buildScanTab(), _buildMyNetworksTab()],
      ),
    );
  }

  Widget _buildScanTab() {
    return RefreshIndicator(
      onRefresh: _scan,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (defaultTargetPlatform == TargetPlatform.iOS)
            Card(
              color: Theme.of(context).colorScheme.errorContainer,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  context.tr(
                    'iPhone does not provide a public API to scan nearby WiFi networks. This app shows your current network and saved passwords instead.',
                    'iPhone-এ আশপাশের WiFi স্ক্যান করার পাবলিক API নেই। এই অ্যাপ বর্তমান নেটওয়ার্ক ও সংরক্ষিত পাসওয়ার্ড দেখায়।',
                  ),
                ),
              ),
            ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _scanning ? null : _scan,
            icon: _scanning
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.refresh),
            label: Text(
              _scanning
                  ? context.tr('Scanning...', 'স্ক্যান হচ্ছে...')
                  : context.tr('Refresh Scanner', 'স্ক্যানার রিফ্রেশ'),
            ),
          ),
          if (_scanError != null) ...[
            const SizedBox(height: 12),
            Card(
              color: Theme.of(context).colorScheme.errorContainer,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(_scanError!),
              ),
            ),
          ],
          const SizedBox(height: 12),
          if (_results.isEmpty && !_scanning)
            EmptyState(
              icon: Icons.wifi_find,
              title: context.tr('No networks found', 'কোনো নেটওয়ার্ক পাওয়া যায়নি'),
              message: context.tr(
                'Tap refresh to scan nearby WiFi networks.',
                'আশপাশের WiFi স্ক্যান করতে রিফ্রেশ চাপুন।',
              ),
            )
          else
            ..._results.map(_AccessPointTile.new),
        ],
      ),
    );
  }

  Widget _buildMyNetworksTab() {
    final state = AppState.of(context);
    final credentials = state.credentials;
    return RefreshIndicator(
      onRefresh: () async {
        await _refreshCurrent();
      },
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SectionCard(
            title: context.tr('Current Network', 'বর্তমান নেটওয়ার্ক'),
            trailing: IconButton(
              onPressed: _refreshCurrent,
              icon: const Icon(Icons.refresh),
            ),
            child: _loadingCurrent
                ? const Center(child: CircularProgressIndicator())
                : _current == null || !_current!.connected
                    ? Text(context.tr(
                        'No WiFi connection detected',
                        'কোনো WiFi সংযোগ পাওয়া যায়নি',
                      ))
                    : Column(
                        children: [
                          InfoTile(
                            icon: Icons.wifi,
                            label: context.tr('SSID', 'SSID'),
                            value: _current!.ssid ?? '-',
                          ),
                          InfoTile(
                            icon: Icons.router,
                            label: context.tr('Gateway', 'গেটওয়ে'),
                            value: _current!.gateway ?? '-',
                          ),
                          InfoTile(
                            icon: Icons.computer,
                            label: context.tr('IP Address', 'IP অ্যাড্রেস'),
                            value: _current!.ip ?? '-',
                          ),
                          InfoTile(
                            icon: Icons.wifi_tethering,
                            label: context.tr('BSSID', 'BSSID'),
                            value: _current!.bssid ?? '-',
                          ),
                        ],
                      ),
          ),
          const SizedBox(height: 16),
          SectionCard(
            title: context.tr('Saved Networks', 'সংরক্ষিত নেটওয়ার্ক'),
            child: credentials.isEmpty
                ? Text(context.tr(
                    'No saved WiFi passwords yet.',
                    'এখনো কোনো WiFi পাসওয়ার্ড সেভ হয়নি।',
                  ))
                : Column(
                    children: credentials
                        .take(8)
                        .map(
                          (item) => ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(Icons.lock_outline),
                            title: Text(item.ssid),
                            subtitle: Text('${item.security} • ${item.category}'),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const PasswordManagerPage(),
                                ),
                              );
                            },
                          ),
                        )
                        .toList(),
                  ),
          ),
        ],
      ),
    );
  }
}

class _AccessPointTile extends StatelessWidget {
  const _AccessPointTile(this.ap);

  final WiFiAccessPoint ap;

  @override
  Widget build(BuildContext context) {
    final security = WifiQrUtils.securityLabel(ap.capabilities);
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Theme.of(context).colorScheme.primaryContainer,
          child: Icon(
            security == 'Open' ? Icons.wifi : Icons.lock,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        title: Text(ap.ssid.isEmpty ? '<hidden>' : ap.ssid),
        subtitle: Text(
          '$security • ${ap.frequency} MHz • ${signalLabel(ap.level)} (${ap.level} dBm)',
        ),
        trailing: const Icon(Icons.info_outline),
        onTap: () => _showDetails(context),
      ),
    );
  }

  void _showDetails(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(ap.ssid.isEmpty ? '<hidden>' : ap.ssid),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _detail(context, 'BSSID', ap.bssid),
            _detail(context, 'Security', WifiQrUtils.securityLabel(ap.capabilities)),
            _detail(context, 'Capabilities', ap.capabilities),
            _detail(context, 'Frequency', '${ap.frequency} MHz'),
            _detail(context, 'Signal', '${ap.level} dBm (${signalLabel(ap.level)})'),
            _detail(context, 'Standard', ap.standard.name),
            _detail(
              context,
              'Channel width',
              ap.channelWidth?.name ?? '-',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.tr('Close', 'বন্ধ')),
          ),
        ],
      ),
    );
  }

  Widget _detail(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodySmall),
          Text(value, style: Theme.of(context).textTheme.bodyLarge),
        ],
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:wifi_scan/wifi_scan.dart';

import '../services/network_service.dart';
import '../state/app_state.dart';
import '../utils/ui.dart';

class NetworkAnalyzerPage extends StatefulWidget {
  const NetworkAnalyzerPage({super.key});

  @override
  State<NetworkAnalyzerPage> createState() => _NetworkAnalyzerPageState();
}

class _NetworkAnalyzerPageState extends State<NetworkAnalyzerPage> {
  NetworkSnapshot? _snapshot;
  bool _loading = false;
  bool? _internet;
  int? _signalDbm;
  String? _error;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final snapshot = await NetworkService.currentNetwork();
      final internet = await NetworkService.hasInternet();
      int? signal;
      try {
        final results = await WiFiScan.instance.getScannedResults();
        final matches = results.where((ap) {
          if (snapshot.bssid != null && ap.bssid == snapshot.bssid) return true;
          return snapshot.ssid != null && ap.ssid == snapshot.ssid;
        });
        signal = matches.isEmpty ? null : matches.first.level;
      } catch (_) {
        signal = null;
      }
      if (!mounted) return;
      setState(() {
        _snapshot = snapshot;
        _internet = internet;
        _signalDbm = signal;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final snapshot = _snapshot;
    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Network Analyzer', 'নেটওয়ার্ক অ্যানালাইজার')),
        actions: [
          IconButton(onPressed: _refresh, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (_error != null)
              Card(
                color: Theme.of(context).colorScheme.errorContainer,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(_error!),
                ),
              ),
            SectionCard(
              title: context.tr('Status', 'স্ট্যাটাস'),
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : Column(
                      children: [
                        InfoTile(
                          icon: Icons.wifi,
                          label: context.tr('WiFi', 'WiFi'),
                          value: snapshot?.connected == true
                              ? snapshot?.ssid ?? context.tr('Connected', 'সংযুক্ত')
                              : context.tr('Disconnected', 'সংযোগ বিচ্ছিন্ন'),
                        ),
                        InfoTile(
                          icon: Icons.language,
                          label: context.tr('Internet', 'ইন্টারনেট'),
                          value: _internet == null
                              ? '-'
                              : _internet!
                                  ? context.tr('Available', 'উপলব্ধ')
                                  : context.tr('Unavailable', 'অনুপলব্ধ'),
                        ),
                        InfoTile(
                          icon: Icons.signal_wifi_4_bar,
                          label: context.tr('Signal', 'সিগন্যাল'),
                          value: _signalDbm == null
                              ? '-'
                              : '${signalLabel(_signalDbm!)} ($_signalDbm dBm)',
                        ),
                        InfoTile(
                          icon: Icons.computer,
                          label: context.tr('IP Address', 'IP অ্যাড্রেস'),
                          value: snapshot?.ip ?? '-',
                        ),
                        InfoTile(
                          icon: Icons.router,
                          label: context.tr('Gateway', 'গেটওয়ে'),
                          value: snapshot?.gateway ?? '-',
                        ),
                        InfoTile(
                          icon: Icons.dns_outlined,
                          label: context.tr('DNS / IPv6', 'DNS / IPv6'),
                          value: snapshot?.ipv6 ?? '-',
                        ),
                      ],
                    ),
            ),
            const SizedBox(height: 16),
            SectionCard(
              title: context.tr('Diagnostics', 'ডায়াগনস্টিক্স'),
              child: Column(
                children: [
                  _check(
                    context,
                    context.tr('WiFi connected', 'WiFi সংযুক্ত'),
                    snapshot?.connected == true,
                  ),
                  _check(
                    context,
                    context.tr('Internet reachable', 'ইন্টারনেট পৌঁছানো যায়'),
                    _internet == true,
                  ),
                  _check(
                    context,
                    context.tr('Gateway detected', 'গেটওয়ে পাওয়া গেছে'),
                    snapshot?.gateway != null && snapshot!.gateway!.isNotEmpty,
                  ),
                  _check(
                    context,
                    context.tr('IP address assigned', 'IP অ্যাড্রেস পাওয়া গেছে'),
                    snapshot?.ip != null && snapshot!.ip!.isNotEmpty,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SectionCard(
              title: context.tr('Troubleshooting', 'ট্রাবলশুটিং'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (snapshot?.connected != true)
                    Text(context.tr(
                      'WiFi is disconnected. Turn WiFi on and reconnect to your network.',
                      'WiFi সংযোগ বিচ্ছিন্ন। WiFi চালু করে নেটওয়ার্কে পুনরায় সংযোগ করুন।',
                    )),
                  if (_internet == false)
                    Text(context.tr(
                      'WiFi is connected but internet is unavailable. Restart the router or check data plan.',
                      'WiFi সংযুক্ত কিন্তু ইন্টারনেট নেই। রাউটার রিস্টার্ট করুন বা ডেটা প্ল্যান দেখুন।',
                    )),
                  if (_signalDbm != null && _signalDbm! < -75)
                    Text(context.tr(
                      'Signal is weak. Move closer to the router or reduce interference.',
                      'সিগন্যাল দুর্বল। রাউটারের কাছে যান বা ব্যাঘাত কমান।',
                    )),
                  if ((snapshot?.connected == true) &&
                      (_internet == true) &&
                      (_signalDbm == null || _signalDbm! >= -75))
                    Text(context.tr(
                      'Network looks healthy. If speed is slow, run a Speed Test or check router channel congestion.',
                      'নেটওয়ার্ক ভালো আছে। স্পিড কম হলে Speed Test চালান বা রাউটার চ্যানেল দেখুন।',
                    )),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _check(BuildContext context, String label, bool ok) {
    return ListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        ok ? Icons.check_circle : Icons.error_outline,
        color: ok ? Colors.green : Theme.of(context).colorScheme.error,
      ),
      title: Text(label),
    );
  }
}

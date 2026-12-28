import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/network_service.dart';
import '../state/app_state.dart';
import '../utils/ui.dart';

class RouterPage extends StatefulWidget {
  const RouterPage({super.key, this.initialTab = 0});

  final int initialTab;

  @override
  State<RouterPage> createState() => _RouterPageState();
}

class _RouterPageState extends State<RouterPage> {
  late final TextEditingController _routerIpController;
  NetworkSnapshot? _snapshot;
  bool _loading = false;
  bool _opening = false;
  bool _routerIpInitialized = false;

  @override
  void initState() {
    super.initState();
    _routerIpController = TextEditingController();
    _refresh();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_routerIpInitialized) {
      _routerIpController.text = AppState.of(context).routerIp;
      _routerIpInitialized = true;
    }
  }

  @override
  void dispose() {
    _routerIpController.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    setState(() => _loading = true);
    final snapshot = await NetworkService.currentNetwork();
    if (!mounted) return;
    setState(() {
      _snapshot = snapshot;
      _loading = false;
    });
  }

  String? get _effectiveRouterIp {
    final manual = _routerIpController.text.trim();
    if (manual.isNotEmpty) return manual;
    return _snapshot?.gateway;
  }

  Future<void> _openAdmin() async {
    final ip = _effectiveRouterIp;
    if (ip == null || ip.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.tr('Router IP not found', 'রাউটার IP পাওয়া যায়নি'),
          ),
        ),
      );
      return;
    }
    setState(() => _opening = true);
    try {
      final uri = Uri.parse('http://$ip');
      final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!ok && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.tr('Could not open router page', 'রাউটার পেজ খোলা যায়নি'),
            ),
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.tr('Invalid router IP', 'রাউটার IP সঠিক নয়'),
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      initialIndex: widget.initialTab.clamp(0, 1),
      child: Builder(
        builder: (context) => Scaffold(
          appBar: AppBar(
            title: Text(context.tr('Router', 'রাউটার')),
            bottom: TabBar(
              tabs: [
                Tab(text: context.tr('Information', 'তথ্য')),
                Tab(text: context.tr('Admin & Guides', 'অ্যাডমিন ও গাইড')),
              ],
            ),
          ),
          body: TabBarView(
            children: [_buildInfoTab(), _buildAdminTab()],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoTab() {
    final snapshot = _snapshot;
    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SectionCard(
            title: context.tr('Network Details', 'নেটওয়ার্ক বিবরণ'),
            trailing: IconButton(
              onPressed: _refresh,
              icon: const Icon(Icons.refresh),
            ),
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : Column(
                    children: [
                      InfoTile(
                        icon: Icons.wifi,
                        label: context.tr('Network Name', 'নেটওয়ার্ক নাম'),
                        value: snapshot?.ssid ?? '-',
                      ),
                      InfoTile(
                        icon: Icons.router,
                        label: context.tr('Gateway', 'গেটওয়ে'),
                        value: snapshot?.gateway ?? '-',
                      ),
                      InfoTile(
                        icon: Icons.computer,
                        label: context.tr('Device IP', 'ডিভাইস IP'),
                        value: snapshot?.ip ?? '-',
                      ),
                      InfoTile(
                        icon: Icons.dns,
                        label: context.tr('Subnet Mask', 'সাবনেট মাস্ক'),
                        value: snapshot?.subnet ?? '-',
                      ),
                      InfoTile(
                        icon: Icons.cell_tower,
                        label: context.tr('BSSID / MAC', 'BSSID / MAC'),
                        value: snapshot?.bssid ?? '-',
                      ),
                      InfoTile(
                        icon: Icons.dns_outlined,
                        label: context.tr('IPv6', 'IPv6'),
                        value: snapshot?.ipv6 ?? '-',
                      ),
                      InfoTile(
                        icon: Icons.network_check,
                        label: context.tr('Status', 'স্ট্যাটাস'),
                        value: snapshot?.connected == true
                            ? context.tr('Connected', 'সংযুক্ত')
                            : context.tr('Disconnected', 'সংযোগ বিচ্ছিন্ন'),
                      ),
                    ],
                  ),
          ),
          const SizedBox(height: 16),
          SectionCard(
            title: context.tr('Router IP', 'রাউটার IP'),
            child: Column(
              children: [
                TextField(
                  controller: _routerIpController,
                  keyboardType: TextInputType.url,
                  decoration: InputDecoration(
                    labelText: context.tr('Manual router IP', 'ম্যানুয়াল রাউটার IP'),
                    hintText: snapshot?.gateway ?? '192.168.1.1',
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.save),
                      onPressed: () {
                        AppState.of(context)
                            .setRouterIp(_routerIpController.text);
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _opening ? null : _openAdmin,
                    icon: _opening
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.open_in_browser),
                    label: Text(context.tr('Open Router Admin', 'রাউটার অ্যাডমিন খুলুন')),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SectionCard(
            title: context.tr('Interface IPs', 'ইন্টারফেস IP'),
            child: snapshot == null || snapshot.interfaceIps.isEmpty
                ? Text(context.tr('No interface data', 'কোনো ইন্টারফেস ডেটা নেই'))
                : Column(
                    children: snapshot.interfaceIps
                        .map(
                          (ip) => ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(Icons.lan_outlined),
                            title: Text(ip),
                          ),
                        )
                        .toList(),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildAdminTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SectionCard(
          title: context.tr('Router Login', 'রাউটার লগইন'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.tr(
                  'Open the router admin page, then sign in with the username and password printed on your router label or set by you.',
                  'রাউটার অ্যাডমিন পেজ খুলুন, তারপর রাউটারের লেবেলে থাকা বা আপনার সেট করা ইউজারনেম/পাসওয়ার্ড দিয়ে লগইন করুন।',
                ),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: _openAdmin,
                icon: const Icon(Icons.login),
                label: Text(context.tr('Open Login Page', 'লগইন পেজ খুলুন')),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _GuideTile(
          title: context.tr('Change WiFi Name', 'WiFi নাম পরিবর্তন'),
          steps: [
            context.tr('Open Router Admin and log in.', 'রাউটার অ্যাডমিন খুলে লগইন করুন।'),
            context.tr('Go to Wireless or WiFi settings.', 'Wireless/WiFi সেটিংসে যান।'),
            context.tr('Edit the SSID field and save.', 'SSID ফিল্ড এডিট করে সেভ করুন।'),
          ],
        ),
        _GuideTile(
          title: context.tr('Change WiFi Password', 'WiFi পাসওয়ার্ড পরিবর্তন'),
          steps: [
            context.tr('Open Router Admin and log in.', 'রাউটার অ্যাডমিন খুলে লগইন করুন।'),
            context.tr('Open Wireless Security settings.', 'Wireless Security সেটিংস খুলুন।'),
            context.tr('Choose WPA2/WPA3 and enter a strong password.', 'WPA2/WPA3 বেছে শক্তিশালী পাসওয়ার্ড দিন।'),
            context.tr('Save and reconnect your devices.', 'সেভ করে ডিভাইসগুলো পুনরায় সংযোগ করুন।'),
          ],
        ),
        _GuideTile(
          title: context.tr('Restart Router', 'রাউটার রিস্টার্ট'),
          steps: [
            context.tr('Unplug the router power for 10 seconds.', 'রাউটার ১০ সেকেন্ড বিদ্যুৎ থেকে খুলে রাখুন।'),
            context.tr('Plug it back in and wait for lights to stabilize.', 'আবার লাগিয়ে লাইট স্থির হতে দিন।'),
          ],
        ),
        _GuideTile(
          title: context.tr('Improve Router Security', 'রাউটার সিকিউরিটি উন্নত'),
          steps: [
            context.tr('Change default admin password.', 'ডিফল্ট অ্যাডমিন পাসওয়ার্ড পরিবর্তন করুন।'),
            context.tr('Use WPA2/WPA3 only; avoid WEP.', 'শুধু WPA2/WPA3 ব্যবহার করুন; WEP এড়িয়ে চলুন।'),
            context.tr('Disable WPS if not needed.', 'প্রয়োজন না হলে WPS বন্ধ করুন।'),
            context.tr('Update router firmware regularly.', 'নিয়মিত রাউটার ফার্মওয়্যার আপডেট করুন।'),
          ],
        ),
        const SizedBox(height: 16),
        SectionCard(
          title: context.tr('Supported Routers', 'সমর্থিত রাউটার'),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: ['TP-Link', 'D-Link', 'Netgear', 'Huawei', 'ZTE', 'Tenda', 'GPON ONT']
                .map(
                  (brand) => Chip(label: Text(brand)),
                )
                .toList(),
          ),
        ),
      ],
    );
  }
}

class _GuideTile extends StatelessWidget {
  const _GuideTile({required this.title, required this.steps});

  final String title;
  final List<String> steps;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        title: Text(title),
        children: steps
            .map(
              (step) => ListTile(
                dense: true,
                leading: CircleAvatar(
                  radius: 12,
                  child: Text('${steps.indexOf(step) + 1}'),
                ),
                title: Text(step),
              ),
            )
            .toList(),
      ),
    );
  }
}

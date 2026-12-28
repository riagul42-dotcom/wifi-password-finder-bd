import 'package:material_ui/material_ui.dart';

import '../state/app_state.dart';
import 'analyzer_page.dart';
import 'dashboard_tools_page.dart';
import 'help_page.dart';
import 'password_manager_page.dart';
import 'qr_page.dart';
import 'router_page.dart';
import 'settings_page.dart';
import 'speed_test_page.dart';
import 'wifi_scanner_page.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppState.of(context);
    final items = <_DashboardItem>[
      _DashboardItem(
        icon: Icons.wifi_find,
        title: context.tr('WiFi Scanner', 'WiFi স্ক্যানার'),
        subtitle: context.tr('Scan nearby networks', 'আশপাশের নেটওয়ার্ক স্ক্যান'),
        page: const WifiScannerPage(),
      ),
      _DashboardItem(
        icon: Icons.wifi,
        title: context.tr('My WiFi Networks', 'আমার WiFi নেটওয়ার্ক'),
        subtitle: context.tr('Current and saved networks', 'বর্তমান ও সংরক্ষিত নেটওয়ার্ক'),
        page: const WifiScannerPage(initialTab: 1),
      ),
      _DashboardItem(
        icon: Icons.password,
        title: context.tr('Password Manager', 'পাসওয়ার্ড ম্যানেজার'),
        subtitle: context.tr('Save and secure WiFi passwords', 'WiFi পাসওয়ার্ড সেভ ও সুরক্ষা'),
        page: const PasswordManagerPage(),
      ),
      _DashboardItem(
        icon: Icons.router,
        title: context.tr('Router Information', 'রাউটার তথ্য'),
        subtitle: context.tr('Gateway, IP, DNS details', 'গেটওয়ে, IP, DNS তথ্য'),
        page: const RouterPage(),
      ),
      _DashboardItem(
        icon: Icons.admin_panel_settings,
        title: context.tr('Router Admin', 'রাউটার অ্যাডমিন'),
        subtitle: context.tr('Open router login & guides', 'রাউটার লগইন ও গাইড'),
        page: const RouterPage(initialTab: 1),
      ),
      _DashboardItem(
        icon: Icons.qr_code_2,
        title: context.tr('WiFi QR Code', 'WiFi QR কোড'),
        subtitle: context.tr('Generate and scan QR codes', 'QR কোড তৈরি ও স্ক্যান'),
        page: const QrPage(),
      ),
      _DashboardItem(
        icon: Icons.speed,
        title: context.tr('Speed Test', 'স্পিড টেস্ট'),
        subtitle: context.tr('Download, upload, ping', 'ডাউনলোড, আপলোড, পিং'),
        page: const SpeedTestPage(),
      ),
      _DashboardItem(
        icon: Icons.analytics,
        title: context.tr('Network Analyzer', 'নেটওয়ার্ক অ্যানালাইজার'),
        subtitle: context.tr('Diagnostics and signal info', 'ডায়াগনস্টিক্স ও সিগন্যাল তথ্য'),
        page: const NetworkAnalyzerPage(),
      ),
      _DashboardItem(
        icon: Icons.key,
        title: context.tr('Password Tools', 'পাসওয়ার্ড টুলস'),
        subtitle: context.tr('Generator and strength checker', 'জেনারেটর ও স্ট্রেংথ চেকার'),
        page: const DashboardToolsPage(),
      ),
      _DashboardItem(
        icon: Icons.history,
        title: context.tr('WiFi History', 'WiFi হিস্ট্রি'),
        subtitle: context.tr('Saved networks and results', 'সংরক্ষিত নেটওয়ার্ক ও রেজাল্ট'),
        page: const PasswordManagerPage(initialTab: 1),
      ),
      _DashboardItem(
        icon: Icons.settings,
        title: context.tr('Settings', 'সেটিংস'),
        subtitle: context.tr('Language, theme, security', 'ভাষা, থিম, সিকিউরিটি'),
        page: const SettingsPage(),
      ),
      _DashboardItem(
        icon: Icons.help_outline,
        title: context.tr('Help & Support', 'সাহায্য ও সাপোর্ট'),
        subtitle: context.tr('Guides and limitations', 'গাইড ও সীমাবদ্ধতা'),
        page: const HelpPage(),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.tr('WiFi Password Finder BD', 'WiFi পাসওয়ার্ড ফাইন্ডার BD')),
            Text(
              context.tr('Your WiFi, Your Network, Your Control.', 'আপনার WiFi, আপনার নেটওয়ার্ক, আপনার নিয়ন্ত্রণ।'),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.white70,
                  ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: context.tr('Toggle language', 'ভাষা পরিবর্তন'),
            onPressed: state.toggleLocale,
            icon: const Icon(Icons.language),
          ),
          IconButton(
            tooltip: context.tr('Toggle theme', 'থিম পরিবর্তন'),
            onPressed: state.cycleThemeMode,
            icon: Icon(
              state.themeMode == ThemeMode.dark
                  ? Icons.dark_mode
                  : state.themeMode == ThemeMode.light
                      ? Icons.light_mode
                      : Icons.brightness_auto,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: Theme.of(context).colorScheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(Icons.shield_outlined,
                      size: 36, color: Theme.of(context).colorScheme.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      context.tr(
                        'Only manage WiFi networks you own or have permission to use. This app cannot reveal other networks\' passwords.',
                        'শুধুমাত্র নিজের বা অনুমোদিত WiFi নেটওয়ার্ক পরিচালনা করুন। এই অ্যাপ অন্য নেটওয়ার্কের পাসওয়ার্ড দেখাতে পারে না।',
                      ),
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: items.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.35,
            ),
            itemBuilder: (context, index) {
              final item = items[index];
              return _DashboardCard(item: item);
            },
          ),
        ],
      ),
    );
  }
}

class _DashboardItem {
  const _DashboardItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.page,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget page;
}

class _DashboardCard extends StatelessWidget {
  const _DashboardCard({required this.item});

  final _DashboardItem item;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => item.page),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(item.icon,
                    color: Theme.of(context).colorScheme.primary),
              ),
              const SizedBox(height: 10),
              Text(
                item.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 4),
              Expanded(
                child: Text(
                  item.subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

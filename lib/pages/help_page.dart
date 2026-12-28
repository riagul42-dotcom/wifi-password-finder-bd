import 'package:material_ui/material_ui.dart';

import '../state/app_state.dart';
import '../utils/ui.dart';

class HelpPage extends StatelessWidget {
  const HelpPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Help & Support', 'সাহায্য ও সাপোর্ট'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SectionCard(
            title: context.tr('What this app can do', 'এই অ্যাপ যা করতে পারে'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _bullet(context, 'Scan WiFi networks on Android (iPhone has platform limits).'),
                _bullet(context, 'Save and manage your own WiFi passwords securely on device.'),
                _bullet(context, 'Generate and scan WiFi QR codes.'),
                _bullet(context, 'View router and network information where the OS allows.'),
                _bullet(context, 'Run speed tests and network diagnostics.'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SectionCard(
            title: context.tr('Limitations', 'সীমাবদ্ধতা'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _bullet(context, 'WiFi scanning cannot reveal passwords.'),
                _bullet(context, 'iOS does not provide nearby WiFi scan or saved password APIs.'),
                _bullet(context, 'Android saved WiFi passwords are restricted by OS version and permissions.'),
                _bullet(context, 'Router admin password cannot be extracted automatically.'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SectionCard(
            title: context.tr('Privacy', 'প্রাইভেসি'),
            child: Text(
              context.tr(
                'Passwords are stored locally using secure storage. This MVP does not upload WiFi credentials or personal network data to a server.',
                'পাসওয়ার্ড সিকিউর স্টোরেজে লোকালি থাকে। এই MVP কোনো সার্ভারে WiFi পাসওয়ার্ড বা ব্যক্তিগত নেটওয়ার্ক ডেটা পাঠায় না।',
              ),
            ),
          ),
          const SizedBox(height: 16),
          SectionCard(
            title: context.tr('Support', 'সাপোর্ট'),
            child: Text(
              context.tr(
                'For bugs or feature requests, open an issue in the project repository. Include your device model, OS version, and steps to reproduce.',
                'বাগ বা ফিচার রিকোয়েস্টের জন্য প্রজেক্ট রিপোজিটরিতে ইস্যু খুলুন। ডিভাইস মডেল, OS ভার্সন ও পুনরুত্পাদনের ধাপ লিখুন।',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bullet(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('•  '),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}

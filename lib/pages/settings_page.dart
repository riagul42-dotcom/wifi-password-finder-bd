import 'package:material_ui/material_ui.dart';

import '../state/app_state.dart';
import '../utils/ui.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppState.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Settings', 'সেটিংস'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SectionCard(
            title: context.tr('Language', 'ভাষা'),
            child: SegmentedButton<String>(
              segments: [
                ButtonSegment(
                  value: 'en',
                  label: const Text('English'),
                  icon: const Icon(Icons.language),
                ),
                ButtonSegment(
                  value: 'bn',
                  label: const Text('বাংলা'),
                  icon: const Icon(Icons.translate),
                ),
              ],
              selected: {state.locale.languageCode},
              onSelectionChanged: (value) =>
                  state.setLocale(Locale(value.first)),
            ),
          ),
          const SizedBox(height: 16),
          SectionCard(
            title: context.tr('Theme', 'থিম'),
            child: SegmentedButton<ThemeMode>(
              segments: [
                ButtonSegment(
                  value: ThemeMode.light,
                  label: Text(context.tr('Light', 'লাইট')),
                  icon: const Icon(Icons.light_mode),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  label: Text(context.tr('Dark', 'ডার্ক')),
                  icon: const Icon(Icons.dark_mode),
                ),
                ButtonSegment(
                  value: ThemeMode.system,
                  label: Text(context.tr('System', 'সিস্টেম')),
                  icon: const Icon(Icons.brightness_auto),
                ),
              ],
              selected: {state.themeMode},
              onSelectionChanged: (value) => state.setThemeMode(value.first),
            ),
          ),
          const SizedBox(height: 16),
          SectionCard(
            title: context.tr('Password Security', 'পাসওয়ার্ড সিকিউরিটি'),
            child: Column(
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.lock_outline),
                  title: Text(context.tr('PIN Lock', 'PIN লক')),
                  subtitle: Text(
                    state.pinEnabled
                        ? context.tr('Enabled', 'সক্রিয়')
                        : context.tr('Disabled', 'নিষ্ক্রিয়'),
                  ),
                  trailing: state.pinEnabled
                      ? TextButton(
                          onPressed: () => _confirmRemovePin(context, state),
                          child: Text(context.tr('Remove', 'রিমুভ')),
                        )
                      : FilledButton(
                          onPressed: () => _showSetPinDialog(context, state),
                          child: Text(context.tr('Set PIN', 'PIN সেট')),
                        ),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.delete_sweep_outlined),
                  title: Text(context.tr('Clear Saved Passwords', 'সংরক্ষিত পাসওয়ার্ড ক্লিয়ার')),
                  subtitle: Text(context.tr(
                    'Remove all locally stored WiFi passwords',
                    'লোকালি সেভ করা সব WiFi পাসওয়ার্ড মুছুন',
                  )),
                  trailing: TextButton(
                    onPressed: () => _confirmClear(context, state),
                    child: Text(context.tr('Clear', 'ক্লিয়ার')),
                  ),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.history_toggle_off),
                  title: Text(context.tr('Clear Speed History', 'স্পিড হিস্ট্রি ক্লিয়ার')),
                  trailing: TextButton(
                    onPressed: state.speedHistory.isEmpty
                        ? null
                        : state.clearSpeedHistory,
                    child: Text(context.tr('Clear', 'ক্লিয়ার')),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SectionCard(
            title: context.tr('About', 'সম্পর্কে'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.tr('WiFi Password Finder BD', 'WiFi পাসওয়ার্ড ফাইন্ডার BD')),
                Text(context.tr('Version 1.0.0', 'সংস্করণ 1.0.0')),
                const SizedBox(height: 8),
                Text(
                  context.tr(
                    'Your WiFi, Your Network, Your Control.',
                    'আপনার WiFi, আপনার নেটওয়ার্ক, আপনার নিয়ন্ত্রণ।',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showSetPinDialog(BuildContext context, AppState state) async {
    final pinController = TextEditingController();
    final confirmController = TextEditingController();
    String? error;
    await showDialog<void>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            title: Text(context.tr('Set PIN', 'PIN সেট')),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: pinController,
                  obscureText: true,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: context.tr('PIN (min 4 digits)', 'PIN (কমপক্ষে ৪ সংখ্যা)'),
                    errorText: error,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: confirmController,
                  obscureText: true,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: context.tr('Confirm PIN', 'PIN নিশ্চিত'),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(context.tr('Cancel', 'বাতিল')),
              ),
              FilledButton(
                onPressed: () async {
                  final pin = pinController.text;
                  if (pin.length < 4) {
                    setDialogState(() => error = context.tr('PIN too short', 'PIN ছোট'));
                    return;
                  }
                  if (pin != confirmController.text) {
                    setDialogState(() => error = context.tr('PINs do not match', 'PIN মিলছে না'));
                    return;
                  }
                  await state.setPin(pin);
                  if (context.mounted) Navigator.pop(context);
                },
                child: Text(context.tr('Save', 'সেভ')),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _confirmRemovePin(BuildContext context, AppState state) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.tr('Remove PIN?', 'PIN রিমুভ করবেন?')),
        content: Text(context.tr(
          'Passwords will no longer require PIN unlock.',
          'পাসওয়ার্ড দেখাতে PIN লাগবে না।',
        )),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.tr('Cancel', 'বাতিল')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.tr('Remove', 'রিমুভ')),
          ),
        ],
      ),
    );
    if (ok == true) await state.removePin();
  }

  Future<void> _confirmClear(BuildContext context, AppState state) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.tr('Clear saved passwords?', 'সংরক্ষিত পাসওয়ার্ড ক্লিয়ার?')),
        content: Text(context.tr(
          'This cannot be undone.',
          'এটি ফেরানো যাবে না।',
        )),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.tr('Cancel', 'বাতিল')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.tr('Clear', 'ক্লিয়ার')),
          ),
        ],
      ),
    );
    if (ok == true) await state.clearCredentials();
  }
}

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models.dart';
import '../services/password_tools.dart';
import '../state/app_state.dart';
import '../utils/ui.dart';

class PasswordManagerPage extends StatefulWidget {
  const PasswordManagerPage({super.key, this.initialTab = 0});

  final int initialTab;

  @override
  State<PasswordManagerPage> createState() => _PasswordManagerPageState();
}

class _PasswordManagerPageState extends State<PasswordManagerPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final _searchController = TextEditingController();
  final Set<String> _visibleIds = {};

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialTab.clamp(0, 1),
    );
    _tabController.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState.of(context);
    if (state.pinEnabled && !state.passwordsUnlocked) {
      return _PinLockPage();
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Password Manager', 'পাসওয়ার্ড ম্যানেজার')),
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: context.tr('Passwords', 'পাসওয়ার্ড')),
            Tab(text: context.tr('History', 'হিস্ট্রি')),
          ],
        ),
        actions: [
          if (state.pinEnabled)
            IconButton(
              tooltip: context.tr('Lock', 'লক'),
              onPressed: state.lockPasswords,
              icon: const Icon(Icons.lock_outline),
            ),
        ],
      ),
      floatingActionButton: _tabController.index == 0
          ? FloatingActionButton.extended(
              onPressed: () => _showCredentialDialog(),
              icon: const Icon(Icons.add),
              label: Text(context.tr('Add', 'যোগ')),
            )
          : null,
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildPasswordsTab(state),
          _buildHistoryTab(state),
        ],
      ),
    );
  }

  Widget _buildPasswordsTab(AppState state) {
    final query = _searchController.text;
    final items = state.searchCredentials(query);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: context.tr('Search WiFi name or category', 'WiFi নাম বা ক্যাটাগরি খুঁজুন'),
              prefixIcon: const Icon(Icons.search),
              suffixIcon: query.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {});
                      },
                    ),
            ),
            onChanged: (_) => setState(() {}),
          ),
        ),
        Expanded(
          child: items.isEmpty
              ? EmptyState(
                  icon: Icons.password,
                  title: context.tr('No saved passwords', 'কোনো পাসওয়ার্ড সেভ নেই'),
                  message: context.tr(
                    'Add your own WiFi password to manage it here.',
                    'নিজের WiFi পাসওয়ার্ড এখানে যোগ করুন।',
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    final visible = _visibleIds.contains(item.id);
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    item.ssid,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium,
                                  ),
                                ),
                                IconButton(
                                  tooltip: visible
                                      ? context.tr('Hide', 'লুকান')
                                      : context.tr('Show', 'দেখান'),
                                  onPressed: () {
                                    setState(() {
                                      if (visible) {
                                        _visibleIds.remove(item.id);
                                      } else {
                                        _visibleIds.add(item.id);
                                      }
                                    });
                                  },
                                  icon: Icon(
                                    visible
                                        ? Icons.visibility_off
                                        : Icons.visibility,
                                  ),
                                ),
                                PopupMenuButton<String>(
                                  onSelected: (value) =>
                                      _onMenuAction(value, item),
                                  itemBuilder: (context) => [
                                    PopupMenuItem(
                                      value: 'copy',
                                      child: Text(context.tr('Copy password', 'পাসওয়ার্ড কপি')),
                                    ),
                                    PopupMenuItem(
                                      value: 'edit',
                                      child: Text(context.tr('Edit', 'এডিট')),
                                    ),
                                    PopupMenuItem(
                                      value: 'delete',
                                      child: Text(context.tr('Delete', 'ডিলিট')),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            Text(
                              '${item.security} • ${item.category}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: 6),
                            SelectableText(
                              visible ? item.password : '•' * item.password.length.clamp(8, 24),
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                            Text(
                              formatDateTime(context, item.updatedAt),
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildHistoryTab(AppState state) {
    final history = state.speedHistory;
    final credentials = [...state.credentials]
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SectionCard(
          title: context.tr('Speed Test History', 'স্পিড টেস্ট হিস্ট্রি'),
          trailing: TextButton(
            onPressed: history.isEmpty ? null : state.clearSpeedHistory,
            child: Text(context.tr('Clear', 'ক্লিয়ার')),
          ),
          child: history.isEmpty
              ? Text(context.tr('No speed tests yet.', 'এখনো কোনো স্পিড টেস্ট নেই।'))
              : Column(
                  children: history
                      .take(10)
                      .map(
                        (item) => ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.speed),
                          title: Text(
                            '${item.downloadMbps.toStringAsFixed(1)} Mbps down / ${item.uploadMbps.toStringAsFixed(1)} Mbps up',
                          ),
                          subtitle: Text(
                            '${item.quality} • ${item.pingMs.toStringAsFixed(0)} ms • ${formatDateTime(context, item.timestamp)}',
                          ),
                        ),
                      )
                      .toList(),
                ),
        ),
        const SizedBox(height: 16),
        SectionCard(
          title: context.tr('Network Change History', 'নেটওয়ার্ক পরিবর্তনের হিস্ট্রি'),
          child: credentials.isEmpty
              ? Text(context.tr('No saved networks.', 'কোনো সংরক্ষিত নেটওয়ার্ক নেই।'))
              : Column(
                  children: credentials
                      .take(15)
                      .map(
                        (item) => ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.wifi),
                          title: Text(item.ssid),
                          subtitle: Text(
                            '${item.security} • updated ${formatDateTime(context, item.updatedAt)}',
                          ),
                        ),
                      )
                      .toList(),
                ),
        ),
      ],
    );
  }

  void _onMenuAction(String action, WifiCredential item) {
    switch (action) {
      case 'copy':
        Clipboard.setData(ClipboardData(text: item.password));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.tr('Password copied', 'পাসওয়ার্ড কপি হয়েছে'))),
        );
      case 'edit':
        _showCredentialDialog(existing: item);
      case 'delete':
        _confirmDelete(item);
    }
  }

  Future<void> _confirmDelete(WifiCredential item) async {
    final state = AppState.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.tr('Delete password?', 'পাসওয়ার্ড ডিলিট করবেন?')),
        content: Text(item.ssid),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.tr('Cancel', 'বাতিল')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.tr('Delete', 'ডিলিট')),
          ),
        ],
      ),
    );
    if (ok == true) {
      await state.deleteCredential(item.id);
    }
  }

  Future<void> _showCredentialDialog({WifiCredential? existing}) async {
    final ssidController =
        TextEditingController(text: existing?.ssid ?? '');
    final passwordController =
        TextEditingController(text: existing?.password ?? '');
    var security = existing?.security ?? 'WPA2';
    var category = existing?.category ?? 'Home';
    var obscure = true;

    await showDialog<void>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(
                existing == null
                    ? context.tr('Add WiFi Password', 'WiFi পাসওয়ার্ড যোগ')
                    : context.tr('Edit WiFi Password', 'WiFi পাসওয়ার্ড এডিট'),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: ssidController,
                      decoration: InputDecoration(
                        labelText: context.tr('WiFi Name (SSID)', 'WiFi নাম (SSID)'),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: passwordController,
                      obscureText: obscure,
                      decoration: InputDecoration(
                        labelText: context.tr('Password', 'পাসওয়ার্ড'),
                        suffixIcon: IconButton(
                          icon: Icon(
                            obscure ? Icons.visibility : Icons.visibility_off,
                          ),
                          onPressed: () =>
                              setDialogState(() => obscure = !obscure),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: security,
                            decoration: InputDecoration(
                              labelText: context.tr('Security', 'সিকিউরিটি'),
                            ),
                            items: ['WPA2', 'WPA', 'WEP', 'nopass']
                                .map(
                                  (value) => DropdownMenuItem(
                                    value: value,
                                    child: Text(value),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) =>
                                setDialogState(() => security = value ?? 'WPA2'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: category,
                            decoration: InputDecoration(
                              labelText: context.tr('Category', 'ক্যাটাগরি'),
                            ),
                            items: ['Home', 'Office', 'Guest', 'Other']
                                .map(
                                  (value) => DropdownMenuItem(
                                    value: value,
                                    child: Text(value),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) =>
                                setDialogState(() => category = value ?? 'Home'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: () {
                          final generated = PasswordTools.generate();
                          passwordController.text = generated;
                          setDialogState(() {});
                        },
                        icon: const Icon(Icons.auto_awesome),
                        label: Text(context.tr('Generate strong password', 'শক্তিশালী পাসওয়ার্ড তৈরি')),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(context.tr('Cancel', 'বাতিল')),
                ),
                FilledButton(
                  onPressed: () async {
                    final ssid = ssidController.text.trim();
                    if (ssid.isEmpty) return;
                    final state = AppState.of(context);
                    if (existing == null) {
                      await state.addCredential(
                        WifiCredential(
                          id: DateTime.now().microsecondsSinceEpoch.toString(),
                          ssid: ssid,
                          password: passwordController.text,
                          security: security,
                          category: category,
                        ),
                      );
                    } else {
                      await state.updateCredential(
                        existing.copyWith(
                          ssid: ssid,
                          password: passwordController.text,
                          security: security,
                          category: category,
                        ),
                      );
                    }
                    if (context.mounted) Navigator.pop(context);
                  },
                  child: Text(context.tr('Save', 'সেভ')),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _PinLockPage extends StatefulWidget {
  @override
  State<_PinLockPage> createState() => _PinLockPageState();
}

class _PinLockPageState extends State<_PinLockPage> {
  final _controller = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Password Manager', 'পাসওয়ার্ড ম্যানেজার'))),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.lock, size: 56, color: Theme.of(context).colorScheme.primary),
                const SizedBox(height: 16),
                Text(
                  context.tr('Enter PIN to view passwords', 'পাসওয়ার্ড দেখতে PIN দিন'),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _controller,
                  obscureText: true,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: context.tr('PIN', 'PIN'),
                    errorText: _error,
                  ),
                  onSubmitted: (_) => _verify(),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _busy ? null : _verify,
                  child: Text(context.tr('Unlock', 'আনলক')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _verify() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final ok = await AppState.of(context).verifyPin(_controller.text);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = ok
          ? null
          : context.tr('Incorrect PIN', 'ভুল PIN');
    });
  }
}

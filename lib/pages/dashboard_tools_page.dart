import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../services/password_tools.dart';
import '../state/app_state.dart';
import '../utils/ui.dart';

class DashboardToolsPage extends StatefulWidget {
  const DashboardToolsPage({super.key});

  @override
  State<DashboardToolsPage> createState() => _DashboardToolsPageState();
}

class _DashboardToolsPageState extends State<DashboardToolsPage> {
  final _checkController = TextEditingController();
  int _length = 16;
  bool _upper = true;
  bool _lower = true;
  bool _digits = true;
  bool _symbols = true;
  String _generated = '';
  PasswordStrength? _strength;

  @override
  void dispose() {
    _checkController.dispose();
    super.dispose();
  }

  void _generate() {
    setState(() {
      _generated = PasswordTools.generate(
        length: _length,
        useUpper: _upper,
        useLower: _lower,
        useDigits: _digits,
        useSymbols: _symbols,
      );
    });
  }

  void _check() {
    setState(() {
      _strength = _checkController.text.isEmpty
          ? null
          : PasswordTools.check(_checkController.text);
    });
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Builder(
        builder: (context) => Scaffold(
          appBar: AppBar(
            title: Text(context.tr('Password Tools', 'পাসওয়ার্ড টুলস')),
            bottom: const TabBar(
              tabs: [
                Tab(icon: Icon(Icons.key), text: 'Generator'),
                Tab(icon: Icon(Icons.fact_check), text: 'Strength'),
              ],
            ),
          ),
          body: TabBarView(
            children: [_buildGenerator(), _buildStrength()],
          ),
        ),
      ),
    );
  }

  Widget _buildGenerator() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SectionCard(
          title: context.tr('Password Generator', 'পাসওয়ার্ড জেনারেটর'),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      context.tr('Length', 'দৈর্ঘ্য'),
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ),
                  Text('$_length'),
                ],
              ),
              Slider(
                value: _length.toDouble(),
                min: 8,
                max: 64,
                divisions: 56,
                label: '$_length',
                onChanged: (value) => setState(() => _length = value.round()),
              ),
              Wrap(
                spacing: 8,
                children: [
                  FilterChip(
                    label: Text(context.tr('Uppercase', 'বড় হাতের')),
                    selected: _upper,
                    onSelected: (v) => setState(() => _upper = v),
                  ),
                  FilterChip(
                    label: Text(context.tr('Lowercase', 'ছোট হাতের')),
                    selected: _lower,
                    onSelected: (v) => setState(() => _lower = v),
                  ),
                  FilterChip(
                    label: Text(context.tr('Numbers', 'সংখ্যা')),
                    selected: _digits,
                    onSelected: (v) => setState(() => _digits = v),
                  ),
                  FilterChip(
                    label: Text(context.tr('Symbols', 'চিহ্ন')),
                    selected: _symbols,
                    onSelected: (v) => setState(() => _symbols = v),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: (_upper || _lower || _digits || _symbols)
                      ? _generate
                      : null,
                  icon: const Icon(Icons.auto_awesome),
                  label: Text(context.tr('Generate', 'তৈরি')),
                ),
              ),
              if (_generated.isNotEmpty) ...[
                const SizedBox(height: 12),
                SelectableText(
                  _generated,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: _generated));
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          context.tr('Password copied', 'পাসওয়ার্ড কপি হয়েছে'),
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.copy),
                  label: Text(context.tr('Copy', 'কপি')),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStrength() {
    final strength = _strength;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SectionCard(
          title: context.tr('Password Strength Checker', 'পাসওয়ার্ড স্ট্রেংথ চেকার'),
          child: Column(
            children: [
              TextField(
                controller: _checkController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: context.tr('Enter password', 'পাসওয়ার্ড দিন'),
                ),
                onChanged: (_) => _check(),
              ),
              const SizedBox(height: 16),
              if (strength == null)
                Text(context.tr('Type a password to check strength', 'স্ট্রেংথ দেখতে পাসওয়ার্ড লিখুন'))
              else ...[
                Row(
                  children: List.generate(
                    4,
                    (index) => Expanded(
                      child: Container(
                        height: 10,
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        decoration: BoxDecoration(
                          color: index < strength.score
                              ? _strengthColor(strength.score)
                              : Theme.of(context).dividerColor,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${context.tr('Strength', 'স্ট্রেংথ')}: ${strength.label}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                if (strength.suggestions.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  ...strength.suggestions.map(
                    (item) => ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.tips_and_updates_outlined),
                      title: Text(item),
                    ),
                  ),
                ],
              ],
            ],
          ),
        ),
      ],
    );
  }

  Color _strengthColor(int score) {
    return switch (score) {
      <= 1 => Colors.red,
      2 => Colors.orange,
      3 => Colors.green,
      _ => Colors.teal,
    };
  }
}

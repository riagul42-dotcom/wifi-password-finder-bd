import 'package:material_ui/material_ui.dart';

import '../models.dart';
import '../services/network_service.dart';
import '../state/app_state.dart';
import '../utils/ui.dart';

class SpeedTestPage extends StatefulWidget {
  const SpeedTestPage({super.key});

  @override
  State<SpeedTestPage> createState() => _SpeedTestPageState();
}

class _SpeedTestPageState extends State<SpeedTestPage> {
  bool _running = false;
  String _phase = '';
  SpeedResult? _result;
  String? _error;

  Future<void> _run() async {
    setState(() {
      _running = true;
      _phase = '';
      _error = null;
      _result = null;
    });
    final state = AppState.of(context);
    try {
      final result = await NetworkService.runSpeedTest(
        onPhase: (phase) {
          if (mounted) setState(() => _phase = phase);
        },
      );
      await state.addSpeedResult(result);
      if (!mounted) return;
      setState(() {
        _result = result;
        _running = false;
        _phase = '';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _running = false;
        _phase = '';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Speed Test', 'স্পিড টেস্ট'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SectionCard(
            title: context.tr('Run Test', 'টেস্ট চালান'),
            child: Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _running ? null : _run,
                    icon: _running
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.speed),
                    label: Text(
                      _running
                          ? context.tr('Testing $_phase...', 'টেস্ট $_phase...')
                          : context.tr('Start Speed Test', 'স্পিড টেস্ট শুরু'),
                    ),
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _error!,
                    style: TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
                ],
              ],
            ),
          ),
          if (_result != null) ...[
            const SizedBox(height: 16),
            SectionCard(
              title: context.tr('Result', 'রেজাল্ট'),
              child: Column(
                children: [
                  InfoTile(
                    icon: Icons.download,
                    label: context.tr('Download', 'ডাউনলোড'),
                    value: '${_result!.downloadMbps.toStringAsFixed(2)} Mbps',
                  ),
                  InfoTile(
                    icon: Icons.upload,
                    label: context.tr('Upload', 'আপলোড'),
                    value: '${_result!.uploadMbps.toStringAsFixed(2)} Mbps',
                  ),
                  InfoTile(
                    icon: Icons.timer,
                    label: context.tr('Ping', 'পিং'),
                    value: '${_result!.pingMs.toStringAsFixed(0)} ms',
                  ),
                  InfoTile(
                    icon: Icons.emoji_events,
                    label: context.tr('Quality', 'কোয়ালিটি'),
                    value: _result!.quality,
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          SectionCard(
            title: context.tr('History', 'হিস্ট্রি'),
            trailing: TextButton(
              onPressed: state.speedHistory.isEmpty
                  ? null
                  : state.clearSpeedHistory,
              child: Text(context.tr('Clear', 'ক্লিয়ার')),
            ),
            child: state.speedHistory.isEmpty
                ? Text(context.tr('No tests yet.', 'এখনো কোনো টেস্ট নেই।'))
                : Column(
                    children: state.speedHistory
                        .take(10)
                        .map(
                          (item) => ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(Icons.history),
                            title: Text(
                              '${item.downloadMbps.toStringAsFixed(1)} / ${item.uploadMbps.toStringAsFixed(1)} Mbps',
                            ),
                            subtitle: Text(
                              '${item.quality} • ${item.pingMs.toStringAsFixed(0)} ms • ${formatDateTime(context, item.timestamp)}',
                            ),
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

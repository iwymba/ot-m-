import 'package:material_ui/material_ui.dart';

import '../data/mock_data.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class ChannelsScreen extends StatefulWidget {
  const ChannelsScreen({super.key});

  @override
  State<ChannelsScreen> createState() => _ChannelsScreenState();
}

class _ChannelsScreenState extends State<ChannelsScreen> {
  final Set<Channel> _syncing = {};
  final Map<Channel, String> _lastSync = {
    for (final c in channelStats) c.channel: c.lastSync,
  };
  final Map<Channel, bool> _enabled = {for (final c in Channel.values) c: true};

  Future<void> _sync(Channel c) async {
    setState(() => _syncing.add(c));
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;
    setState(() {
      _syncing.remove(c);
      _lastSync[c] = 'Just now';
    });
    showToast(context, '${c.label} synced');
  }

  @override
  Widget build(BuildContext context) {
    final revenue = channelStats.fold<int>(0, (a, b) => a + b.revenue);
    final connected = _enabled.values.where((v) => v).length;

    return PageScroll(
      children: [
        PageHeader(
          title: 'Channels',
          subtitle: '$connected of ${Channel.values.length} channels connected',
          trailing: FilledButton.icon(
            onPressed: () {
              for (final c in Channel.values) {
                if (_enabled[c]!) _sync(c);
              }
            },
            icon: const Icon(Icons.sync_rounded, size: 18),
            label: const Text('Sync all'),
          ),
        ),
        GridRows(
          columns: 3,
          spacing: 8,
          children: [
            MiniStat(
              value: '$totalChannelBookings',
              label: 'Bookings this month',
              background: AppColors.surface,
            ),
            MiniStat(
              value: money(revenue),
              label: 'Channel revenue',
              background: AppColors.surface,
            ),
            const MiniStat(
              value: '99.8%',
              label: 'Sync success',
              valueColor: AppColors.accent,
              background: AppColors.surface,
            ),
          ],
        ),
        for (final s in channelStats)
          _ChannelCard(
            stats: s,
            enabled: _enabled[s.channel]!,
            syncing: _syncing.contains(s.channel),
            lastSync: _lastSync[s.channel]!,
            onToggle: (v) => setState(() => _enabled[s.channel] = v),
            onSync: () => _sync(s.channel),
          ),
        OutlinedButton.icon(
          onPressed: () =>
              showToast(context, 'Channel marketplace coming soon'),
          style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
          icon: const Icon(Icons.add_rounded),
          label: const Text('Connect a new channel'),
        ),
      ],
    );
  }
}

class _ChannelCard extends StatelessWidget {
  const _ChannelCard({
    required this.stats,
    required this.enabled,
    required this.syncing,
    required this.lastSync,
    required this.onToggle,
    required this.onSync,
  });

  final ChannelStats stats;
  final bool enabled;
  final bool syncing;
  final String lastSync;
  final ValueChanged<bool> onToggle;
  final VoidCallback onSync;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = stats.channel;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                ChannelLogo(channel: c, size: 40),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(c.label, style: t.titleMedium),
                      Text(
                        stats.commission == 0
                            ? 'Your booking engine · no commission'
                            : '${stats.commission}% commission',
                        style: t.bodySmall,
                      ),
                    ],
                  ),
                ),
                enabled
                    ? const Pill(label: 'Connected', icon: Icons.check_rounded)
                    : const Pill(
                        label: 'Paused',
                        color: AppColors.textMuted,
                        background: AppColors.neutralSoft,
                      ),
              ],
            ),
            const SizedBox(height: 14),
            GridRows(
              columns: 3,
              spacing: 8,
              children: [
                MiniStat(value: '${stats.bookings}', label: 'Bookings'),
                MiniStat(value: money(stats.revenue), label: 'Revenue'),
                MiniStat(value: '${stats.share}%', label: 'Share'),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: stats.share / 100,
                minHeight: 6,
                color: c.color,
                backgroundColor: AppColors.neutralSoft,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  Icons.schedule_rounded,
                  size: 14,
                  color: t.bodySmall?.color,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text('Last sync: $lastSync', style: t.bodySmall),
                ),
                Transform.scale(
                  scale: 0.8,
                  child: Switch(value: enabled, onChanged: onToggle),
                ),
                const SizedBox(width: 4),
                FilledButton(
                  onPressed: enabled && !syncing ? onSync : null,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(96, 36),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                  child: syncing
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.primary,
                          ),
                        )
                      : const Text('Sync now'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

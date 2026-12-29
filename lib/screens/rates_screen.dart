import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../data/mock_data.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class RatesScreen extends StatefulWidget {
  const RatesScreen({super.key});

  @override
  State<RatesScreen> createState() => _RatesScreenState();
}

class _RatesScreenState extends State<RatesScreen> {
  DateTime _weekStart = today;

  /// Manual rate overrides keyed by "roomType|yyyy-mm-dd".
  final Map<String, int> _overrides = {};
  final Set<String> _closed = {};

  // Bulk update form
  RoomType _bulkType = roomTypes.first;
  DateTime _bulkFrom = today;
  DateTime _bulkTo = today.add(const Duration(days: 6));
  final _rateCtrl = TextEditingController(text: '195');
  int _minStay = 1;
  final Set<Channel> _pushTo = Channel.values.toSet();

  String _key(RoomType t, DateTime d) =>
      '${t.name}|${d.year}-${d.month}-${d.day}';

  int _rate(RoomType t, DateTime d) => _overrides[_key(t, d)] ?? rateFor(t, d);

  @override
  void dispose() {
    _rateCtrl.dispose();
    super.dispose();
  }

  Future<void> _editCell(RoomType t, DateTime d) async {
    final ctrl = TextEditingController(text: '${_rate(t, d)}');
    var closed = _closed.contains(_key(t, d));
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text('${t.name} · ${shortDate(d)}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: ctrl,
                autofocus: true,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'Nightly rate',
                  prefixText: r'$ ',
                ),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Stop sell (close this date)'),
                value: closed,
                onChanged: (v) => setLocal(() => closed = v),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    final value = int.tryParse(ctrl.text);
    ctrl.dispose();
    if (result == true && value != null && mounted) {
      setState(() {
        _overrides[_key(t, d)] = value;
        closed ? _closed.add(_key(t, d)) : _closed.remove(_key(t, d));
      });
      showToast(context, 'Rate updated and pushed to channels');
    }
  }

  void _applyBulk() {
    final rate = int.tryParse(_rateCtrl.text);
    if (rate == null || rate <= 0) {
      showToast(context, 'Enter a valid rate');
      return;
    }
    if (_bulkTo.isBefore(_bulkFrom)) {
      showToast(context, 'End date must be after start date');
      return;
    }
    setState(() {
      for (
        var d = _bulkFrom;
        !d.isAfter(_bulkTo);
        d = d.add(const Duration(days: 1))
      ) {
        _overrides[_key(_bulkType, d)] = rate;
      }
    });
    final days = _bulkTo.difference(_bulkFrom).inDays + 1;
    showToast(
      context,
      '${_bulkType.name}: ${money(rate)} for $days days sent to ${_pushTo.length} channels',
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final days = [
      for (var i = 0; i < 7; i++) _weekStart.add(Duration(days: i)),
    ];

    return PageScroll(
      children: [
        PageHeader(
          title: 'Rates & availability',
          subtitle: 'Manage nightly prices and inventory per channel',
        ),
        SectionCard(
          icon: Icons.sell_outlined,
          title: 'Rates and availability',
          subtitle: 'Tap a cell to edit its rate',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  IconButton.outlined(
                    onPressed: () => setState(
                      () => _weekStart = _weekStart.subtract(
                        const Duration(days: 7),
                      ),
                    ),
                    icon: const Icon(Icons.chevron_left_rounded),
                    style: IconButton.styleFrom(
                      side: const BorderSide(color: AppColors.border),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      '${dateRange(days.first, days.last)}, ${days.last.year}',
                      textAlign: TextAlign.center,
                      style: t.titleSmall,
                    ),
                  ),
                  IconButton.outlined(
                    onPressed: () => setState(
                      () =>
                          _weekStart = _weekStart.add(const Duration(days: 7)),
                    ),
                    icon: const Icon(Icons.chevron_right_rounded),
                    style: IconButton.styleFrom(
                      side: const BorderSide(color: AppColors.border),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const SizedBox(width: 120),
                        for (final d in days)
                          SizedBox(
                            width: 64,
                            child: Column(
                              children: [
                                Text(
                                  weekdayNames[d.weekday - 1].substring(0, 3),
                                  style: t.labelSmall,
                                ),
                                Text(
                                  '${d.day}',
                                  style: t.titleSmall?.copyWith(
                                    color: d == today ? AppColors.accent : null,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    for (final rt in roomTypes)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 120,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    rt.name,
                                    style: t.titleSmall,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    'Base ${money(rt.baseRate)}',
                                    style: t.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            for (final d in days)
                              _RateCell(
                                rate: _rate(rt, d),
                                left: freeCountOn(d, type: rt),
                                edited: _overrides.containsKey(_key(rt, d)),
                                closed: _closed.contains(_key(rt, d)),
                                onTap: () => _editCell(rt, d),
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              const Wrap(
                spacing: 14,
                runSpacing: 6,
                children: [
                  LegendDot(color: AppColors.background, label: 'Default rate'),
                  LegendDot(color: AppColors.accentSoft, label: 'Edited'),
                  LegendDot(color: AppColors.dangerSoft, label: 'Closed'),
                ],
              ),
            ],
          ),
        ),
        SectionCard(
          icon: Icons.tune_rounded,
          title: 'Bulk update',
          subtitle: 'Change rates for a date range in one go',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SelectField<RoomType>(
                label: 'Room type',
                value: _bulkType,
                items: roomTypes,
                itemLabel: (r) => r.name,
                onChanged: (r) => setState(() => _bulkType = r),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: DateField(
                      label: 'From',
                      value: _bulkFrom,
                      onChanged: (d) => setState(() => _bulkFrom = d),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DateField(
                      label: 'To',
                      value: _bulkTo,
                      onChanged: (d) => setState(() => _bulkTo = d),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _rateCtrl,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: const InputDecoration(
                        labelText: 'Nightly rate',
                        prefixText: r'$ ',
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SelectField<int>(
                      label: 'Minimum stay',
                      value: _minStay,
                      items: const [1, 2, 3, 5, 7],
                      itemLabel: (n) => '$n night${n == 1 ? '' : 's'}',
                      onChanged: (n) => setState(() => _minStay = n),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text('Push to channels', style: t.titleSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final c in Channel.values)
                    FilterChip(
                      avatar: ChannelLogo(channel: c, size: 18),
                      label: Text(c.label),
                      selected: _pushTo.contains(c),
                      showCheckmark: false,
                      onSelected: (v) => setState(
                        () => v ? _pushTo.add(c) : _pushTo.remove(c),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _pushTo.isEmpty ? null : _applyBulk,
                icon: const Icon(Icons.cloud_upload_outlined, size: 18),
                label: const Text('Update rates'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RateCell extends StatelessWidget {
  const _RateCell({
    required this.rate,
    required this.left,
    required this.edited,
    required this.closed,
    required this.onTap,
  });

  final int rate;
  final int left;
  final bool edited;
  final bool closed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bg = closed
        ? AppColors.dangerSoft
        : edited
        ? AppColors.accentSoft
        : AppColors.background;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onTap,
          child: SizedBox(
            width: 60,
            height: 48,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  closed ? 'Closed' : money(rate),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: closed ? AppColors.danger : AppColors.text,
                  ),
                ),
                Text(
                  '$left left',
                  style: TextStyle(
                    fontSize: 10,
                    color: left == 0 ? AppColors.danger : AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

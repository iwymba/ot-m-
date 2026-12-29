import 'package:material_ui/material_ui.dart';

import '../data/mock_data.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class AvailabilityScreen extends StatefulWidget {
  const AvailabilityScreen({super.key});

  @override
  State<AvailabilityScreen> createState() => _AvailabilityScreenState();
}

class _AvailabilityScreenState extends State<AvailabilityScreen> {
  DateTime _from = today;
  DateTime _to = today.add(const Duration(days: 2));
  RoomType? _type;
  int _guests = 2;
  String _quick = '';

  void _setRange(DateTime from, DateTime to, String quick) => setState(() {
    _from = from;
    _to = to;
    _quick = quick;
  });

  @override
  Widget build(BuildContext context) {
    final nights = _to.difference(_from).inDays.clamp(1, 60);
    final types = roomTypes
        .where((t) => (_type == null || t == _type) && t.sleeps >= _guests)
        .toList();
    final freeByType = {for (final t in types) t: freeRooms(t, _from, _to)};
    final totalFree = freeByType.values.fold<int>(0, (a, b) => a + b.length);
    final totalInScope = types.fold<int>(0, (a, b) => a + b.rooms.length);
    final saturday = today.add(Duration(days: (6 - today.weekday) % 7));

    return PageScroll(
      children: [
        PageHeader(
          title: 'Availability',
          subtitle: 'Find free rooms for any stay',
        ),
        SectionCard(
          icon: Icons.search_rounded,
          title: 'Check availability',
          subtitle: 'Search across all room types',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DateField(
                label: 'Check-in',
                value: _from,
                onChanged: (d) => setState(() {
                  _from = d;
                  if (!_to.isAfter(d)) _to = d.add(const Duration(days: 1));
                  _quick = '';
                }),
              ),
              const SizedBox(height: 10),
              DateField(
                label: 'Check-out',
                value: _to,
                firstDate: _from.add(const Duration(days: 1)),
                onChanged: (d) => setState(() {
                  _to = d;
                  _quick = '';
                }),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: SelectField<RoomType?>(
                      label: 'Room type',
                      value: _type,
                      items: [null, ...roomTypes],
                      itemLabel: (t) => t?.name ?? 'Any room type',
                      onChanged: (t) => setState(() => _type = t),
                    ),
                  ),
                  const SizedBox(width: 10),
                  _GuestStepper(
                    value: _guests,
                    onChanged: (g) => setState(() => _guests = g),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('Tonight'),
                    selected: _quick == 'tonight',
                    onSelected: (_) => _setRange(
                      today,
                      today.add(const Duration(days: 1)),
                      'tonight',
                    ),
                  ),
                  ChoiceChip(
                    label: const Text('This weekend'),
                    selected: _quick == 'weekend',
                    onSelected: (_) => _setRange(
                      saturday.subtract(const Duration(days: 1)),
                      saturday.add(const Duration(days: 1)),
                      'weekend',
                    ),
                  ),
                  ChoiceChip(
                    label: const Text('Next 7 days'),
                    selected: _quick == 'week',
                    onSelected: (_) => _setRange(
                      today,
                      today.add(const Duration(days: 7)),
                      'week',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        _ResultHero(
          from: _from,
          to: _to,
          nights: nights,
          guests: _guests,
          free: totalFree,
          total: totalInScope,
          freeByType: freeByType,
        ),
        Row(
          children: [
            const Icon(
              Icons.info_outline_rounded,
              size: 14,
              color: AppColors.textMuted,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                'A room counts as free only if it is open on every night of the stay. Rates include taxes.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ],
        ),
        for (final t in types)
          _RoomTypeCard(
            type: t,
            free: freeByType[t]!,
            from: _from,
            nights: nights,
          ),
        if (types.isEmpty)
          SectionCard(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                'No room type sleeps $_guests guests.',
                textAlign: TextAlign.center,
              ),
            ),
          ),
        _NightByNight(from: _from, nights: nights, types: types),
      ],
    );
  }
}

class _GuestStepper extends StatelessWidget {
  const _GuestStepper({required this.value, required this.onChanged});
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.remove_rounded, size: 18),
            onPressed: value > 1 ? () => onChanged(value - 1) : null,
          ),
          Row(
            children: [
              const Icon(
                Icons.person_outline_rounded,
                size: 16,
                color: AppColors.textMuted,
              ),
              Text(
                ' $value',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.add_rounded, size: 18),
            onPressed: value < 4 ? () => onChanged(value + 1) : null,
          ),
        ],
      ),
    );
  }
}

class _ResultHero extends StatelessWidget {
  const _ResultHero({
    required this.from,
    required this.to,
    required this.nights,
    required this.guests,
    required this.free,
    required this.total,
    required this.freeByType,
  });

  final DateTime from;
  final DateTime to;
  final int nights;
  final int guests;
  final int free;
  final int total;
  final Map<RoomType, List<String>> freeByType;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          colors: [AppColors.primarySoft, AppColors.primaryDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${dateRange(from, to)} · $nights night${nights == 1 ? '' : 's'} · $guests guest${guests == 1 ? '' : 's'}',
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$free',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 44,
                  height: 1,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    'rooms available\nout of $total matching rooms',
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          GridRows(
            spacing: 8,
            children: [
              for (final e in freeByType.entries)
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Text(
                        '${e.value.length}',
                        style: const TextStyle(
                          color: AppColors.accentBright,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          e.key.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RoomTypeCard extends StatelessWidget {
  const _RoomTypeCard({
    required this.type,
    required this.free,
    required this.from,
    required this.nights,
  });

  final RoomType type;
  final List<String> free;
  final DateTime from;
  final int nights;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final ratio = free.length / type.rooms.length;
    final (fg, bg) = ratio >= 0.5
        ? (AppColors.accent, AppColors.accentSoft)
        : ratio > 0
        ? (AppColors.warning, AppColors.warningSoft)
        : (AppColors.danger, AppColors.dangerSoft);
    final avgRate =
        [
          for (var i = 0; i < nights; i++)
            rateFor(type, from.add(Duration(days: i))),
        ].fold<int>(0, (a, b) => a + b) /
        nights;

    return SectionCard(
      icon: Icons.king_bed_outlined,
      title: type.name,
      subtitle: 'Sleeps ${type.sleeps} · ${type.rooms.length} rooms',
      trailing: Pill(
        label: free.isEmpty ? 'Sold out' : '${free.length} available',
        color: fg,
        background: bg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 5,
              color: fg,
              backgroundColor: AppColors.neutralSoft,
            ),
          ),
          const SizedBox(height: 12),
          GridRows(
            columns: 4,
            spacing: 6,
            children: [
              for (final room in type.rooms)
                _RoomTile(number: room, free: free.contains(room)),
            ],
          ),
          const Divider(height: 24),
          Row(
            children: [
              Text('Avg. nightly rate', style: t.bodySmall),
              const Spacer(),
              Text(
                money(avgRate),
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Text('Stay total', style: t.bodySmall),
              const Spacer(),
              Text(money(avgRate * nights), style: t.titleSmall),
            ],
          ),
        ],
      ),
    );
  }
}

class _RoomTile extends StatelessWidget {
  const _RoomTile({required this.number, required this.free});
  final String number;
  final bool free;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: free ? AppColors.accentSoft : AppColors.neutralSoft,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Text(
            number,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 13,
              color: free ? AppColors.primary : AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 2),
          Icon(
            free
                ? Icons.check_circle_rounded
                : Icons.do_not_disturb_on_outlined,
            size: 13,
            color: free ? AppColors.accent : AppColors.textMuted,
          ),
        ],
      ),
    );
  }
}

class _NightByNight extends StatelessWidget {
  const _NightByNight({
    required this.from,
    required this.nights,
    required this.types,
  });

  final DateTime from;
  final int nights;
  final List<RoomType> types;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final days = [
      for (var i = 0; i < nights.clamp(1, 7); i++) from.add(Duration(days: i)),
    ];

    Widget countCell(int n, int of) {
      final ratio = of == 0 ? 0.0 : n / of;
      final (fg, bg) = ratio >= 0.5
          ? (AppColors.accent, AppColors.accentSoft)
          : ratio > 0
          ? (AppColors.warning, AppColors.warningSoft)
          : (AppColors.danger, AppColors.dangerSoft);
      return Container(
        width: 30,
        height: 26,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          '$n',
          style: TextStyle(
            color: fg,
            fontWeight: FontWeight.w700,
            fontSize: 12,
          ),
        ),
      );
    }

    return SectionCard(
      icon: Icons.nights_stay_outlined,
      title: 'Night by night',
      subtitle: 'Free rooms per night of the stay',
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowHeight: 40,
          dataRowMinHeight: 40,
          dataRowMaxHeight: 44,
          horizontalMargin: 0,
          columnSpacing: 14,
          headingTextStyle: t.labelSmall,
          columns: [
            const DataColumn(label: Text('Room type')),
            for (final d in days) DataColumn(label: Text(shortDate(d))),
          ],
          rows: [
            for (final rt in types)
              DataRow(
                cells: [
                  DataCell(Text(rt.name, style: t.titleSmall)),
                  for (final d in days)
                    DataCell(
                      countCell(freeCountOn(d, type: rt), rt.rooms.length),
                    ),
                ],
              ),
            DataRow(
              cells: [
                DataCell(
                  Text(
                    'All rooms',
                    style: t.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                  ),
                ),
                for (final d in days)
                  DataCell(countCell(freeCountOn(d), totalRooms)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

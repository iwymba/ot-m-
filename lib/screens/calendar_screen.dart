import 'package:material_ui/material_ui.dart';

import '../data/mock_data.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

enum CalendarView { month, week }

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _month = DateTime(today.year, today.month);
  DateTime _selected = today;
  RoomType? _type; // null = all room types
  CalendarView _view = CalendarView.month;

  void _shift(int delta) {
    setState(() {
      if (_view == CalendarView.month) {
        _month = DateTime(_month.year, _month.month + delta);
        _selected = DateTime(_month.year, _month.month, 1);
      } else {
        _selected = _selected.add(Duration(days: 7 * delta));
        _month = DateTime(_selected.year, _selected.month);
      }
    });
  }

  void _goToday() => setState(() {
    _selected = today;
    _month = DateTime(today.year, today.month);
  });

  @override
  Widget build(BuildContext context) {
    final weekStart = _selected.subtract(Duration(days: _selected.weekday - 1));
    final title = _view == CalendarView.month
        ? '${monthNames[_month.month - 1]} ${_month.year}'
        : dateRange(weekStart, weekStart.add(const Duration(days: 6)));

    return PageScroll(
      children: [
        PageHeader(
          title: 'Calendar',
          subtitle: 'Occupancy and bookings across all rooms',
        ),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    IconButton.outlined(
                      onPressed: () => _shift(-1),
                      icon: const Icon(Icons.chevron_left_rounded),
                      style: IconButton.styleFrom(
                        side: const BorderSide(color: AppColors.border),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        title,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    IconButton.outlined(
                      onPressed: () => _shift(1),
                      icon: const Icon(Icons.chevron_right_rounded),
                      style: IconButton.styleFrom(
                        side: const BorderSide(color: AppColors.border),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: SelectField<RoomType?>(
                        value: _type,
                        items: [null, ...roomTypes],
                        itemLabel: (t) => t?.name ?? 'All room types',
                        onChanged: (t) => setState(() => _type = t),
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton(
                      onPressed: _goToday,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 44),
                      ),
                      child: const Text('Today'),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SegmentedButton<CalendarView>(
                  segments: const [
                    ButtonSegment(
                      value: CalendarView.month,
                      icon: Icon(Icons.calendar_view_month_rounded, size: 16),
                      label: Text('Month'),
                    ),
                    ButtonSegment(
                      value: CalendarView.week,
                      icon: Icon(Icons.view_week_outlined, size: 16),
                      label: Text('Week by room'),
                    ),
                  ],
                  selected: {_view},
                  showSelectedIcon: false,
                  style: SegmentedButton.styleFrom(
                    selectedBackgroundColor: AppColors.accentSoft,
                    selectedForegroundColor: AppColors.primary,
                    textStyle: const TextStyle(fontSize: 12),
                    side: const BorderSide(color: AppColors.border),
                    visualDensity: VisualDensity.compact,
                  ),
                  onSelectionChanged: (s) => setState(() => _view = s.first),
                ),
                const SizedBox(height: 14),
                if (_view == CalendarView.month)
                  _MonthGrid(
                    month: _month,
                    selected: _selected,
                    type: _type,
                    onSelect: (d) => setState(() => _selected = d),
                  )
                else
                  _WeekByRoom(
                    weekStart: weekStart,
                    selected: _selected,
                    type: _type,
                    onSelect: (d) => setState(() => _selected = d),
                  ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 14,
                  runSpacing: 6,
                  children: _view == CalendarView.month
                      ? const [
                          LegendDot(
                            color: AppColors.accentSoft,
                            label: 'Plenty free',
                          ),
                          LegendDot(
                            color: AppColors.warningSoft,
                            label: 'Filling up',
                          ),
                          LegendDot(
                            color: AppColors.dangerSoft,
                            label: 'Almost full',
                          ),
                          LegendDot(
                            color: AppColors.primary,
                            label: 'Selected',
                          ),
                        ]
                      : const [
                          LegendDot(
                            color: AppColors.accentSoft,
                            label: 'Available',
                          ),
                          LegendDot(color: Color(0xFFF6C9CB), label: 'Booked'),
                        ],
                ),
              ],
            ),
          ),
        ),
        _DayDetails(day: _selected, type: _type),
      ],
    );
  }
}

Color _levelColor(double freeRatio) {
  if (freeRatio >= 0.5) return AppColors.accentSoft;
  if (freeRatio >= 0.25) return AppColors.warningSoft;
  return AppColors.dangerSoft;
}

class _MonthGrid extends StatelessWidget {
  const _MonthGrid({
    required this.month,
    required this.selected,
    required this.type,
    required this.onSelect,
  });

  final DateTime month;
  final DateTime selected;
  final RoomType? type;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) {
    final first = DateTime(month.year, month.month, 1);
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final leading = first.weekday - 1;
    final cells = ((leading + daysInMonth) / 7).ceil() * 7;
    final total = type?.rooms.length ?? totalRooms;

    return Column(
      children: [
        Row(
          children: [
            for (final d in ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'])
              Expanded(
                child: Text(
                  d,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: cells,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisSpacing: 4,
            crossAxisSpacing: 4,
            childAspectRatio: 0.72,
          ),
          itemBuilder: (context, i) {
            final dayNum = i - leading + 1;
            if (dayNum < 1 || dayNum > daysInMonth) return const SizedBox();
            final day = DateTime(month.year, month.month, dayNum);
            final free = freeCountOn(day, type: type);
            final isSelected = day == dateOnly(selected);
            final isToday = day == today;
            final arrivals = reservations.where((r) => r.checkIn == day).length;

            return Material(
              color: isSelected ? AppColors.primary : _levelColor(free / total),
              borderRadius: BorderRadius.circular(8),
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => onSelect(day),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: isToday && !isSelected
                      ? BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: AppColors.primary,
                            width: 1.5,
                          ),
                        )
                      : null,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$dayNum',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: isSelected ? Colors.white : AppColors.text,
                        ),
                      ),
                      const Spacer(),
                      if (arrivals > 0)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 2),
                          child: Icon(
                            Icons.login_rounded,
                            size: 10,
                            color: isSelected
                                ? AppColors.accentBright
                                : AppColors.info,
                          ),
                        ),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          '$free free',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: isSelected
                                ? Colors.white70
                                : AppColors.textMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

/// Room-by-day timeline for one week (the second calendar frame).
class _WeekByRoom extends StatelessWidget {
  const _WeekByRoom({
    required this.weekStart,
    required this.selected,
    required this.type,
    required this.onSelect,
  });

  final DateTime weekStart;
  final DateTime selected;
  final RoomType? type;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) {
    final days = [for (var i = 0; i < 7; i++) weekStart.add(Duration(days: i))];
    final types = type == null ? roomTypes : [type!];
    final small = Theme.of(context).textTheme.labelSmall;

    Widget dayHeader(DateTime d) {
      final sel = d == dateOnly(selected);
      return Expanded(
        child: InkWell(
          onTap: () => onSelect(d),
          borderRadius: BorderRadius.circular(6),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 4),
            decoration: BoxDecoration(
              color: sel ? AppColors.primary : null,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Column(
              children: [
                Text(
                  weekdayNames[d.weekday - 1].substring(0, 1),
                  style: small?.copyWith(color: sel ? Colors.white70 : null),
                ),
                Text(
                  '${d.day}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: sel ? Colors.white : AppColors.text,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const SizedBox(width: 44),
            for (final d in days) dayHeader(d),
          ],
        ),
        const SizedBox(height: 6),
        for (final t in types) ...[
          Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 4),
            child: Text(t.name, style: Theme.of(context).textTheme.titleSmall),
          ),
          for (final room in t.rooms)
            Padding(
              padding: const EdgeInsets.only(bottom: 3),
              child: Row(
                children: [
                  SizedBox(
                    width: 44,
                    child: Text(
                      room,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  for (final d in days)
                    Expanded(
                      child: Container(
                        height: 20,
                        margin: const EdgeInsets.symmetric(horizontal: 1.5),
                        decoration: BoxDecoration(
                          color: isOccupied(room, d)
                              ? const Color(0xFFF6C9CB)
                              : AppColors.accentSoft,
                          borderRadius: BorderRadius.circular(4),
                          border: d == dateOnly(selected)
                              ? Border.all(color: AppColors.primary)
                              : null,
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ],
    );
  }
}

class _DayDetails extends StatelessWidget {
  const _DayDetails({required this.day, required this.type});

  final DateTime day;
  final RoomType? type;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final types = type == null ? roomTypes : [type!];
    final total = types.fold<int>(0, (a, b) => a + b.rooms.length);
    final free = freeCountOn(day, type: type);
    final revenue = types.fold<int>(
      0,
      (sum, rt) =>
          sum +
          rt.rooms.where((r) => isOccupied(r, day)).length * rateFor(rt, day),
    );
    final bookings = reservations
        .where(
          (r) => r.staysOn(day) && (type == null || r.roomType == type!.name),
        )
        .toList();

    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Selected day', style: t.labelSmall),
          Text(monthDayYear(day), style: t.headlineSmall),
          const SizedBox(height: 12),
          GridRows(
            columns: 3,
            spacing: 8,
            children: [
              MiniStat(
                value: '$free',
                label: 'Available',
                valueColor: AppColors.accent,
                background: AppColors.accentSoft,
              ),
              MiniStat(value: '${total - free}', label: 'Occupied'),
              MiniStat(value: money(revenue), label: 'Room revenue'),
            ],
          ),
          const SizedBox(height: 16),
          Text('Rooms available', style: t.titleSmall),
          const SizedBox(height: 8),
          for (final rt in types) ...[
            Text(rt.name, style: t.bodySmall),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final room in rt.rooms.where((r) => !isOccupied(r, day)))
                  RoomChip(number: room),
              ],
            ),
            const SizedBox(height: 10),
          ],
          const Divider(height: 24),
          Row(
            children: [
              Text('Bookings', style: t.titleSmall),
              const SizedBox(width: 6),
              Pill(
                label: '${bookings.length}',
                color: AppColors.textMuted,
                background: AppColors.neutralSoft,
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (bookings.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text(
                'No bookings on this day',
                textAlign: TextAlign.center,
                style: t.bodySmall,
              ),
            ),
          for (final r in bookings)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ChannelLogo(channel: r.channel, size: 34),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(r.guest, style: t.titleSmall),
                        Text(
                          '${r.roomType} · Room ${r.room} · ${dateRange(r.checkIn, r.checkOut)}',
                          style: t.bodySmall,
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          children: [
                            Pill(
                              label: r.channel.label,
                              color: r.channel.color,
                              background: r.channel.color.withValues(
                                alpha: 0.08,
                              ),
                            ),
                            Pill.status(r.status),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Text(
                    money(r.amount),
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

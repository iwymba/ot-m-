import 'package:material_ui/material_ui.dart';

import '../data/mock_data.dart';
import '../theme/app_theme.dart';
import '../widgets/charts.dart';
import '../widgets/common.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.onNavigate});

  /// Switches the shell to another destination (index into the nav list).
  final ValueChanged<int> onNavigate;

  @override
  Widget build(BuildContext context) {
    return PageScroll(
      children: [
        PageHeader(title: 'Dashboard', subtitle: longDate(today)),
        const _HeroCard(),
        GridRows(children: [for (final k in dashboardKpis) _KpiTile(kpi: k)]),
        const _RevenueAnalyticsCard(),
        const _BookingSourcesCard(),
        _NextArrivalsCard(onViewAll: () => onNavigate(3)),
        const _PaymentStatusCard(),
        _RoomsTodayCard(onViewAll: () => onNavigate(2)),
      ],
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard();

  @override
  Widget build(BuildContext context) {
    final occupied = totalRooms - freeCountOn(today);
    final occupancy = occupied / totalRooms;
    final arrivals = reservations.where((r) => r.checkIn == today).length;
    final departures = reservations.where((r) => r.checkOut == today).length;
    final inHouse = reservations
        .where((r) => r.staysOn(today) && r.status != BookingStatus.cancelled)
        .length;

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
          const Text(
            "Today's revenue across all channels",
            style: TextStyle(color: Colors.white70, fontSize: 12),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Text(
                r'$2,730',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 10),
              Pill(
                label: '+12.4%',
                icon: Icons.arrow_upward_rounded,
                color: AppColors.primaryDark,
                background: AppColors.accentBright,
              ),
            ],
          ),
          const Text(
            r'vs. $2,430 yesterday',
            style: TextStyle(color: Colors.white60, fontSize: 12),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.07),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                RingProgress(value: occupancy, label: 'Occupancy'),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    children: [
                      _HeroStat(
                        icon: Icons.login_rounded,
                        label: 'Check-ins today',
                        value: '$arrivals',
                      ),
                      const SizedBox(height: 8),
                      _HeroStat(
                        icon: Icons.logout_rounded,
                        label: 'Check-outs today',
                        value: '$departures',
                      ),
                      const SizedBox(height: 8),
                      _HeroStat(
                        icon: Icons.king_bed_outlined,
                        label: 'Rooms occupied',
                        value: '$occupied / $totalRooms',
                      ),
                      const SizedBox(height: 8),
                      _HeroStat(
                        icon: Icons.people_outline_rounded,
                        label: 'In-house bookings',
                        value: '$inHouse',
                      ),
                    ],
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

class _HeroStat extends StatelessWidget {
  const _HeroStat({
    required this.icon,
    required this.label,
    required this.value,
  });
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.accentBright),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _KpiTile extends StatelessWidget {
  const _KpiTile({required this.kpi});
  final KpiData kpi;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                IconBadge(icon: kpi.icon, size: 30),
                const Spacer(),
                Text(
                  kpi.delta,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: kpi.positive ? AppColors.accent : AppColors.danger,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                kpi.value,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(height: 2),
            Text(kpi.label, style: t.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _RevenueAnalyticsCard extends StatefulWidget {
  const _RevenueAnalyticsCard();

  @override
  State<_RevenueAnalyticsCard> createState() => _RevenueAnalyticsCardState();
}

class _RevenueAnalyticsCardState extends State<_RevenueAnalyticsCard> {
  String _period = 'Month';

  @override
  Widget build(BuildContext context) {
    final values = revenueSeries[_period]!;
    final total = values.fold<double>(0, (a, b) => a + b);
    return SectionCard(
      icon: Icons.show_chart_rounded,
      title: 'Revenue analytics',
      subtitle: 'Gross revenue from all channels',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SegmentedButton<String>(
            segments: [
              for (final p in revenueSeries.keys)
                ButtonSegment(value: p, label: Text(p)),
            ],
            selected: {_period},
            showSelectedIcon: false,
            style: SegmentedButton.styleFrom(
              selectedBackgroundColor: AppColors.accentSoft,
              selectedForegroundColor: AppColors.primary,
              textStyle: const TextStyle(fontSize: 12),
              side: const BorderSide(color: AppColors.border),
              visualDensity: VisualDensity.compact,
            ),
            onSelectionChanged: (s) => setState(() => _period = s.first),
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                money(total),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 8),
              const Padding(
                padding: EdgeInsets.only(bottom: 3),
                child: Pill(label: '+9.6%', icon: Icons.arrow_upward_rounded),
              ),
            ],
          ),
          const SizedBox(height: 12),
          AreaLineChart(values: values, labels: revenueLabels[_period]!),
        ],
      ),
    );
  }
}

class _BookingSourcesCard extends StatelessWidget {
  const _BookingSourcesCard();

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      icon: Icons.pie_chart_outline_rounded,
      title: 'Where bookings came from',
      subtitle: 'This month, by channel',
      child: Column(
        children: [
          DonutChart(
            values: [for (final c in channelStats) c.bookings.toDouble()],
            colors: [for (final c in channelStats) c.channel.color],
            centerValue: '$totalChannelBookings',
            centerLabel: 'bookings',
            size: 160,
          ),
          const SizedBox(height: 16),
          for (final c in channelStats)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  ChannelLogo(channel: c.channel, size: 26),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          c.channel.label,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: 4),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: c.share / 100,
                            minHeight: 4,
                            color: c.channel.color,
                            backgroundColor: AppColors.neutralSoft,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  SizedBox(
                    width: 52,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '${c.bookings}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                        Text(
                          '${c.share}%',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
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

class _NextArrivalsCard extends StatelessWidget {
  const _NextArrivalsCard({required this.onViewAll});
  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context) {
    final upcoming =
        reservations
            .where(
              (r) =>
                  !r.checkIn.isBefore(today) &&
                  r.status != BookingStatus.cancelled,
            )
            .toList()
          ..sort((a, b) => a.checkIn.compareTo(b.checkIn));

    return SectionCard(
      icon: Icons.flight_land_rounded,
      title: 'Next arrivals',
      subtitle: 'Guests checking in soon',
      child: Column(
        children: [
          for (final r in upcoming.take(4)) ...[
            _ArrivalRow(reservation: r),
            const Divider(height: 20),
          ],
          TextButton(
            onPressed: onViewAll,
            child: const Text('View all reservations'),
          ),
        ],
      ),
    );
  }
}

class _ArrivalRow extends StatelessWidget {
  const _ArrivalRow({required this.reservation});
  final Reservation reservation;

  @override
  Widget build(BuildContext context) {
    final r = reservation;
    final t = Theme.of(context).textTheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GuestAvatar(name: r.guest),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(r.guest, style: t.titleSmall),
              Text(
                '${dateRange(r.checkIn, r.checkOut)} · ${r.nights} nights · ${r.roomType}',
                style: t.bodySmall,
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  ChannelLogo(channel: r.channel, size: 18),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      r.channel.label,
                      style: t.bodySmall,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Pill.status(r.status),
      ],
    );
  }
}

class _PaymentStatusCard extends StatelessWidget {
  const _PaymentStatusCard();

  @override
  Widget build(BuildContext context) {
    final total = paymentBuckets.fold<int>(0, (a, b) => a + b.amount);
    return SectionCard(
      icon: Icons.credit_card_rounded,
      title: 'Payment status',
      subtitle: 'December bookings · ${money(total)} total',
      child: Column(
        children: [
          StackedBar(
            values: [for (final b in paymentBuckets) b.amount.toDouble()],
            colors: [for (final b in paymentBuckets) b.color],
          ),
          const SizedBox(height: 14),
          for (final b in paymentBuckets)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                children: [
                  LegendDot(color: b.color, label: b.label),
                  const Spacer(),
                  Text(
                    money(b.amount),
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                  SizedBox(
                    width: 46,
                    child: Text(
                      '${(b.amount / total * 100).round()}%',
                      textAlign: TextAlign.right,
                      style: Theme.of(context).textTheme.bodySmall,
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

class _RoomsTodayCard extends StatelessWidget {
  const _RoomsTodayCard({required this.onViewAll});
  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return SectionCard(
      icon: Icons.meeting_room_outlined,
      title: 'Rooms available today',
      subtitle: '${freeCountOn(today)} of $totalRooms rooms free tonight',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final type in roomTypes) ...[
            Row(
              children: [
                Expanded(child: Text(type.name, style: t.titleSmall)),
                Text(
                  '${freeCountOn(today, type: type)}/${type.rooms.length} free',
                  style: t.bodySmall,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final room in type.rooms)
                  RoomChip(
                    number: room,
                    state: isOccupied(room, today)
                        ? RoomState.occupied
                        : RoomState.available,
                  ),
              ],
            ),
            const SizedBox(height: 14),
          ],
          const Wrap(
            spacing: 14,
            runSpacing: 6,
            children: [
              LegendDot(color: AppColors.accentSoft, label: 'Available'),
              LegendDot(color: AppColors.neutralSoft, label: 'Occupied'),
            ],
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: onViewAll,
            child: const Text('Check availability'),
          ),
        ],
      ),
    );
  }
}

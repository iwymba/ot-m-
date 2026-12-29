import 'package:material_ui/material_ui.dart';

import '../data/mock_data.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

enum _Sort { checkIn, newest, amount }

class ReservationsScreen extends StatefulWidget {
  const ReservationsScreen({super.key});

  @override
  State<ReservationsScreen> createState() => _ReservationsScreenState();
}

class _ReservationsScreenState extends State<ReservationsScreen> {
  static const _pageSize = 6;

  String _query = '';
  BookingStatus? _status;
  Channel? _channel;
  _Sort _sort = _Sort.checkIn;
  int _page = 0;

  List<Reservation> get _filtered {
    final q = _query.toLowerCase();
    final list = reservations.where((r) {
      if (_status != null && r.status != _status) return false;
      if (_channel != null && r.channel != _channel) return false;
      if (q.isEmpty) return true;
      return r.guest.toLowerCase().contains(q) ||
          r.id.toLowerCase().contains(q) ||
          r.room.contains(q);
    }).toList();
    switch (_sort) {
      case _Sort.checkIn:
        list.sort((a, b) => a.checkIn.compareTo(b.checkIn));
      case _Sort.newest:
        list.sort((a, b) => b.id.compareTo(a.id));
      case _Sort.amount:
        list.sort((a, b) => b.amount.compareTo(a.amount));
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final items = _filtered;
    final pages = (items.length / _pageSize).ceil().clamp(1, 999);
    final page = _page.clamp(0, pages - 1);
    final visible = items.skip(page * _pageSize).take(_pageSize).toList();

    return PageScroll(
      children: [
        PageHeader(
          title: 'Reservations',
          subtitle: 'Bookings from every connected channel',
        ),
        SectionCard(
          icon: Icons.book_online_outlined,
          title: 'All reservations',
          subtitle: '${items.length} of ${reservations.length} bookings',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                decoration: const InputDecoration(
                  hintText: 'Search guest, booking ID or room',
                  prefixIcon: Icon(Icons.search_rounded, size: 20),
                ),
                onChanged: (v) => setState(() {
                  _query = v;
                  _page = 0;
                }),
              ),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _MenuChip<BookingStatus?>(
                      label: _status?.label ?? 'All statuses',
                      active: _status != null,
                      options: [null, ...BookingStatus.values],
                      optionLabel: (s) => s?.label ?? 'All statuses',
                      onSelected: (s) => setState(() {
                        _status = s;
                        _page = 0;
                      }),
                    ),
                    const SizedBox(width: 8),
                    _MenuChip<Channel?>(
                      label: _channel?.label ?? 'All channels',
                      active: _channel != null,
                      options: [null, ...Channel.values],
                      optionLabel: (c) => c?.label ?? 'All channels',
                      onSelected: (c) => setState(() {
                        _channel = c;
                        _page = 0;
                      }),
                    ),
                    const SizedBox(width: 8),
                    _MenuChip<_Sort>(
                      label: switch (_sort) {
                        _Sort.checkIn => 'Sort: Check-in',
                        _Sort.newest => 'Sort: Newest',
                        _Sort.amount => 'Sort: Amount',
                      },
                      icon: Icons.swap_vert_rounded,
                      options: _Sort.values,
                      optionLabel: (s) => switch (s) {
                        _Sort.checkIn => 'Check-in date',
                        _Sort.newest => 'Newest first',
                        _Sort.amount => 'Highest amount',
                      },
                      onSelected: (s) => setState(() => _sort = s),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              if (visible.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 32),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.search_off_rounded,
                        size: 36,
                        color: AppColors.textMuted,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'No reservations match these filters',
                        style: t.bodySmall,
                      ),
                    ],
                  ),
                ),
              for (final r in visible) ...[
                _ReservationTile(
                  reservation: r,
                  onTap: () => _showDetails(context, r),
                ),
                const Divider(height: 1),
              ],
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(
                    items.isEmpty
                        ? '0 results'
                        : '${page * _pageSize + 1}–${page * _pageSize + visible.length} of ${items.length}',
                    style: t.bodySmall,
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: 'Previous page',
                    onPressed: page > 0
                        ? () => setState(() => _page = page - 1)
                        : null,
                    icon: const Icon(Icons.chevron_left_rounded),
                  ),
                  Text('${page + 1} / $pages', style: t.titleSmall),
                  IconButton(
                    tooltip: 'Next page',
                    onPressed: page < pages - 1
                        ? () => setState(() => _page = page + 1)
                        : null,
                    icon: const Icon(Icons.chevron_right_rounded),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showDetails(BuildContext context, Reservation r) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      builder: (ctx) => _ReservationDetails(reservation: r),
    );
  }
}

class _MenuChip<T> extends StatelessWidget {
  const _MenuChip({
    required this.label,
    required this.options,
    required this.optionLabel,
    required this.onSelected,
    this.active = false,
    this.icon = Icons.keyboard_arrow_down_rounded,
  });

  final String label;
  final List<T> options;
  final String Function(T) optionLabel;
  final ValueChanged<T> onSelected;
  final bool active;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<int>(
      tooltip: '',
      position: PopupMenuPosition.under,
      onSelected: (i) => onSelected(options[i]),
      itemBuilder: (_) => [
        for (var i = 0; i < options.length; i++)
          PopupMenuItem(value: i, child: Text(optionLabel(options[i]))),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: active ? AppColors.accentSoft : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: active ? AppColors.accent : AppColors.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: active ? AppColors.primary : AppColors.text,
              ),
            ),
            const SizedBox(width: 4),
            Icon(icon, size: 16, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}

class _ReservationTile extends StatelessWidget {
  const _ReservationTile({required this.reservation, required this.onTap});

  final Reservation reservation;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final r = reservation;
    final t = Theme.of(context).textTheme;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GuestAvatar(name: r.guest, size: 40),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(r.guest, style: t.titleSmall),
                  const SizedBox(height: 2),
                  Text(
                    '${dateRange(r.checkIn, r.checkOut)} · ${r.nights} night${r.nights == 1 ? '' : 's'}',
                    style: t.bodySmall,
                  ),
                  Text('${r.roomType} · Room ${r.room}', style: t.bodySmall),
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
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  money(r.amount),
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
                Text(
                  r.payment.label,
                  style: TextStyle(fontSize: 11, color: r.payment.color),
                ),
                const SizedBox(height: 8),
                Pill.status(r.status),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ReservationDetails extends StatelessWidget {
  const _ReservationDetails({required this.reservation});
  final Reservation reservation;

  @override
  Widget build(BuildContext context) {
    final r = reservation;
    final t = Theme.of(context).textTheme;

    Widget row(String label, String value) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(child: Text(label, style: t.bodySmall)),
          Text(value, style: t.titleSmall),
        ],
      ),
    );

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                GuestAvatar(name: r.guest, size: 48),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(r.guest, style: t.titleMedium),
                      Text('Booking ${r.id}', style: t.bodySmall),
                    ],
                  ),
                ),
                Pill.status(r.status),
              ],
            ),
            const SizedBox(height: 16),
            row('Channel', r.channel.label),
            row('Room', '${r.roomType} · ${r.room}'),
            row('Check-in', longDate(r.checkIn)),
            row('Check-out', longDate(r.checkOut)),
            row('Guests', '${r.guests}'),
            if (r.email.isNotEmpty) row('Email', r.email),
            if (r.phone.isNotEmpty) row('Phone', r.phone),
            const Divider(height: 24),
            row('Payment', r.payment.label),
            Row(
              children: [
                Expanded(child: Text('Total', style: t.titleMedium)),
                Text(
                  money(r.amount),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 44),
                    ),
                    child: const Text('Close'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    onPressed: () {
                      showToast(context, '${r.guest} checked in');
                      Navigator.pop(context);
                    },
                    child: const Text('Check in'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

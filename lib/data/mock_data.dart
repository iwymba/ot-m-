import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Front-end only: all data below is static sample data so the UI can be
/// shown without a backend. Replace with API calls later.

/// The "current" day used throughout the app, matching the design.
final DateTime today = DateTime(2026, 12, 1);

const propertyName = 'Emerald Bay Resort';
const propertyLocation = 'Bali, Indonesia';

// ---------------------------------------------------------------------------
// Channels
// ---------------------------------------------------------------------------

enum Channel { booking, airbnb, expedia, agoda, direct }

extension ChannelInfo on Channel {
  String get label => switch (this) {
    Channel.booking => 'Booking.com',
    Channel.airbnb => 'Airbnb',
    Channel.expedia => 'Expedia',
    Channel.agoda => 'Agoda',
    Channel.direct => 'Direct',
  };

  Color get color => switch (this) {
    Channel.booking => const Color(0xFF003B95),
    Channel.airbnb => const Color(0xFFFF385C),
    Channel.expedia => const Color(0xFF191E3B),
    Channel.agoda => const Color(0xFF7B3FE4),
    Channel.direct => AppColors.accent,
  };

  Color get markColor => switch (this) {
    Channel.expedia => const Color(0xFFFFC72C),
    _ => Colors.white,
  };

  String get mark => switch (this) {
    Channel.booking => 'B',
    Channel.airbnb => 'A',
    Channel.expedia => 'E',
    Channel.agoda => 'a',
    Channel.direct => 'D',
  };
}

class ChannelStats {
  const ChannelStats({
    required this.channel,
    required this.bookings,
    required this.revenue,
    required this.share,
    required this.commission,
    required this.lastSync,
  });

  final Channel channel;
  final int bookings;
  final int revenue;
  final int share; // percent of all bookings
  final int commission; // percent
  final String lastSync;
}

const channelStats = [
  ChannelStats(
    channel: Channel.booking,
    bookings: 84,
    revenue: 39650,
    share: 37,
    commission: 15,
    lastSync: '2 min ago',
  ),
  ChannelStats(
    channel: Channel.airbnb,
    bookings: 64,
    revenue: 28410,
    share: 28,
    commission: 14,
    lastSync: '4 min ago',
  ),
  ChannelStats(
    channel: Channel.expedia,
    bookings: 41,
    revenue: 18320,
    share: 18,
    commission: 18,
    lastSync: '6 min ago',
  ),
  ChannelStats(
    channel: Channel.agoda,
    bookings: 22,
    revenue: 9870,
    share: 10,
    commission: 15,
    lastSync: '9 min ago',
  ),
  ChannelStats(
    channel: Channel.direct,
    bookings: 16,
    revenue: 7930,
    share: 7,
    commission: 0,
    lastSync: 'Live',
  ),
];

int get totalChannelBookings =>
    channelStats.fold(0, (sum, c) => sum + c.bookings);

// ---------------------------------------------------------------------------
// Rooms
// ---------------------------------------------------------------------------

class RoomType {
  const RoomType({
    required this.name,
    required this.rooms,
    required this.baseRate,
    required this.sleeps,
  });

  final String name;
  final List<String> rooms;
  final int baseRate;
  final int sleeps;
}

const roomTypes = [
  RoomType(
    name: 'Deluxe Double',
    rooms: ['101', '102', '103', '104', '105', '106', '107', '108'],
    baseRate: 180,
    sleeps: 2,
  ),
  RoomType(
    name: 'Superior Twin',
    rooms: [
      '201',
      '202',
      '203',
      '204',
      '205',
      '206',
      '207',
      '208',
      '209',
      '210',
    ],
    baseRate: 150,
    sleeps: 2,
  ),
  RoomType(
    name: 'Ocean View Suite',
    rooms: ['301', '302', '303', '304', '305', '306'],
    baseRate: 320,
    sleeps: 3,
  ),
  RoomType(
    name: 'Family Room',
    rooms: ['401', '402', '403', '404', '405', '406'],
    baseRate: 240,
    sleeps: 4,
  ),
];

int get totalRooms => roomTypes.fold(0, (sum, t) => sum + t.rooms.length);

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// Deterministic sample occupancy: whether [room] is booked on night [day].
bool isOccupied(String room, DateTime day) {
  final r = int.parse(room);
  final d = dateOnly(day).difference(DateTime(2026, 1, 1)).inDays;
  final v = (r * 37 + d * 23 + (r ~/ 100) * 11) % 100;
  return v < 40;
}

/// Rooms of [type] free on every night from [from] (inclusive) to [to]
/// (exclusive).
List<String> freeRooms(RoomType type, DateTime from, DateTime to) {
  final nights = to.difference(from).inDays.clamp(1, 60);
  return type.rooms.where((room) {
    for (var i = 0; i < nights; i++) {
      if (isOccupied(room, from.add(Duration(days: i)))) return false;
    }
    return true;
  }).toList();
}

int freeCountOn(DateTime day, {RoomType? type}) {
  final types = type == null ? roomTypes : [type];
  var n = 0;
  for (final t in types) {
    n += t.rooms.where((r) => !isOccupied(r, day)).length;
  }
  return n;
}

/// Sample nightly rate: weekends +20 %, a festive bump late December.
int rateFor(RoomType type, DateTime day) {
  var rate = type.baseRate.toDouble();
  if (day.weekday == DateTime.friday || day.weekday == DateTime.saturday) {
    rate *= 1.2;
  }
  if (day.month == 12 && day.day >= 20) rate *= 1.35;
  return (rate / 5).round() * 5;
}

// ---------------------------------------------------------------------------
// Reservations
// ---------------------------------------------------------------------------

enum BookingStatus { confirmed, checkedIn, pending, checkedOut, cancelled }

extension BookingStatusInfo on BookingStatus {
  String get label => switch (this) {
    BookingStatus.confirmed => 'Confirmed',
    BookingStatus.checkedIn => 'Checked in',
    BookingStatus.pending => 'Pending',
    BookingStatus.checkedOut => 'Checked out',
    BookingStatus.cancelled => 'Cancelled',
  };

  Color get color => switch (this) {
    BookingStatus.confirmed => AppColors.accent,
    BookingStatus.checkedIn => AppColors.info,
    BookingStatus.pending => AppColors.warning,
    BookingStatus.checkedOut => AppColors.textMuted,
    BookingStatus.cancelled => AppColors.danger,
  };

  Color get background => switch (this) {
    BookingStatus.confirmed => AppColors.accentSoft,
    BookingStatus.checkedIn => AppColors.infoSoft,
    BookingStatus.pending => AppColors.warningSoft,
    BookingStatus.checkedOut => AppColors.neutralSoft,
    BookingStatus.cancelled => AppColors.dangerSoft,
  };
}

enum PaymentState { paid, partial, unpaid, refunded }

extension PaymentStateInfo on PaymentState {
  String get label => switch (this) {
    PaymentState.paid => 'Paid',
    PaymentState.partial => 'Deposit paid',
    PaymentState.unpaid => 'Unpaid',
    PaymentState.refunded => 'Refunded',
  };

  Color get color => switch (this) {
    PaymentState.paid => AppColors.accent,
    PaymentState.partial => AppColors.warning,
    PaymentState.unpaid => AppColors.danger,
    PaymentState.refunded => AppColors.textMuted,
  };
}

class Reservation {
  const Reservation({
    required this.id,
    required this.guest,
    required this.channel,
    required this.roomType,
    required this.room,
    required this.checkIn,
    required this.checkOut,
    required this.guests,
    required this.amount,
    required this.status,
    required this.payment,
    this.email = '',
    this.phone = '',
  });

  final String id;
  final String guest;
  final Channel channel;
  final String roomType;
  final String room;
  final DateTime checkIn;
  final DateTime checkOut;
  final int guests;
  final int amount;
  final BookingStatus status;
  final PaymentState payment;
  final String email;
  final String phone;

  int get nights => checkOut.difference(checkIn).inDays;

  String get initials {
    final parts = guest.split(' ');
    return parts.take(2).map((p) => p.isEmpty ? '' : p[0]).join();
  }

  bool staysOn(DateTime day) {
    final d = dateOnly(day);
    return !d.isBefore(checkIn) && d.isBefore(checkOut);
  }
}

DateTime _d(int day, [int month = 12]) => DateTime(2026, month, day);

final reservations = <Reservation>[
  Reservation(
    id: 'EB-10482',
    guest: 'Lucas Müller',
    channel: Channel.booking,
    roomType: 'Deluxe Double',
    room: '104',
    checkIn: _d(1),
    checkOut: _d(4),
    guests: 2,
    amount: 540,
    status: BookingStatus.confirmed,
    payment: PaymentState.paid,
    email: 'lucas.m@example.com',
    phone: '+49 151 2345 678',
  ),
  Reservation(
    id: 'EB-10483',
    guest: 'Aiko Tanaka',
    channel: Channel.airbnb,
    roomType: 'Ocean View Suite',
    room: '302',
    checkIn: _d(1),
    checkOut: _d(6),
    guests: 3,
    amount: 1720,
    status: BookingStatus.checkedIn,
    payment: PaymentState.paid,
    email: 'aiko.t@example.com',
    phone: '+81 90 1234 5678',
  ),
  Reservation(
    id: 'EB-10484',
    guest: 'Chloe Perera',
    channel: Channel.expedia,
    roomType: 'Superior Twin',
    room: '206',
    checkIn: _d(1),
    checkOut: _d(3),
    guests: 2,
    amount: 300,
    status: BookingStatus.pending,
    payment: PaymentState.partial,
    email: 'chloe.p@example.com',
    phone: '+94 77 123 4567',
  ),
  Reservation(
    id: 'EB-10485',
    guest: 'Arjun Mehta',
    channel: Channel.direct,
    roomType: 'Family Room',
    room: '403',
    checkIn: _d(2),
    checkOut: _d(7),
    guests: 4,
    amount: 1200,
    status: BookingStatus.confirmed,
    payment: PaymentState.unpaid,
    email: 'arjun.m@example.com',
    phone: '+91 98765 43210',
  ),
  Reservation(
    id: 'EB-10486',
    guest: 'Mei Chen',
    channel: Channel.agoda,
    roomType: 'Deluxe Double',
    room: '107',
    checkIn: _d(2),
    checkOut: _d(4),
    guests: 2,
    amount: 380,
    status: BookingStatus.confirmed,
    payment: PaymentState.paid,
  ),
  Reservation(
    id: 'EB-10487',
    guest: 'Omar Elias',
    channel: Channel.booking,
    roomType: 'Superior Twin',
    room: '203',
    checkIn: _d(29, 11),
    checkOut: _d(2),
    guests: 1,
    amount: 450,
    status: BookingStatus.checkedIn,
    payment: PaymentState.paid,
  ),
  Reservation(
    id: 'EB-10488',
    guest: 'Priya Fernando',
    channel: Channel.airbnb,
    roomType: 'Family Room',
    room: '401',
    checkIn: _d(30, 11),
    checkOut: _d(3),
    guests: 4,
    amount: 720,
    status: BookingStatus.checkedIn,
    payment: PaymentState.paid,
  ),
  Reservation(
    id: 'EB-10489',
    guest: 'Adam Johnson',
    channel: Channel.booking,
    roomType: 'Ocean View Suite',
    room: '305',
    checkIn: _d(3),
    checkOut: _d(5),
    guests: 2,
    amount: 640,
    status: BookingStatus.confirmed,
    payment: PaymentState.partial,
  ),
  Reservation(
    id: 'EB-10490',
    guest: 'Sofia Rossi',
    channel: Channel.expedia,
    roomType: 'Deluxe Double',
    room: '102',
    checkIn: _d(4),
    checkOut: _d(8),
    guests: 2,
    amount: 760,
    status: BookingStatus.pending,
    payment: PaymentState.unpaid,
  ),
  Reservation(
    id: 'EB-10491',
    guest: 'Noah Williams',
    channel: Channel.direct,
    roomType: 'Superior Twin',
    room: '209',
    checkIn: _d(5),
    checkOut: _d(7),
    guests: 2,
    amount: 330,
    status: BookingStatus.confirmed,
    payment: PaymentState.paid,
  ),
  Reservation(
    id: 'EB-10492',
    guest: 'Ella Novak',
    channel: Channel.booking,
    roomType: 'Family Room',
    room: '405',
    checkIn: _d(27, 11),
    checkOut: _d(30, 11),
    guests: 3,
    amount: 690,
    status: BookingStatus.checkedOut,
    payment: PaymentState.paid,
  ),
  Reservation(
    id: 'EB-10493',
    guest: 'Liam O\'Brien',
    channel: Channel.agoda,
    roomType: 'Ocean View Suite',
    room: '301',
    checkIn: _d(6),
    checkOut: _d(9),
    guests: 2,
    amount: 1010,
    status: BookingStatus.cancelled,
    payment: PaymentState.refunded,
  ),
  Reservation(
    id: 'EB-10494',
    guest: 'Hana Kim',
    channel: Channel.airbnb,
    roomType: 'Deluxe Double',
    room: '105',
    checkIn: _d(8),
    checkOut: _d(12),
    guests: 2,
    amount: 760,
    status: BookingStatus.confirmed,
    payment: PaymentState.partial,
  ),
  Reservation(
    id: 'EB-10495',
    guest: 'Mateo García',
    channel: Channel.booking,
    roomType: 'Superior Twin',
    room: '201',
    checkIn: _d(10),
    checkOut: _d(13),
    guests: 2,
    amount: 470,
    status: BookingStatus.confirmed,
    payment: PaymentState.paid,
  ),
  Reservation(
    id: 'EB-10496',
    guest: 'Grace Taylor',
    channel: Channel.expedia,
    roomType: 'Family Room',
    room: '402',
    checkIn: _d(20),
    checkOut: _d(27),
    guests: 4,
    amount: 2270,
    status: BookingStatus.confirmed,
    payment: PaymentState.partial,
  ),
  Reservation(
    id: 'EB-10497',
    guest: 'Yusuf Demir',
    channel: Channel.direct,
    roomType: 'Ocean View Suite',
    room: '306',
    checkIn: _d(24),
    checkOut: _d(28),
    guests: 3,
    amount: 1730,
    status: BookingStatus.pending,
    payment: PaymentState.unpaid,
  ),
];

// ---------------------------------------------------------------------------
// Dashboard figures
// ---------------------------------------------------------------------------

class KpiData {
  const KpiData(
    this.label,
    this.value,
    this.delta,
    this.icon, {
    this.positive = true,
  });
  final String label;
  final String value;
  final String delta;
  final IconData icon;
  final bool positive;
}

const dashboardKpis = [
  KpiData('Revenue this week', r'$19,950', '+8.2%', Icons.payments_outlined),
  KpiData(
    'Revenue this month',
    r'$97,180',
    '+5.4%',
    Icons.account_balance_wallet_outlined,
  ),
  KpiData(
    'Revenue this year',
    r'$1,051,950',
    '+14.1%',
    Icons.trending_up_rounded,
  ),
  KpiData('Bookings this month', '227', '+11', Icons.book_online_outlined),
  KpiData('Guests this year', '2,427', '+6.0%', Icons.groups_outlined),
  KpiData(
    'Outstanding',
    r'$85,725',
    '-3.1%',
    Icons.pending_actions_outlined,
    positive: false,
  ),
];

/// Revenue series for the analytics chart, keyed by period tab.
const revenueSeries = <String, List<double>>{
  'Day': [
    320,
    280,
    260,
    300,
    420,
    610,
    880,
    940,
    1020,
    980,
    1120,
    1240,
    1180,
    1320,
    1410,
    1380,
    1520,
    1690,
    1840,
    2010,
    2280,
    2470,
    2610,
    2730,
  ],
  'Week': [2140, 2480, 2290, 2730, 3120, 3860, 3330],
  'Month': [
    2400,
    2650,
    2380,
    2900,
    3150,
    3620,
    3410,
    2980,
    3050,
    3320,
    3480,
    3890,
    4210,
    3870,
    3540,
    3260,
    3390,
    3610,
    3980,
    4420,
    4680,
    4320,
    4010,
    3790,
    3960,
    4240,
    4570,
    4890,
    5120,
    4960,
  ],
  'Year': [
    61200,
    58400,
    66300,
    72100,
    79800,
    88400,
    96200,
    101300,
    92500,
    85600,
    90200,
    97180,
  ],
};

const revenueLabels = <String, List<String>>{
  'Day': ['00:00', '06:00', '12:00', '18:00', '23:00'],
  'Week': ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
  'Month': ['Nov 1', 'Nov 8', 'Nov 15', 'Nov 22', 'Nov 30'],
  'Year': ['Jan', 'Mar', 'May', 'Jul', 'Sep', 'Dec'],
};

class PaymentBucket {
  const PaymentBucket(this.label, this.amount, this.color);
  final String label;
  final int amount;
  final Color color;
}

const paymentBuckets = [
  PaymentBucket('Paid', 52180, AppColors.accent),
  PaymentBucket('Pending', 18240, Color(0xFFF59E0B)),
  PaymentBucket('Overdue', 9870, AppColors.danger),
  PaymentBucket('Refunded', 5435, Color(0xFF94A3B8)),
];

// ---------------------------------------------------------------------------
// Formatting helpers (no intl dependency needed)
// ---------------------------------------------------------------------------

const monthNames = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];
const weekdayNames = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

String money(num value) {
  final negative = value < 0;
  final digits = value.abs().round().toString();
  final buf = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buf.write(',');
    buf.write(digits[i]);
  }
  return '${negative ? '-' : ''}\$$buf';
}

String shortDate(DateTime d) =>
    '${monthNames[d.month - 1].substring(0, 3)} ${d.day}';

String longDate(DateTime d) =>
    '${weekdayNames[d.weekday - 1]}, ${monthNames[d.month - 1]} ${d.day}, ${d.year}';

String monthDayYear(DateTime d) =>
    '${monthNames[d.month - 1]} ${d.day}, ${d.year}';

String dateRange(DateTime a, DateTime b) => '${shortDate(a)} – ${shortDate(b)}';

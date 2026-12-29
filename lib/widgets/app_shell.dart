import 'package:material_ui/material_ui.dart';

import '../data/mock_data.dart';
import '../screens/availability_screen.dart';
import '../screens/calendar_screen.dart';
import '../screens/channels_screen.dart';
import '../screens/dashboard_screen.dart';
import '../screens/rates_screen.dart';
import '../screens/reservations_screen.dart';
import '../theme/app_theme.dart';
import 'common.dart';

class NavDestination {
  const NavDestination(this.label, this.icon, this.selectedIcon);
  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

const destinations = [
  NavDestination('Dashboard', Icons.dashboard_outlined, Icons.dashboard),
  NavDestination(
    'Calendar',
    Icons.calendar_month_outlined,
    Icons.calendar_month,
  ),
  NavDestination(
    'Availability',
    Icons.event_available_outlined,
    Icons.event_available,
  ),
  NavDestination('Reservations', Icons.book_online_outlined, Icons.book_online),
  NavDestination('Rates & availability', Icons.sell_outlined, Icons.sell),
  NavDestination('Channels', Icons.hub_outlined, Icons.hub),
];

/// Top-level layout: dark emerald app bar, a navigation drawer on phones
/// and a permanent side panel on wide screens.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  late final List<Widget> _pages = [
    DashboardScreen(onNavigate: _go),
    const CalendarScreen(),
    const AvailabilityScreen(),
    const ReservationsScreen(),
    const RatesScreen(),
    const ChannelsScreen(),
  ];

  void _go(int i) => setState(() => _index = i);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 1024;
        return Scaffold(
          appBar: _TopBar(showMenu: !wide),
          drawer: wide
              ? null
              : Drawer(
                  width: 300,
                  backgroundColor: AppColors.primary,
                  shape: const RoundedRectangleBorder(),
                  child: Builder(
                    builder: (ctx) => NavPanel(
                      selected: _index,
                      onClose: () => Navigator.of(ctx).pop(),
                      onSelect: (i) {
                        Navigator.of(ctx).pop();
                        _go(i);
                      },
                    ),
                  ),
                ),
          body: Row(
            children: [
              if (wide)
                SizedBox(
                  width: 280,
                  child: ColoredBox(
                    color: AppColors.primary,
                    child: NavPanel(selected: _index, onSelect: _go),
                  ),
                ),
              Expanded(
                child: IndexedStack(index: _index, children: _pages),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _TopBar extends StatelessWidget implements PreferredSizeWidget {
  const _TopBar({required this.showMenu});
  final bool showMenu;

  @override
  Size get preferredSize => const Size.fromHeight(60);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      toolbarHeight: 60,
      automaticallyImplyLeading: false,
      titleSpacing: showMenu ? 0 : 16,
      leading: showMenu
          ? Builder(
              builder: (ctx) => IconButton(
                tooltip: 'Menu',
                icon: const Icon(Icons.menu_rounded),
                onPressed: () => Scaffold.of(ctx).openDrawer(),
              ),
            )
          : null,
      title: const BrandMark(),
      actions: [
        _BarIcon(
          icon: Icons.sync_rounded,
          tooltip: 'Sync channels',
          onTap: () => showToast(context, 'All channels synced'),
        ),
        _BarIcon(
          icon: Icons.notifications_none_rounded,
          tooltip: 'Notifications',
          badge: true,
          onTap: () => showToast(context, '3 new bookings today'),
        ),
        const Padding(
          padding: EdgeInsets.only(left: 6, right: 14),
          child: CircleAvatar(
            radius: 16,
            backgroundColor: AppColors.accentBright,
            child: Text(
              'MR',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppColors.primaryDark,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _BarIcon extends StatelessWidget {
  const _BarIcon({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.badge = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final bool badge;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: IconButton(
        tooltip: tooltip,
        onPressed: onTap,
        style: IconButton.styleFrom(
          backgroundColor: Colors.white.withValues(alpha: 0.08),
          foregroundColor: Colors.white,
        ),
        icon: Badge(
          isLabelVisible: badge,
          smallSize: 8,
          backgroundColor: AppColors.accentBright,
          child: Icon(icon, size: 20),
        ),
      ),
    );
  }
}

/// "Emerald Bay" logo + product name used in the app bar.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.accentBright, AppColors.accent],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(9),
          ),
          child: const Icon(
            Icons.waves_rounded,
            color: AppColors.primaryDark,
            size: 20,
          ),
        ),
        const SizedBox(width: 10),
        const Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Emerald Bay',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              Text(
                'Channel Manager',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 11, color: Colors.white70),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Navigation content shown in the drawer (phones) or side panel (desktop).
class NavPanel extends StatelessWidget {
  const NavPanel({
    super.key,
    required this.selected,
    required this.onSelect,
    this.onClose,
  });

  final int selected;
  final ValueChanged<int> onSelect;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverFillRemaining(
              hasScrollBody: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (onClose != null)
                    Row(
                      children: [
                        const Expanded(child: BrandMark()),
                        IconButton(
                          tooltip: 'Close',
                          onPressed: onClose,
                          icon: const Icon(
                            Icons.close_rounded,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  if (onClose != null) const SizedBox(height: 16),
                  const _PropertyCard(),
                  const SizedBox(height: 18),
                  const Padding(
                    padding: EdgeInsets.only(left: 8, bottom: 6),
                    child: Text(
                      'MENU',
                      style: TextStyle(
                        color: Colors.white54,
                        fontSize: 11,
                        letterSpacing: 1.2,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  for (var i = 0; i < destinations.length; i++)
                    _NavItem(
                      destination: destinations[i],
                      selected: i == selected,
                      onTap: () => onSelect(i),
                    ),
                  const Spacer(),
                  OutlinedButton.icon(
                    onPressed: () => onSelect(5),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white24),
                      minimumSize: const Size(0, 42),
                    ),
                    icon: const Icon(Icons.sync_rounded, size: 18),
                    label: const Text('Sync all channels'),
                  ),
                  const SizedBox(height: 12),
                  const _ConnectedChannelsCard(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PropertyCard extends StatelessWidget {
  const _PropertyCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white12),
      ),
      child: const Row(
        children: [
          Icon(Icons.apartment_rounded, color: AppColors.accentBright),
          SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  propertyName,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                Text(
                  '$propertyLocation · 30 rooms',
                  style: TextStyle(color: Colors.white60, fontSize: 11),
                ),
              ],
            ),
          ),
          Icon(Icons.unfold_more_rounded, color: Colors.white54, size: 18),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final NavDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: selected
            ? Colors.white.withValues(alpha: 0.12)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            child: Row(
              children: [
                Icon(
                  selected ? destination.selectedIcon : destination.icon,
                  size: 20,
                  color: selected ? AppColors.accentBright : Colors.white70,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    destination.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: selected ? Colors.white : Colors.white70,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                      fontSize: 14,
                    ),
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

class _ConnectedChannelsCard extends StatelessWidget {
  const _ConnectedChannelsCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.circle, size: 8, color: AppColors.accentBright),
              SizedBox(width: 6),
              Expanded(
                child: Text(
                  'All channels connected',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              for (final c in Channel.values) ...[
                ChannelLogo(channel: c, size: 24),
                const SizedBox(width: 6),
              ],
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Last sync 2 minutes ago',
            style: TextStyle(color: Colors.white54, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

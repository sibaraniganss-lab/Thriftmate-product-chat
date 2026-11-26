import 'package:flutter/material.dart';
import '../widgets/circle_icon_button.dart';
import '../widgets/notification_card.dart';
import 'chat_page.dart';

// Data satu notifikasi (read bisa berubah saat kartu disentuh)
class _Notif {
  final IconData icon;
  final bool peach;
  final String title;
  final String body;
  final String time;
  final String action;
  final bool today;
  final bool opensChat;
  bool read;

  _Notif({
    required this.icon,
    required this.title,
    required this.body,
    required this.time,
    required this.action,
    required this.today,
    this.peach = false,
    this.opensChat = false,
    this.read = false,
  });
}

// [M06] Data satu slide carousel (banner promo)
class _Promo {
  final IconData icon;
  final String title;
  final String subtitle;
  const _Promo(this.icon, this.title, this.subtitle);
}

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  // [M07] Breakpoint lebar layar (dp) dan batas lebar konten untuk tablet/desktop
  static const double _wideBreakpoint = 600;
  static const double _maxContentWidth = 1100;

  final List<_Notif> _items = [
    _Notif(
      icon: Icons.local_shipping_outlined,
      title: 'Your piece is on its way!',
      body: 'Olive Linen Work Jacket is in transit with J&T. Estimated arrival Oct 3–4.',
      time: '5 min ago',
      action: 'Track order',
      today: true,
    ),
    _Notif(
      icon: Icons.chat_bubble_outline,
      title: "New message from Nara's Closet",
      body: '"Hi Maya! I\'ve added a close-up photo so you can see it clearly."',
      time: '12 min ago',
      action: 'Reply',
      today: true,
      opensChat: true,
    ),
    _Notif(
      icon: Icons.trending_down,
      peach: true,
      title: 'A favorite, for a little less',
      body: 'Canvas City Tote dropped from Rp 110k to Rp 95k. Still looking for a new home.',
      time: '1 hr ago',
      action: 'View item',
      today: true,
    ),
    _Notif(
      icon: Icons.check_circle_outline,
      title: 'Payment received',
      body: 'Rp 203.000 paid for order #TM10281. Your payment is safely held until delivery.',
      time: 'Oct 1 • 10:20',
      action: 'View receipt',
      today: false,
      read: true,
    ),
    _Notif(
      icon: Icons.eco_outlined,
      title: 'Small choices. Bigger change.',
      body: 'Join Wear the Change: give a pre-loved piece its next chapter.',
      time: 'Oct 1 • 09:00',
      action: 'Explore campaign',
      today: false,
      read: true,
    ),
  ];

  // [M06] Sumber item carousel
  final List<_Promo> _promos = const [
    _Promo(Icons.eco_outlined, 'Wear the Change',
        'Give a pre-loved piece its next chapter.'),
    _Promo(Icons.local_offer_outlined, 'Price drops',
        'Your favorites are now a little cheaper.'),
    _Promo(Icons.local_shipping_outlined, 'Free shipping',
        'On selected thrift finds this week.'),
  ];

  late final PageController _pageController =
      PageController(viewportFraction: 0.88);
  int _promoIndex = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  int get _unread => _items.where((n) => !n.read).length;
  List<_Notif> get _todayItems => _items.where((n) => n.today).toList();
  List<_Notif> get _earlierItems => _items.where((n) => !n.today).toList();

  void _markAllRead() => setState(() {
        for (final n in _items) {
          n.read = true;
        }
      });

  void _action(_Notif n) {
    setState(() => n.read = true);
    if (n.opensChat) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const ChatPage()));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${n.action}...')));
    }
  }

  // Satu kartu notifikasi (dipakai oleh single column maupun two column)
  Widget _card(_Notif n) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: NotificationCard(
        icon: n.icon,
        peach: n.peach,
        title: n.title,
        body: n.body,
        time: n.time,
        actionLabel: n.action,
        isUnread: !n.read,
        onTap: () => setState(() => n.read = true),
        onAction: () => _action(n),
      ),
    );
  }

  Widget _sectionLabel(String label) {
    final tt = Theme.of(context).textTheme;
    return Text(label, style: tt.labelLarge?.copyWith(fontWeight: FontWeight.w700));
  }

  // Baris atas: chip unread + "Mark all as read" (Row + spaceBetween)
  Widget _buildHeader() {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: cs.primaryContainer,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            _unread == 0 ? 'All caught up' : '$_unread unread',
            style: tt.labelMedium?.copyWith(
                fontSize: 12, color: cs.primary, fontWeight: FontWeight.w700),
          ),
        ),
        InkWell(
          onTap: _unread == 0 ? null : _markAllRead,
          child: Text(
            'Mark all as read',
            style: tt.labelLarge?.copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: _unread == 0 ? cs.outline : cs.primary,
            ),
          ),
        ),
      ],
    );
  }

  // [M06] Carousel pakai PageView.builder + indikator titik (tanpa package tambahan)
  Widget _buildCarousel(double screenHeight) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    // [M07] Tinggi carousel proporsional dengan tinggi layar (MediaQuery)
    final height = (screenHeight * 0.16).clamp(96.0, 150.0).toDouble();

    return Column(
      children: [
        SizedBox(
          height: height,
          child: PageView.builder(
            controller: _pageController,
            itemCount: _promos.length,
            onPageChanged: (i) => setState(() => _promoIndex = i),
            itemBuilder: (context, i) {
              final p = _promos[i];
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                // [M06] Stack + Positioned: ikon besar transparan di belakang teks
                child: Container(
                  decoration: BoxDecoration(
                    color: cs.primaryContainer,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    children: [
                      Positioned(
                        right: -8,
                        bottom: -8,
                        child: Icon(p.icon,
                            size: height * 0.8, color: cs.primary.withAlpha(40)),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(p.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: tt.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700, color: cs.primary)),
                            const SizedBox(height: 4),
                            Text(p.subtitle,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: tt.bodySmall),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (int i = 0; i < _promos.length; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: i == _promoIndex ? 16 : 6,
                height: 6,
                decoration: BoxDecoration(
                  color: i == _promoIndex ? cs.primary : cs.outlineVariant,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
          ],
        ),
      ],
    );
  }

  // [M06] HP / layar sempit: satu kolom, ListView.builder (header + kartu)
  Widget _buildSingleColumn() {
    // Daftar gabungan: String = judul section, _Notif = kartu
    final rows = <Object>[
      'Today',
      ..._todayItems,
      'Yesterday',
      ..._earlierItems,
    ];
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 24),
      itemCount: rows.length,
      itemBuilder: (context, i) {
        final r = rows[i];
        if (r is String) {
          return Padding(
            padding: EdgeInsets.only(top: i == 0 ? 0 : 8, bottom: 12),
            child: _sectionLabel(r),
          );
        }
        return _card(r as _Notif);
      },
    );
  }

  // [M06 + M07] Tablet / landscape / desktop: dua kolom (Row + Expanded)
  Widget _buildTwoColumns() {
    Widget column(String label, List<_Notif> list) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionLabel(label),
          const SizedBox(height: 12),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.only(bottom: 24),
              itemCount: list.length,
              itemBuilder: (context, i) => _card(list[i]),
            ),
          ),
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: column('Today', _todayItems)),
        const SizedBox(width: 16),
        Expanded(child: column('Yesterday', _earlierItems)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    // [M07] Informasi perangkat dari MediaQuery
    final orientation = MediaQuery.orientationOf(context);
    final screenHeight = MediaQuery.sizeOf(context).height;
    final isLandscape = orientation == Orientation.landscape;

    return Scaffold(
      appBar: AppBar(
        leadingWidth: 64,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16),
          child: Center(
            child: CircleIconButton(
              icon: Icons.chevron_left,
              onTap: () => Navigator.maybePop(context),
            ),
          ),
        ),
        title: Text('Notifications',
            style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            // [M06] Stack + Positioned: badge jumlah unread di atas ikon settings
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                IconButton(
                  icon: const Icon(Icons.settings_outlined),
                  onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Notification settings'))),
                ),
                if (_unread > 0)
                  Positioned(
                    right: 4,
                    top: 4,
                    child: IgnorePointer(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                        decoration: BoxDecoration(
                          color: cs.error,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text('$_unread',
                            style: tt.labelSmall?.copyWith(
                                color: cs.onError,
                                fontSize: 10,
                                fontWeight: FontWeight.w700)),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
      // [M07] LayoutBuilder: layout mengikuti lebar ruang yang diberikan parent
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= _wideBreakpoint;
          final hPad = isWide ? 24.0 : 16.0;

          return Center(
            // Konten dibatasi & ditengahkan agar tidak melebar di tablet/desktop
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _maxContentWidth),
              child: Padding(
                padding: EdgeInsets.fromLTRB(hPad, 8, hPad, 0),
                child: Column(
                  children: [
                    _buildHeader(),
                    // [M07] Landscape: carousel disembunyikan agar daftar punya ruang
                    if (!isLandscape) ...[
                      const SizedBox(height: 12),
                      _buildCarousel(screenHeight),
                    ],
                    const SizedBox(height: 12),
                    Expanded(
                      child: isWide ? _buildTwoColumns() : _buildSingleColumn(),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
      // [M07] Landscape: bottom nav dibuat ramping (tanpa label)
      bottomNavigationBar: _BottomNav(compact: isLandscape),
    );
  }
}

// Navigasi bawah sesuai desain Figma (Profile aktif)
class _BottomNav extends StatelessWidget {
  final bool compact;
  const _BottomNav({this.compact = false});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final show = !compact;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: cs.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: compact ? 4 : 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavItem(icon: Icons.home_outlined, label: 'Home', showLabel: show),
              _NavItem(icon: Icons.circle_outlined, label: 'Search', showLabel: show),
              _NavItem(icon: Icons.add_circle_outline, label: 'Sell', showLabel: show),
              _NavItem(icon: Icons.shopping_bag_outlined, label: 'Orders', showLabel: show),
              _NavItem(label: 'Profile', selected: true, showLabel: show),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData? icon;
  final String label;
  final bool selected;
  final bool showLabel;
  const _NavItem({
    this.icon,
    required this.label,
    this.selected = false,
    this.showLabel = true,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 24,
          child: Center(
            child: selected
                ? Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: cs.primary, width: 1.5),
                    ),
                  )
                : Icon(icon, size: 24, color: cs.outline.withAlpha(160)),
          ),
        ),
        if (showLabel) ...[
          const SizedBox(height: 4),
          Text(
            label,
            style: tt.labelSmall?.copyWith(
              color: selected ? cs.primary : cs.outline.withAlpha(160),
              fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
            ),
          ),
        ],
      ],
    );
  }
}
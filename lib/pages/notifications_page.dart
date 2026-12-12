import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../widgets/circle_icon_button.dart';
import '../widgets/notification_card.dart';
import 'chat_page.dart';
import 'notification_settings_page.dart';
import 'product_detail_page.dart';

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
  // [M07] Breakpoint lebar layar (dp) dan batas lebar konten
  static const double _wideBreakpoint = 600;
  static const double _maxContentWidth = 1100;

  // [M09] TabBar: kategori notifikasi dalam satu halaman
  static const List<String> _tabLabels = ['All', 'Orders', 'Messages', 'Promos'];
  static const List<NotifCategory?> _tabCategories = [
    null,
    NotifCategory.order,
    NotifCategory.message,
    NotifCategory.promo,
  ];

  // [M09] Kunci Scaffold untuk membuka Drawer dari tombol di AppBar
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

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

  // [M10] State LOKAL (hanya dipakai halaman ini) -> setState
  int _promoIndex = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  // [M09] Navigator.push: pindah ke halaman lain
  void _push(Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  void _snack(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  void _action(NotifItem n) {
    // [M10] Ubah state bersama lewat Provider (read = tidak ikut rebuild)
    context.read<NotificationProvider>().markRead(n);
    if (n.opensChat) {
      _push(const ChatPage());
    } else if (n.opensProduct) {
      _push(const ProductDetailPage());
    } else {
      _snack('${n.action}...');
    }
  }

  // Satu kartu notifikasi (dipakai oleh single column maupun two column)
  Widget _card(NotifItem n) {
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
        onTap: () => context.read<NotificationProvider>().markRead(n),
        onAction: () => _action(n),
      ),
    );
  }

  Widget _sectionLabel(String label) {
    final tt = Theme.of(context).textTheme;
    return Text(label, style: tt.labelLarge?.copyWith(fontWeight: FontWeight.w700));
  }

  Widget _badge(int count) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
      decoration: BoxDecoration(
        color: cs.error,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text('$count',
          style: tt.labelSmall?.copyWith(
              color: cs.onError, fontSize: 10, fontWeight: FontWeight.w700)),
    );
  }

  // Baris atas: chip unread + "Mark all as read"
  Widget _buildHeader(NotificationProvider np) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final unread = np.unread;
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
            unread == 0 ? 'All caught up' : '$unread unread',
            style: tt.labelMedium?.copyWith(
                fontSize: 12, color: cs.primary, fontWeight: FontWeight.w700),
          ),
        ),
        InkWell(
          onTap: unread == 0 ? null : np.markAllRead,
          child: Text(
            'Mark all as read',
            style: tt.labelLarge?.copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: unread == 0 ? cs.outline : cs.primary,
            ),
          ),
        ),
      ],
    );
  }

  // [M06] Carousel pakai PageView.builder + indikator titik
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
                child: Container(
                  decoration: BoxDecoration(
                    color: cs.primaryContainer,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  clipBehavior: Clip.antiAlias,
                  // [M06] Stack + Positioned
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

  // [M06] HP / layar sempit: satu kolom, ListView.builder
  Widget _buildSingleColumn(List<NotifItem> today, List<NotifItem> earlier) {
    final rows = <Object>[
      if (today.isNotEmpty) ...['Today', ...today],
      if (earlier.isNotEmpty) ...['Yesterday', ...earlier],
    ];
    return ListView.builder(
      padding: const EdgeInsets.only(top: 12, bottom: 24),
      itemCount: rows.length,
      itemBuilder: (context, i) {
        final r = rows[i];
        if (r is String) {
          return Padding(
            padding: EdgeInsets.only(top: i == 0 ? 0 : 8, bottom: 12),
            child: _sectionLabel(r),
          );
        }
        return _card(r as NotifItem);
      },
    );
  }

  // [M06 + M07] Tablet / landscape / desktop: dua kolom (Row + Expanded)
  Widget _buildTwoColumns(List<NotifItem> today, List<NotifItem> earlier) {
    Widget column(String label, List<NotifItem> list) {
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

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: column('Today', today)),
          const SizedBox(width: 16),
          Expanded(child: column('Yesterday', earlier)),
        ],
      ),
    );
  }

  // Isi satu tab (daftar sudah difilter per kategori)
  Widget _buildTabBody(List<NotifItem> list, bool isWide) {
    if (list.isEmpty) {
      return Center(
        child: Text('Nothing here yet',
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: Theme.of(context).colorScheme.outline)),
      );
    }
    final today = list.where((n) => n.today).toList();
    final earlier = list.where((n) => !n.today).toList();
    return isWide
        ? _buildTwoColumns(today, earlier)
        : _buildSingleColumn(today, earlier);
  }

  // [M09] Drawer: Header + Menu + Divider
  Widget _buildDrawer() {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    // Tutup drawer dulu (pop), baru pindah halaman (push)
    void go(Widget page) {
      Navigator.pop(context);
      _push(page);
    }

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(color: cs.primaryContainer),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: cs.primary,
                  child: Icon(Icons.person_outline, color: cs.onPrimary),
                ),
                const SizedBox(height: 12),
                Text(context.watch<NotificationProvider>().displayName,
                    style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                Text('ThriftMate', style: tt.bodySmall),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.notifications_outlined),
            title: const Text('Notifications'),
            selected: true,
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.chat_bubble_outline),
            title: const Text('Chat with Nara'),
            onTap: () => go(const ChatPage()),
          ),
          ListTile(
            leading: const Icon(Icons.checkroom_outlined),
            title: const Text('Item details'),
            onTap: () => go(const ProductDetailPage()),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.settings_outlined),
            title: const Text('Settings'),
            onTap: () => go(const NotificationSettingsPage()),
          ),
        ],
      ),
    );
  }

  // [M09] Bottom Navigation (NavigationBar)
  Widget _buildBottomNav(bool compact) {
    const labels = ['Home', 'Search', 'Sell', 'Orders', 'Profile'];
    return NavigationBar(
      selectedIndex: 4, // halaman ini berada di tab Profile
      height: compact ? 56 : null,
      // [M07] Landscape: label disembunyikan agar bar lebih ramping
      labelBehavior: compact
          ? NavigationDestinationLabelBehavior.alwaysHide
          : NavigationDestinationLabelBehavior.alwaysShow,
      onDestinationSelected: (i) {
        if (i == 0) {
          // Navigator.popUntil: kembali ke halaman paling awal (Home)
          Navigator.of(context).popUntil((r) => r.isFirst);
        } else if (i != 4) {
          _snack('${labels[i]} belum tersedia di modul ini');
        }
      },
      destinations: const [
        NavigationDestination(
            icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
        NavigationDestination(
            icon: Icon(Icons.search_outlined), selectedIcon: Icon(Icons.search), label: 'Search'),
        NavigationDestination(
            icon: Icon(Icons.add_circle_outline), selectedIcon: Icon(Icons.add_circle), label: 'Sell'),
        NavigationDestination(
            icon: Icon(Icons.shopping_bag_outlined),
            selectedIcon: Icon(Icons.shopping_bag),
            label: 'Orders'),
        NavigationDestination(
            icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profile'),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;

    // [M10] watch = halaman dibangun ulang otomatis saat Provider berubah
    final np = context.watch<NotificationProvider>();

    // [M07] Informasi perangkat dari MediaQuery
    final isLandscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;
    final screenHeight = MediaQuery.sizeOf(context).height;

    return DefaultTabController(
      length: _tabLabels.length,
      initialIndex: np.defaultTab, // [M11] dipilih lewat DropdownMenu di Settings
      child: Scaffold(
        key: _scaffoldKey,
        // [M09] Drawer ditempatkan pada Scaffold
        drawer: _buildDrawer(),
        appBar: AppBar(
          leadingWidth: 64,
          leading: Padding(
            padding: const EdgeInsets.only(left: 16),
            child: Center(
              child: CircleIconButton(
                icon: Icons.chevron_left,
                // [M09] Navigator.pop: kembali ke halaman sebelumnya
                onTap: () => Navigator.maybePop(context),
              ),
            ),
          ),
          title: Text('Notifications',
              style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          // [M09] AppBar actions: menu drawer (+ badge unread) dan overflow menu
          actions: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                IconButton(
                  icon: const Icon(Icons.menu),
                  tooltip: 'Menu',
                  onPressed: () => _scaffoldKey.currentState?.openDrawer(),
                ),
                if (np.unread > 0)
                  Positioned(
                    right: 4,
                    top: 4,
                    child: IgnorePointer(child: _badge(np.unread)),
                  ),
              ],
            ),
            // [M11] PopupMenuButton: sorting + aksi lain
            PopupMenuButton<String>(
              onSelected: (v) {
                switch (v) {
                  case 'read':
                    np.markAllRead();
                    break;
                  case 'newest':
                    np.setSort(NotifSort.newest);
                    break;
                  case 'unread':
                    np.setSort(NotifSort.unreadFirst);
                    break;
                  default:
                    _push(const NotificationSettingsPage());
                }
              },
              itemBuilder: (_) => [
                CheckedPopupMenuItem(
                  value: 'newest',
                  checked: np.sort == NotifSort.newest,
                  child: const Text('Sort: Newest'),
                ),
                CheckedPopupMenuItem(
                  value: 'unread',
                  checked: np.sort == NotifSort.unreadFirst,
                  child: const Text('Sort: Unread first'),
                ),
                const PopupMenuDivider(),
                const PopupMenuItem(value: 'read', child: Text('Mark all as read')),
                const PopupMenuItem(
                    value: 'settings', child: Text('Notification settings')),
              ],
            ),
            const SizedBox(width: 4),
          ],
        ),
        // [M07] LayoutBuilder: layout mengikuti lebar ruang dari parent
        body: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= _wideBreakpoint;
            final hPad = isWide ? 24.0 : 16.0;

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: _maxContentWidth),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(hPad, 8, hPad, 0),
                  child: Column(
                    children: [
                      _buildHeader(np),
                      // [M07] Landscape: carousel disembunyikan
                      if (!isLandscape) ...[
                        const SizedBox(height: 12),
                        _buildCarousel(screenHeight),
                      ],
                      const SizedBox(height: 4),
                      // [M09] TabBar + TabBarView
                      TabBar(
                        isScrollable: true,
                        tabs: [for (final l in _tabLabels) Tab(text: l)],
                      ),
                      Expanded(
                        child: TabBarView(
                          children: [
                            for (final c in _tabCategories)
                              _buildTabBody(np.byCategory(c), isWide),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
        bottomNavigationBar: _buildBottomNav(isLandscape),
      ),
    );
  }
}
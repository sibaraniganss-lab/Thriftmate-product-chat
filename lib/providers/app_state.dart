import 'package:flutter/material.dart';

// ============================================================
// [M10] State yang DIBAGIKAN antar halaman memakai Provider
// (ChangeNotifier + notifyListeners).
// State lokal 1 widget (index carousel, penanda foto 1/4)
// tetap memakai setState di halamannya masing-masing.
// ============================================================

// Format angka -> "Rp 185.000" (dipakai di beberapa halaman)
String formatRupiah(int v) {
  final s = v.toString();
  final b = StringBuffer();
  for (int i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
    b.write(s[i]);
  }
  return 'Rp $b';
}

// ---------------------- Notification ----------------------

enum NotifCategory { order, message, promo }

class NotifItem {
  final IconData icon;
  final bool peach;
  final String title;
  final String body;
  final String time;
  final String action;
  final bool today;
  final bool opensChat;
  final bool opensProduct;
  final NotifCategory category;
  bool read;

  NotifItem({
    required this.icon,
    required this.title,
    required this.body,
    required this.time,
    required this.action,
    required this.today,
    required this.category,
    this.peach = false,
    this.opensChat = false,
    this.opensProduct = false,
    this.read = false,
  });
}

// [M11] Pilihan sorting daftar notifikasi (dipilih lewat PopupMenuButton)
enum NotifSort { newest, unreadFirst }

// [M12] Pilihan SegmentedButton: tampilkan semua / hanya yang belum dibaca
enum NotifFilter { all, unread }

class NotificationProvider extends ChangeNotifier {
  final List<NotifItem> _items = [
    NotifItem(
      icon: Icons.local_shipping_outlined,
      title: 'Your piece is on its way!',
      body: 'Olive Linen Work Jacket is in transit with J&T. Estimated arrival Oct 3–4.',
      time: '5 min ago',
      action: 'Track order',
      today: true,
      category: NotifCategory.order,
    ),
    NotifItem(
      icon: Icons.chat_bubble_outline,
      title: "New message from Nara's Closet",
      body: '"Hi Maya! I\'ve added a close-up photo so you can see it clearly."',
      time: '12 min ago',
      action: 'Reply',
      today: true,
      category: NotifCategory.message,
      opensChat: true,
    ),
    NotifItem(
      icon: Icons.trending_down,
      peach: true,
      title: 'A favorite, for a little less',
      body: 'Canvas City Tote dropped from Rp 110k to Rp 95k. Still looking for a new home.',
      time: '1 hr ago',
      action: 'View item',
      today: true,
      category: NotifCategory.promo,
      opensProduct: true,
    ),
    NotifItem(
      icon: Icons.check_circle_outline,
      title: 'Payment received',
      body: 'Rp 203.000 paid for order #TM10281. Your payment is safely held until delivery.',
      time: 'Oct 1 • 10:20',
      action: 'View receipt',
      today: false,
      category: NotifCategory.order,
      read: true,
    ),
    NotifItem(
      icon: Icons.eco_outlined,
      title: 'Small choices. Bigger change.',
      body: 'Join Wear the Change: give a pre-loved piece its next chapter.',
      time: 'Oct 1 • 09:00',
      action: 'Explore campaign',
      today: false,
      category: NotifCategory.promo,
      read: true,
    ),
  ];

  // ---------- [M11] Pengaturan notifikasi (diisi dari NotificationSettingsPage) ----------
  String displayName = 'Maya';
  bool pushEnabled = true;
  String frequency = 'Instantly';
  Set<NotifCategory> enabledCategories = {
    NotifCategory.order,
    NotifCategory.message,
    NotifCategory.promo,
  };
  Set<String> alertStyles = {'Sound', 'Badge'};
  double soundVolume = 70; // Slider 0-100
  RangeValues activeHours = const RangeValues(6, 22); // RangeSlider 0-24
  int defaultTab = 0; // DropdownMenu: tab yang terbuka pertama kali

  void saveSettings({
    required String displayName,
    required bool pushEnabled,
    required String frequency,
    required Set<NotifCategory> categories,
    required Set<String> alertStyles,
    required double soundVolume,
    required RangeValues activeHours,
    required int defaultTab,
  }) {
    this.displayName = displayName;
    this.pushEnabled = pushEnabled;
    this.frequency = frequency;
    enabledCategories = {...categories};
    this.alertStyles = {...alertStyles};
    this.soundVolume = soundVolume;
    this.activeHours = activeHours;
    this.defaultTab = defaultTab;
    notifyListeners();
  }

  // ---------- [M12] Filter (SegmentedButton) ----------
  NotifFilter _filter = NotifFilter.all;
  NotifFilter get filter => _filter;

  void setFilter(NotifFilter value) {
    if (_filter == value) return;
    _filter = value;
    notifyListeners();
  }

  // ---------- [M11] Sorting ----------
  NotifSort _sort = NotifSort.newest;
  NotifSort get sort => _sort;

  void setSort(NotifSort value) {
    if (_sort == value) return;
    _sort = value;
    notifyListeners();
  }

  // Unread hanya dihitung dari kategori yang diaktifkan di pengaturan
  int get unread => _items
      .where((n) => !n.read && enabledCategories.contains(n.category))
      .length;

  // category == null -> semua kategori yang aktif (tab "All")
  List<NotifItem> byCategory(NotifCategory? category) {
    final visible = _items
        .where((n) =>
            enabledCategories.contains(n.category) &&
            (category == null || n.category == category) &&
            (_filter == NotifFilter.all || !n.read))
        .toList();
    if (_sort == NotifSort.unreadFirst) {
      return [
        ...visible.where((n) => !n.read),
        ...visible.where((n) => n.read),
      ];
    }
    return visible;
  }

  void markRead(NotifItem n) {
    if (n.read) return;
    n.read = true;
    notifyListeners();
  }

  // [M13] Menyimpan item yang baru ditandai dibaca agar bisa di-UNDO dari SnackBar
  List<NotifItem> _lastMarked = [];

  // Mengembalikan jumlah notifikasi yang ditandai dibaca
  int markAllRead() {
    _lastMarked = _items.where((n) => !n.read).toList();
    for (final n in _lastMarked) {
      n.read = true;
    }
    notifyListeners();
    return _lastMarked.length;
  }

  void undoMarkAllRead() {
    for (final n in _lastMarked) {
      n.read = false;
    }
    _lastMarked = [];
    notifyListeners();
  }
}

// ---------------------- Product ----------------------

class ProductProvider extends ChangeNotifier {
  bool _isFavorite = false;
  bool get isFavorite => _isFavorite;

  void toggleFavorite() {
    _isFavorite = !_isFavorite;
    notifyListeners();
  }
}

// ---------------------- Chat ----------------------

class ChatMessage {
  final String text;
  final String time;
  final bool isMe;
  const ChatMessage({required this.text, required this.time, this.isMe = false});
}

class ChatProvider extends ChangeNotifier {
  final List<ChatMessage> _messages = [
    const ChatMessage(
        text: 'Hi! Is the fading on both elbows, or mainly the left one?',
        time: '10:12',
        isMe: true),
    const ChatMessage(
        text: 'Hi Maya! Mostly the left elbow. I just added a close-up photo so you can see it clearly 😊',
        time: '10:14'),
    const ChatMessage(
        text: 'Thank you! Any odor or repairs I should know about?',
        time: '10:16',
        isMe: true),
    const ChatMessage(
        text: "No odor and no repairs. It's freshly washed. The cuff thread pull is the only other minus note.",
        time: '10:18'),
  ];

  // Tawaran harga terakhir (diisi dari halaman Product Detail)
  int? _offer = 170000;

  List<ChatMessage> get messages => List.unmodifiable(_messages);
  int? get offer => _offer;

  void send(String text) {
    final t = text.trim();
    if (t.isEmpty) return;
    final now = DateTime.now();
    final hh = now.hour.toString().padLeft(2, '0');
    final mm = now.minute.toString().padLeft(2, '0');
    _messages.add(ChatMessage(text: t, time: '$hh:$mm', isMe: true));
    notifyListeners();
  }

  void setOffer(int value) {
    _offer = value;
    notifyListeners();
  }
}
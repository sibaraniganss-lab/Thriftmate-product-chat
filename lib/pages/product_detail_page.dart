import 'dart:ui' show PointerDeviceKind;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../widgets/circle_icon_button.dart';
import 'chat_page.dart';

// StatefulWidget: tetap dibutuhkan untuk state LOKAL halaman ini
// (slide foto dan penanda 1/4) -> setState.
// State yang dibagikan ke halaman lain (favorit, tawaran) -> Provider.
class ProductDetailPage extends StatefulWidget {
  const ProductDetailPage({super.key});

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  final PageController _pageController = PageController();

  // [M10] State lokal -> setState
  int _page = 0;

  final List<String> _images = const [
    'assets/images/jaket.png',
    'assets/images/jaket_2.png',
    'assets/images/jaket_3.png',
    'assets/images/jaket_4.png',
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  // [M13] SnackBar floating (umpan balik singkat)
  void _snack(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text(text),
      ));
  }

  // [M13] SnackBar dengan aksi UNDO untuk toggle favorit
  void _toggleFavorite() {
    final fav = context.read<ProductProvider>();
    fav.toggleFavorite();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text(fav.isFavorite ? 'Added to favorites' : 'Removed from favorites'),
        action: SnackBarAction(label: 'UNDO', onPressed: fav.toggleFavorite),
      ));
  }

  // [M13] AlertDialog konfirmasi untuk aksi berisiko (lapor produk)
  Future<void> _reportItem() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.flag_outlined),
        title: const Text('Report this item?'),
        content: const Text('Our team will review this listing. This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Report'),
          ),
        ],
      ),
    );
    if (ok == true && mounted) _snack('Report sent. Thank you!');
  }

  // [M09] Navigator.push: pindah ke halaman chat
  void _openChat() {
    Navigator.push(context, MaterialPageRoute(builder: (_) => const ChatPage()));
  }

  // [M09] Bottom sheet mengembalikan nilai lewat Navigator.pop(context, value)
  Future<void> _makeOffer() async {
    final value = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const _OfferSheet(),
    );
    if (value != null && mounted) {
      // [M10] Simpan tawaran ke Provider -> kartu "Your offer" di ChatPage ikut berubah
      context.read<ChatProvider>().setOffer(value);
      // [M13] SnackBar floating dengan aksi VIEW -> buka chat
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text("Offer ${formatRupiah(value)} sent to Nara's Closet"),
          action: SnackBarAction(label: 'VIEW', onPressed: _openChat),
        ));
    }
  }

  // [M09] Dialog konfirmasi: Navigator.pop(ctx, true/false) mengirim hasil balik
  Future<void> _confirmBuy() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Buy this item?'),
        content: const Text('Olive Linen Work Jacket • Rp 185.000'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Buy'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    // [M13] Indikator proses: CircularProgressIndicator selama "memproses"
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );
    await Future.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;
    Navigator.of(context).pop(); // tutup dialog loading
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        behavior: SnackBarBehavior.floating,
        content: const Text('Olive Linen Work Jacket dibeli!'),
        action: SnackBarAction(label: 'CHAT', onPressed: _openChat),
      ));
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    // [M10] watch: ikon favorit ikut berubah saat Provider berubah
    final isFavorite = context.watch<ProductProvider>().isFavorite;

    return Scaffold(
      appBar: AppBar(
        leadingWidth: 64,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16),
          child: Center(
            child: CircleIconButton(
              icon: Icons.chevron_left,
              // [M09] Navigator.pop
              onTap: () => Navigator.maybePop(context),
            ),
          ),
        ),
        title: Text('Item Details',
            style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
        // [M12] IconButton + tooltip: ikon familiar, keterangan muncul saat ditahan
        actions: [
          IconButton(
            tooltip: 'Share',
            icon: const Icon(Icons.share_outlined),
            onPressed: () => _snack('Share link copied'),
          ),
          IconButton.filledTonal(
            tooltip: isFavorite ? 'Remove from favorites' : 'Add to favorites',
            icon: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              color: isFavorite ? Colors.red : null,
            ),
            // [M10] ubah state lewat Provider, [M13] beri umpan balik + UNDO
            onPressed: _toggleFavorite,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _photo(cs, tt),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                RichText(
                  text: TextSpan(
                    style: tt.labelLarge?.copyWith(color: cs.outline, letterSpacing: 0.5),
                    children: const [
                      TextSpan(text: 'MUJI • M'),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: cs.primary,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text('90% Good',
                      style: tt.labelLarge?.copyWith(color: cs.onPrimary)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text('Olive Linen Work Jacket',
                style: tt.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text('Rp 185.000',
                style: tt.titleLarge?.copyWith(color: cs.primary, fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            _flawsCard(cs, tt),
            const SizedBox(height: 16),
            _sellerCard(cs, tt),
            const SizedBox(height: 8),
            // [M12] Text Button = prioritas terendah (tindakan sekunder)
            Center(
              child: TextButton.icon(
                onPressed: _reportItem,
                icon: const Icon(Icons.flag_outlined),
                label: const Text('Report this item'),
              ),
            ),
          ],
        ),
      ),
      // Visual hierarchy: Buy Now = primary (filled), tag = secondary (outlined)
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: cs.outlineVariant)),
        ),
        child: SafeArea(
          child: Row(
            children: [
              // [M12] Secondary = OutlinedButton, Primary (Buy Now) = FilledButton
              OutlinedButton.icon(
                onPressed: _makeOffer,
                icon: const Icon(Icons.sell_outlined),
                label: const Text('Offer'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 56),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  side: BorderSide(color: cs.primary),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: _confirmBuy,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(56),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: Text('Buy Now • Rp 185k',
                      style: tt.titleMedium?.copyWith(
                          color: cs.onPrimary, fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Foto produk yang bisa di-slide + penanda "1 / 4" + titik indikator
  Widget _photo(ColorScheme cs, TextTheme tt) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: AspectRatio(
        aspectRatio: 293 / 239,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // dragDevices ditambah mouse supaya bisa di-slide di Chrome
            ScrollConfiguration(
              behavior: ScrollConfiguration.of(context).copyWith(
                dragDevices: {PointerDeviceKind.touch, PointerDeviceKind.mouse},
              ),
              child: PageView.builder(
                controller: _pageController,
                itemCount: _images.length,
                onPageChanged: (i) => setState(() => _page = i),
                itemBuilder: (_, i) => Image.asset(
                  _images[i],
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: cs.primaryContainer,
                    child: Icon(Icons.checkroom, size: 96, color: cs.primary),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 12,
              right: 12,
              child: IgnorePointer(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.photo_outlined, size: 14, color: Colors.white),
                      const SizedBox(width: 4),
                      Text('${_page + 1} / ${_images.length}',
                          style: tt.labelSmall?.copyWith(color: Colors.white)),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: 12,
              left: 0,
              right: 0,
              child: IgnorePointer(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(_images.length, (i) => _dot(i == _page)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dot(bool active) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.symmetric(horizontal: 4),
      width: active ? 20 : 8,
      height: 8,
      decoration: BoxDecoration(
        color: active ? Colors.white : Colors.white54,
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }

  Widget _flawsCard(ColorScheme cs, TextTheme tt) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cs.tertiaryContainer,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cs.tertiary.withAlpha(90)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.error_outline, size: 20, color: cs.tertiary),
              const SizedBox(width: 8),
              Text('Flaws/Minus Notes',
                  style: tt.titleSmall?.copyWith(
                      color: cs.tertiary, fontWeight: FontWeight.w700)),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Tiny thread pull near the left cuff and light fading at the elbows. '
            'No stains, odors, or missing buttons.',
            style: tt.bodyMedium?.copyWith(color: cs.onTertiaryContainer),
          ),
        ],
      ),
    );
  }

  Widget _sellerCard(ColorScheme cs, TextTheme tt) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Color(0x14000000), blurRadius: 10, offset: Offset(0, 4)),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: cs.primaryContainer,
            backgroundImage: const AssetImage('assets/images/nara.png'),
            onBackgroundImageError: (_, __) {},
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Nara's Closet",
                    style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                RichText(
                  text: TextSpan(
                    style: tt.bodySmall?.copyWith(color: cs.outline),
                    children: const [
                      TextSpan(text: '★ 4.9 • 128 sold • Replies in 5m'),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Tombol chat -> pindah ke halaman Buyer Seller Chat
          CircleIconButton(
            icon: Icons.chat_bubble_outline,
            background: cs.primaryContainer,
            iconColor: cs.primary,
            bordered: false,
            onTap: _openChat,
          ),
        ],
      ),
    );
  }
}

// [M11] Form tawar harga: Form + GlobalKey + TextFormField (validasi) + ChoiceChip
class _OfferSheet extends StatefulWidget {
  const _OfferSheet();

  @override
  State<_OfferSheet> createState() => _OfferSheetState();
}

class _OfferSheetState extends State<_OfferSheet> {
  static const int _listingPrice = 185000;
  static const List<int> _quickOffers = [160000, 170000, 180000];

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  int? get _parsed => int.tryParse(_controller.text.replaceAll('.', '').trim());

  String? _validate(String? value) {
    final text = (value ?? '').replaceAll('.', '').trim();
    if (text.isEmpty) return 'Please enter your offer';
    final v = int.tryParse(text);
    if (v == null) return 'Numbers only';
    if (v < _listingPrice ~/ 2) {
      return 'Offer is too low (min ${formatRupiah(_listingPrice ~/ 2)})';
    }
    if (v > _listingPrice) return 'Offer cannot exceed the listing price';
    return null;
  }

  void _submit() {
    // [M11] validate() menjalankan semua validator di dalam Form
    if (!_formKey.currentState!.validate()) return;
    // [M09] Navigator.pop dengan nilai: dikembalikan ke showModalBottomSheet
    Navigator.pop(context, _parsed);
  }

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;

    return Padding(
      padding: EdgeInsets.fromLTRB(
          16, 24, 16, 16 + MediaQuery.of(context).viewInsets.bottom),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Make an offer',
                style: tt.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text('Listing price: ${formatRupiah(_listingPrice)}',
                style: tt.bodyMedium?.copyWith(color: cs.outline)),
            const SizedBox(height: 16),
            // Pilihan cepat: ChoiceChip (terpilih mengikuti isi TextFormField)
            Wrap(
              spacing: 8,
              children: [
                for (final v in _quickOffers)
                  ChoiceChip(
                    label: Text(formatRupiah(v)),
                    selected: _parsed == v,
                    onSelected: (_) => setState(() {
                      _controller.text = v.toString();
                    }),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _controller,
              autofocus: true,
              keyboardType: TextInputType.number,
              onChanged: (_) => setState(() {}),
              onFieldSubmitted: (_) => _submit(),
              validator: _validate,
              decoration: InputDecoration(
                prefixText: 'Rp ',
                hintText: '170000',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _submit,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: const Text('Send offer'),
            ),
          ],
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/circle_icon_button.dart';
import 'product_detail_page.dart';

// StatefulWidget: dibutuhkan untuk TextEditingController & ScrollController
// (state lokal). Daftar pesan dan tawaran disimpan di ChatProvider (M10).
class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scroll = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  // [M10] Kirim pesan: ubah state lewat Provider, UI ikut ter-update
  void _send() {
    final text = _controller.text;
    if (text.trim().isEmpty) return;
    context.read<ChatProvider>().send(text);
    _controller.clear();
    // Scroll ke pesan terbaru setelah frame berikutnya selesai dibangun
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  // [M09] Navigator.push: lihat produk yang sedang dibahas
  void _openProduct() {
    Navigator.push(
        context, MaterialPageRoute(builder: (_) => const ProductDetailPage()));
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        titleSpacing: 0,
        title: Row(
          children: [
            const CircleAvatar(
              radius: 20,
              backgroundImage: NetworkImage('https://picsum.photos/201'),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Nara's Closet",
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                  Row(
                    children: [
                      const Icon(Icons.circle, size: 8, color: Color(0xFF4C9A5B)),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text('Online • replies fast',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: tt.labelSmall?.copyWith(color: cs.outline)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        // [M09] Action utama (telepon) tampil, sisanya di overflow menu
        actions: [
          IconButton(icon: const Icon(Icons.phone_outlined), onPressed: () {}),
          PopupMenuButton<String>(
            onSelected: (v) {
              if (v == 'product') {
                _openProduct();
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Report seller...')),
                );
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'product', child: Text('View item')),
              PopupMenuItem(value: 'report', child: Text('Report seller')),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          _productBanner(cs, tt),
          Expanded(child: _buildMessageList(cs, tt)),
          _inputBar(context, cs),
        ],
      ),
    );
  }

  // Banner produk yang sedang dibahas (bisa disentuh -> halaman produk)
  Widget _productBanner(ColorScheme cs, TextTheme tt) {
    return InkWell(
      onTap: _openProduct,
      child: Container(
        color: Colors.white,
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                'https://picsum.photos/100/100',
                width: 48,
                height: 48,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  width: 48,
                  height: 48,
                  color: cs.primaryContainer,
                  child: Icon(Icons.checkroom, color: cs.primary),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('DISCUSSING THIS ITEM',
                      style: tt.labelSmall?.copyWith(color: cs.outline, letterSpacing: 0.8)),
                  Text('Olive Linen Work Jacket',
                      style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                  RichText(
                    text: TextSpan(
                      style: tt.bodySmall?.copyWith(color: cs.onSurface),
                      children: const [
                        TextSpan(
                            text: 'Rp 185.000',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        TextSpan(text: ' • 90% Good'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: cs.outline),
          ],
        ),
      ),
    );
  }

  // [M10] Daftar pesan dari ChatProvider (watch = rebuild saat ada pesan/tawaran baru)
  Widget _buildMessageList(ColorScheme cs, TextTheme tt) {
    final chat = context.watch<ChatProvider>();
    final messages = chat.messages;
    final hasOffer = chat.offer != null;

    // index 0 = pembatas "TODAY", lalu semua pesan, terakhir kartu tawaran
    final itemCount = 1 + messages.length + (hasOffer ? 1 : 0);

    return ListView.builder(
      controller: _scroll,
      padding: const EdgeInsets.all(16),
      itemCount: itemCount,
      itemBuilder: (context, i) {
        if (i == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                const Expanded(child: Divider()),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text('TODAY',
                      style: tt.labelSmall?.copyWith(color: cs.outline, letterSpacing: 1)),
                ),
                const Expanded(child: Divider()),
              ],
            ),
          );
        }
        if (i <= messages.length) {
          final m = messages[i - 1];
          return ChatBubble(message: m.text, time: m.time, isMe: m.isMe);
        }
        return _offerCard(cs, tt, chat.offer!);
      },
    );
  }

  // Kartu penawaran (nilainya berasal dari halaman Product Detail lewat Provider)
  Widget _offerCard(ColorScheme cs, TextTheme tt, int offer) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Container(
          width: 210,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cs.primaryContainer,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('YOUR OFFER',
                      style: tt.labelSmall?.copyWith(
                          color: cs.primary,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5)),
                  Icon(Icons.sell_outlined, size: 16, color: cs.primary),
                ],
              ),
              const SizedBox(height: 8),
              Text(formatRupiah(offer),
                  style: tt.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Text('Waiting for seller response',
                  style: tt.bodySmall?.copyWith(color: cs.outline)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _inputBar(BuildContext context, ColorScheme cs) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(12),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            CircleIconButton(
              icon: Icons.add,
              size: 44,
              background: cs.primaryContainer,
              iconColor: cs.primary,
              bordered: false,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: _controller,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _send(),
                decoration: InputDecoration(
                  hintText: 'Message Nara...',
                  filled: true,
                  fillColor: Theme.of(context).scaffoldBackgroundColor,
                  suffixIcon: const Icon(Icons.sentiment_satisfied_alt_outlined),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(28),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            CircleIconButton(
              icon: Icons.send_outlined,
              size: 48,
              background: cs.primary,
              iconColor: cs.onPrimary,
              bordered: false,
              onTap: _send,
            ),
          ],
        ),
      ),
    );
  }
}
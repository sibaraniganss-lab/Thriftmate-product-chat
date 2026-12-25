import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../widgets/circle_icon_button.dart';

// [M11] Dynamic UI: Selection
// Checkbox (CheckboxListTile), Radio (RadioListTile), Chip (FilterChip),
// Menu (DropdownMenu), Slider, RangeSlider, Switch (SwitchListTile),
// ditambah Form + TextFormField (validasi).
// Pemilihan komponen:
//  - pilih BANYAK, saling tidak meniadakan  -> CheckboxListTile / FilterChip
//  - pilih SATU dari 3 opsi yang terlihat   -> RadioListTile
//  - pilih SATU dari daftar tetap (hemat ruang) -> DropdownMenu
//  - satu nilai numerik kontinu              -> Slider
//  - dua nilai (min & max) pada satu jalur   -> RangeSlider
//  - status ON/OFF                           -> SwitchListTile
class NotificationSettingsPage extends StatefulWidget {
  const NotificationSettingsPage({super.key});

  @override
  State<NotificationSettingsPage> createState() =>
      _NotificationSettingsPageState();
}

class _NotificationSettingsPageState extends State<NotificationSettingsPage> {
  static const Map<NotifCategory, String> _categoryLabels = {
    NotifCategory.order: 'Orders & shipping',
    NotifCategory.message: 'Messages from sellers',
    NotifCategory.promo: 'Promos & price drops',
  };
  static const List<String> _frequencies = [
    'Instantly',
    'Hourly digest',
    'Daily digest',
  ];
  static const List<String> _styles = ['Sound', 'Vibration', 'Badge'];
  static const List<String> _tabNames = ['All', 'Orders', 'Messages', 'Promos'];

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;

  // [M10] State lokal form -> setState; disimpan ke Provider saat tombol Save
  late bool _push;
  late String _frequency;
  late Set<NotifCategory> _categories; // Set untuk multiple selection
  late Set<String> _alertStyles;
  late double _volume;
  late RangeValues _activeHours;
  late int _defaultTab;
  bool _saving = false; // [M13] true selama proses simpan (indikator progress)

  @override
  void initState() {
    super.initState();
    final np = context.read<NotificationProvider>();
    _nameController = TextEditingController(text: np.displayName);
    _push = np.pushEnabled;
    _frequency = np.frequency;
    _categories = {...np.enabledCategories};
    _alertStyles = {...np.alertStyles};
    _volume = np.soundVolume;
    _activeHours = np.activeHours;
    _defaultTab = np.defaultTab;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  // [M13] SnackBar floating
  void _snack(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text(text),
      ));
  }

  // [M13] AlertDialog konfirmasi sebelum mengembalikan semua nilai ke default
  Future<void> _confirmReset() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.restart_alt),
        title: const Text('Reset to default?'),
        content: const Text(
            'All values on this page return to default. Saved settings stay until you tap Save.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() {
      _nameController.text = 'Maya';
      _push = true;
      _frequency = 'Instantly';
      _categories = {
        NotifCategory.order,
        NotifCategory.message,
        NotifCategory.promo,
      };
      _alertStyles = {'Sound', 'Badge'};
      _volume = 70;
      _activeHours = const RangeValues(6, 22);
      _defaultTab = 0;
    });
    _snack('Reset to default');
  }

  Future<void> _save() async {
    // validate() menjalankan semua validator TextFormField di dalam Form
    if (!_formKey.currentState!.validate()) return;
    if (_push && _categories.isEmpty) {
      _snack('Choose at least one category');
      return;
    }
    // [M13] Indikator proses (simulasi menyimpan)
    setState(() => _saving = true);
    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    // [M10] Simpan ke Provider -> halaman Notification ikut ter-update
    context.read<NotificationProvider>().saveSettings(
          displayName: _nameController.text.trim(),
          pushEnabled: _push,
          frequency: _frequency,
          categories: _categories,
          alertStyles: _alertStyles,
          soundVolume: _volume,
          activeHours: _activeHours,
          defaultTab: _defaultTab,
        );
    setState(() => _saving = false);
    _snack('Settings saved');
    // [M09] Navigator.pop: kembali ke halaman Notification
    Navigator.pop(context);
  }

  Widget _label(String text) {
    final tt = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 8),
      child: Text(text,
          style: tt.labelLarge?.copyWith(fontWeight: FontWeight.w700)),
    );
  }

  // Ringkasan nilai yang berubah secara langsung (bukti perubahan state)
  Widget _summary() {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final cats = _categories.map((c) => _categoryLabels[c]!).join(', ');
    final styles = _alertStyles.join(', ');
    final lines = <String>[
      'Push: ${_push ? 'On' : 'Off'}',
      'Categories: ${cats.isEmpty ? '-' : cats}',
      'Frequency: $_frequency',
      'Alert style: ${styles.isEmpty ? '-' : styles}',
      'Sound volume: ${_volume.round()}',
      'Active hours: ${_activeHours.start.round()}:00 - ${_activeHours.end.round()}:00',
      'Default tab: ${_tabNames[_defaultTab]}',
    ];
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cs.primaryContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Current choices',
              style: tt.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700, color: cs.primary)),
          const SizedBox(height: 8),
          for (final l in lines) Text(l, style: tt.bodySmall),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;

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
        title: Text('Notification Settings',
            style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
      ),
      // [M07] Konten dibatasi & ditengahkan di layar lebar
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                // [M13] LinearProgressIndicator saat proses simpan berjalan
                if (_saving)
                  const Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: LinearProgressIndicator(),
                  ),
                _label('Display name'),
                TextFormField(
                  controller: _nameController,
                  textInputAction: TextInputAction.done,
                  decoration: InputDecoration(
                    hintText: 'Name shown in chats',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  validator: (v) {
                    final t = (v ?? '').trim();
                    if (t.isEmpty) return 'Name is required';
                    if (t.length < 3) return 'At least 3 characters';
                    return null;
                  },
                ),

                // Switch: status ON/OFF, berlaku langsung tanpa tombol simpan
                _label('Push notifications'),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Enable push notifications'),
                  subtitle: const Text('Turn off to mute all settings below'),
                  value: _push,
                  onChanged: (v) => setState(() => _push = v),
                ),

                // Checkbox: pilihan jamak (Set), seluruh baris bisa diklik
                _label('Notify me about'),
                for (final entry in _categoryLabels.entries)
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    title: Text(entry.value),
                    value: _categories.contains(entry.key),
                    onChanged: _push
                        ? (checked) => setState(() {
                              if (checked == true) {
                                _categories.add(entry.key);
                              } else {
                                _categories.remove(entry.key);
                              }
                            })
                        : null,
                  ),

                // Radio: satu pilihan dari 3 opsi yang saling meniadakan
                _label('Frequency'),
                for (final f in _frequencies)
                  RadioListTile<String>(
                    contentPadding: EdgeInsets.zero,
                    title: Text(f),
                    value: f,
                    groupValue: _frequency,
                    onChanged: _push
                        ? (v) => setState(() => _frequency = v ?? _frequency)
                        : null,
                  ),

                // FilterChip: pilihan jamak yang ringkas
                _label('Alert style'),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final s in _styles)
                      FilterChip(
                        label: Text(s),
                        selected: _alertStyles.contains(s),
                        onSelected: _push
                            ? (selected) => setState(() {
                                  if (selected) {
                                    _alertStyles.add(s);
                                  } else {
                                    _alertStyles.remove(s);
                                  }
                                })
                            : null,
                      ),
                  ],
                ),

                // Slider: satu nilai numerik 0-100 (label tampil saat digeser)
                _label('Sound volume: ${_volume.round()}'),
                Slider(
                  value: _volume,
                  min: 0,
                  max: 100,
                  divisions: 20,
                  label: _volume.round().toString(),
                  // Suara hanya relevan bila push aktif dan style "Sound" dipilih
                  onChanged: (_push && _alertStyles.contains('Sound'))
                      ? (v) => setState(() => _volume = v)
                      : null,
                ),

                // RangeSlider: dua nilai (mulai & selesai) pada satu jalur
                _label(
                    'Active hours: ${_activeHours.start.round()}:00 - ${_activeHours.end.round()}:00'),
                RangeSlider(
                  values: _activeHours,
                  min: 0,
                  max: 24,
                  divisions: 24,
                  labels: RangeLabels(
                    '${_activeHours.start.round()}:00',
                    '${_activeHours.end.round()}:00',
                  ),
                  onChanged: _push
                      ? (v) => setState(() => _activeHours = v)
                      : null,
                ),

                // DropdownMenu: satu pilihan dari daftar tetap, hemat ruang
                _label('Default tab'),
                DropdownMenu<int>(
                  key: ValueKey(_defaultTab),
                  initialSelection: _defaultTab,
                  expandedInsets: EdgeInsets.zero,
                  dropdownMenuEntries: [
                    for (int i = 0; i < _tabNames.length; i++)
                      DropdownMenuEntry(value: i, label: _tabNames[i]),
                  ],
                  onSelected: (v) =>
                      setState(() => _defaultTab = v ?? _defaultTab),
                ),

                const SizedBox(height: 24),
                _summary(),
                const SizedBox(height: 20),
                // [M12] Button hierarchy: Filled (utama) > Outlined > Text (terendah)
                FilledButton(
                  onPressed: _saving ? null : _save,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                  ),
                  child: _saving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Save settings'),
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: _saving ? null : _confirmReset,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                  ),
                  child: const Text('Reset to default'),
                ),
                const SizedBox(height: 4),
                TextButton(
                  onPressed: _saving ? null : () => Navigator.maybePop(context),
                  child: const Text('Cancel'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
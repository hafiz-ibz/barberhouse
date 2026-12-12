
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../providers/auth_provider.dart';
import '../services/api.dart';
import '../utils.dart';

const _ink = Color(0xFF252421);
const _muted = Color(0xFF89857F);
const _accent = Color(0xFF947653);
const _paper = Color(0xFFFAF9F6);
const _line = Color(0xFFECE9E3);



class BookingListScreen extends StatefulWidget {
  const BookingListScreen({super.key});

  @override
  State<BookingListScreen> createState() => _BookingListScreenState();
}

class _BookingListScreenState extends State<BookingListScreen> {
  late Future<List<Booking>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<Booking>> _load() async =>
      (await Api.get('/bookings') as List)
          .map((e) => Booking.fromJson(e))
          .toList();

  void _reload() {
    setState(() {
      _future = _load();
    });
  }

  Future<void> _go(Widget page) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
    if (changed == true) _reload();
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = context.watch<AuthProvider>().user!.isAdmin;

    return Scaffold(
      backgroundColor: _paper,
      appBar: AppBar(
        backgroundColor: _paper,
        title: Text(isAdmin ? 'Semua Booking' : 'Booking Saya'),
        actions: [
          IconButton(
            onPressed: _reload,
            tooltip: 'Muat ulang',
            icon: const Icon(Icons.refresh_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: isAdmin
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _go(const BookingFormScreen()),
              backgroundColor: _ink,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add),
              label: const Text('Booking Baru'),
            ),
      body: FutureBuilder<List<Booking>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: _accent),
            );
          }

          if (snap.hasError) {
            return _BookingEmpty(
              icon: Icons.cloud_off_outlined,
              title: 'Booking gagal dimuat',
              subtitle: 'Periksa koneksi internet lalu coba lagi.',
              action: TextButton(
                onPressed: _reload,
                child: const Text('Coba lagi'),
              ),
            );
          }

          final list = snap.data ?? [];

          if (list.isEmpty) {
            return _BookingEmpty(
              icon: Icons.calendar_month_outlined,
              title: 'Belum ada booking',
              subtitle: isAdmin
                  ? 'Booking pelanggan akan muncul di sini.'
                  : 'Booking pertamamu akan muncul di halaman ini.',
              action: isAdmin
                  ? null
                  : FilledButton.icon(
                      onPressed: () => _go(const BookingFormScreen()),
                      icon: const Icon(Icons.add),
                      label: const Text('Buat booking'),
                    ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async => _reload(),
            color: _accent,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 100),
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Text(
                    '${list.length} booking ditemukan',
                    style: const TextStyle(
                      color: _muted,
                      fontSize: 12,
                    ),
                  ),
                ),
                ...list.map(
                  (b) => _BookingCard(
                    booking: b,
                    isAdmin: isAdmin,
                    onTap: () => _go(
                      BookingDetailScreen(bookingId: b.id),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _BookingCard extends StatelessWidget {
  final Booking booking;
  final bool isAdmin;
  final VoidCallback onTap;

  const _BookingCard({
    required this.booking,
    required this.isAdmin,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = statusColor(booking.status);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: _line),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(17),
        child: Padding(
          padding: const EdgeInsets.all(13),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: booking.imageUrl != null
                    ? Image.network(
                        booking.imageUrl!,
                        width: 66,
                        height: 66,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            _bookingPlaceholder(),
                      )
                    : _bookingPlaceholder(),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      booking.serviceName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: _ink,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (isAdmin && booking.customerName != null) ...[
                      const SizedBox(height: 5),
                      Text(
                        booking.customerName!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: _muted,
                          fontSize: 11,
                        ),
                      ),
                    ],
                    const SizedBox(height: 7),
                    Row(
                      children: [
                        const Icon(
                          Icons.calendar_today_outlined,
                          size: 12,
                          color: _muted,
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            '${booking.date} • ${booking.time}',
                            style: const TextStyle(
                              color: _muted,
                              fontSize: 10,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    _StatusLabel(
                      status: booking.status,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 5),
              const Icon(
                Icons.chevron_right_rounded,
                color: _muted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Widget _bookingPlaceholder() {
  return Container(
    width: 66,
    height: 66,
    color: const Color(0xFFF1EEE8),
    child: const Icon(
      Icons.content_cut_rounded,
      color: _accent,
      size: 26,
    ),
  );
}

class _StatusLabel extends StatelessWidget {
  final String status;

  const _StatusLabel({required this.status});

  @override
  Widget build(BuildContext context) {
    final color = statusColor(status);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(7),
      ),
      child: Text(
        statusLabel(status),
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

// ================= DETAIL BOOKING =================

class BookingDetailScreen extends StatefulWidget {
  final int bookingId;

  const BookingDetailScreen({
    super.key,
    required this.bookingId,
  });

  @override
  State<BookingDetailScreen> createState() =>
      _BookingDetailScreenState();
}

class _BookingDetailScreenState extends State<BookingDetailScreen> {
  late Future<Booking> _future;
  bool _changed = false;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<Booking> _load() async =>
      Booking.fromJson(await Api.get('/bookings/${widget.bookingId}'));

  Future<void> _delete(Booking b) async {
    if (!await confirm(
      context,
      'Hapus booking',
      'Booking ${b.serviceName} akan dihapus. Lanjutkan?',
    )) {
      return;
    }

    try {
      await Api.delete('/bookings/${b.id}');

      if (mounted) {
        snack(context, 'Booking dihapus');
        Navigator.pop(context, true);
      }
    } on ApiException catch (e) {
      if (mounted) snack(context, e.message, error: true);
    }
  }

  Future<void> _setStatus(Booking b, String status) async {
    try {
      await Api.patchJson(
        '/bookings/${b.id}/status',
        {'status': status},
      );

      _changed = true;

      if (mounted) {
        snack(context, 'Status diubah ke ${statusLabel(status)}');
      }

      setState(() => _future = _load());
    } on ApiException catch (e) {
      if (mounted) snack(context, e.message, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = context.watch<AuthProvider>().user!.isAdmin;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.pop(context, _changed);
      },
      child: Scaffold(
        backgroundColor: _paper,
        appBar: AppBar(
          backgroundColor: _paper,
          title: const Text('Detail Booking'),
        ),
        body: FutureBuilder<Booking>(
          future: _future,
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: _accent),
              );
            }

            if (snap.hasError) {
              return _BookingEmpty(
                icon: Icons.error_outline_rounded,
                title: 'Detail tidak dapat dimuat',
                subtitle: 'Silakan coba lagi.',
                action: TextButton(
                  onPressed: () => setState(() => _future = _load()),
                  child: const Text('Coba lagi'),
                ),
              );
            }

            final b = snap.data!;

            return ListView(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 30),
              children: [
                if (b.imageUrl != null) ...[
                  const _SectionHeading(
                    title: 'Referensi model cukur',
                    subtitle: 'Gambar referensi dari pelanggan.',
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(17),
                    child: Image.network(
                      b.imageUrl!,
                      height: 230,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      loadingBuilder: (_, child, p) {
                        return p == null
                            ? child
                            : const SizedBox(
                                height: 230,
                                child: Center(
                                  child: CircularProgressIndicator(
                                    color: _accent,
                                  ),
                                ),
                              );
                      },
                      errorBuilder: (_, __, ___) {
                        return Container(
                          height: 130,
                          color: const Color(0xFFF1EEE8),
                          child: const Center(
                            child: Icon(
                              Icons.broken_image_outlined,
                              size: 42,
                              color: _muted,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 22),
                ],

                const _SectionHeading(
                  title: 'Informasi booking',
                  subtitle: 'Periksa kembali detail pesananmu.',
                ),
                const SizedBox(height: 12),

                Container(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(17),
                    border: Border.all(color: _line),
                  ),
                  child: Column(
                    children: [
                      _DetailRow(
                        icon: Icons.content_cut_rounded,
                        label: 'Layanan',
                        value: b.serviceName,
                      ),
                      _DetailRow(
                        icon: Icons.payments_outlined,
                        label: 'Harga',
                        value: rupiah(b.servicePrice),
                      ),
                      if (isAdmin && b.customerName != null)
                        _DetailRow(
                          icon: Icons.person_outline_rounded,
                          label: 'Pelanggan',
                          value: b.customerName!,
                        ),
                      _DetailRow(
                        icon: Icons.calendar_today_outlined,
                        label: 'Tanggal',
                        value: b.date,
                      ),
                      _DetailRow(
                        icon: Icons.access_time_rounded,
                        label: 'Jam',
                        value: b.time,
                      ),
                      _DetailRow(
                        icon: Icons.notes_rounded,
                        label: 'Catatan',
                        value: b.notes?.isNotEmpty == true
                            ? b.notes!
                            : '-',
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 13,
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.flag_outlined,
                              color: _muted,
                              size: 19,
                            ),
                            const SizedBox(width: 13),
                            const Expanded(
                              child: Text(
                                'Status booking',
                                style: TextStyle(
                                  color: _muted,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            _StatusLabel(status: b.status),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                if (isAdmin) ...[
                  const SizedBox(height: 25),
                  const _SectionHeading(
                    title: 'Kelola status',
                    subtitle: 'Pilih status terbaru untuk booking ini.',
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      'pending',
                      'confirmed',
                      'done',
                      'cancelled',
                    ].map((s) {
                      final selected = b.status == s;

                      return ChoiceChip(
                        label: Text(statusLabel(s)),
                        selected: selected,
                        onSelected: selected
                            ? null
                            : (_) => _setStatus(b, s),
                        selectedColor: _accent.withOpacity(0.17),
                        backgroundColor: Colors.white,
                        side: BorderSide(
                          color: selected ? _accent : _line,
                        ),
                        labelStyle: TextStyle(
                          color: selected ? _accent : _ink,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      );
                    }).toList(),
                  ),
                ],

                const SizedBox(height: 25),

                Row(
                  children: [
                    if (!isAdmin && b.status == 'pending') ...[
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final done = await Navigator.push<bool>(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    BookingFormScreen(booking: b),
                              ),
                            );

                            if (done == true) {
                              _changed = true;
                              setState(() => _future = _load());
                            }
                          },
                          icon: const Icon(Icons.edit_outlined),
                          label: const Text('Edit'),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(50),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                    ],
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () => _delete(b),
                        icon: const Icon(Icons.delete_outline_rounded),
                        label: const Text('Hapus'),
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFFB64D46),
                          minimumSize: const Size.fromHeight(50),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 13,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: _muted, size: 19),
          const SizedBox(width: 13),
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: const TextStyle(
                color: _muted,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 3,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                color: _ink,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ================= FORM BOOKING =================

class BookingFormScreen extends StatefulWidget {
  final Booking? booking;
  final ServiceItem? initialService;

  const BookingFormScreen({
    super.key,
    this.booking,
    this.initialService,
  });

  @override
  State<BookingFormScreen> createState() => _BookingFormScreenState();
}

class _BookingFormScreenState extends State<BookingFormScreen> {
  final _form = GlobalKey<FormState>();
  final _notes = TextEditingController();
  final _picker = ImagePicker();

  List<ServiceItem> _services = [];
  ServiceItem? _service;
  DateTime? _date;
  TimeOfDay? _time;

  Uint8List? _imageBytes;
  String? _imageName;
  String? _existingImage;

  bool _removeImage = false;
  bool _loading = true;
  bool _busy = false;

  bool get _edit => widget.booking != null;

  @override
  void initState() {
    super.initState();
    _init();
  }

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  Future<void> _init() async {
    try {
      _services = (await Api.get('/services') as List)
          .map((e) => ServiceItem.fromJson(e))
          .toList();

      final b = widget.booking;

      if (b != null) {
        _service = _services
            .where((s) => s.id == b.serviceId)
            .firstOrNull;

        _date = DateTime.parse(b.date);

        final p = b.time.split(':');
        _time = TimeOfDay(
          hour: int.parse(p[0]),
          minute: int.parse(p[1]),
        );

        _notes.text = b.notes ?? '';
        _existingImage = b.imageUrl;
      } else if (widget.initialService != null) {
        _service = _services
            .where((s) => s.id == widget.initialService!.id)
            .firstOrNull;
      }
    } on ApiException catch (e) {
      if (mounted) snack(context, e.message, error: true);
    }

    if (mounted) {
      setState(() => _loading = false);
    }
  }

  // ================= PILIH GAMBAR =================

  Future<void> _pickImage(ImageSource src) async {
    try {
      final x = await _picker.pickImage(
        source: src,
        maxWidth: 1600,
        imageQuality: 85,
      );

      if (x == null) return;

      final bytes = await x.readAsBytes();

      if (bytes.length > 3 * 1024 * 1024) {
        if (mounted) {
          snack(
            context,
            'Ukuran gambar maksimal 3 MB',
            error: true,
          );
        }
        return;
      }

      if (!mounted) return;

      setState(() {
        _imageBytes = bytes;
        _imageName = x.name;
        _removeImage = false;
      });
    } catch (e) {
      if (mounted) {
        snack(context, 'Gagal memilih gambar: $e', error: true);
      }
    }
  }

  void _imageSheet() => showModalBottomSheet(
        context: context,
        backgroundColor: Colors.white,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(22),
          ),
        ),
        builder: (_) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Wrap(
              children: [
                ListTile(
                  leading: const Icon(Icons.photo_library_outlined),
                  title: const Text('Pilih dari galeri'),
                  onTap: () {
                    Navigator.pop(context);
                    _pickImage(ImageSource.gallery);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.camera_alt_outlined),
                  title: const Text('Ambil foto'),
                  onTap: () {
                    Navigator.pop(context);
                    _pickImage(ImageSource.camera);
                  },
                ),
              ],
            ),
          ),
        ),
      );

  // ================= PILIH TANGGAL =================

  Future<void> _pickDate() async {
    final now = DateTime.now();

    final d = await showDatePicker(
      context: context,
      initialDate: _date ?? now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 60)),
    );

    if (d != null) {
      setState(() => _date = d);
    }
  }

  // ================= PILIH JAM =================

  Future<void> _pickTime() async {
    final t = await showTimePicker(
      context: context,
      initialTime: _time ?? const TimeOfDay(hour: 10, minute: 0),
    );

    if (t != null) {
      setState(() => _time = t);
    }
  }

  String _two(int n) => n.toString().padLeft(2, '0');

  // ================= SIMPAN BOOKING =================

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;

    if (_service == null || _date == null || _time == null) {
      snack(
        context,
        'Layanan, tanggal, dan jam wajib dipilih',
        error: true,
      );
      return;
    }

    if (_time!.hour < 9 ||
        _time!.hour > 21 ||
        (_time!.hour == 21 && _time!.minute > 0)) {
      snack(
        context,
        'Jam operasional 09:00 - 21:00',
        error: true,
      );
      return;
    }

    setState(() => _busy = true);

    final fields = {
      'service_id': _service!.id.toString(),
      'booking_date':
          '${_date!.year}-${_two(_date!.month)}-${_two(_date!.day)}',
      'booking_time':
          '${_two(_time!.hour)}:${_two(_time!.minute)}',
      'notes': _notes.text.trim(),
      if (_edit && _removeImage && _imageBytes == null)
        'remove_image': 'true',
    };

    try {
      if (_edit) {
        await Api.multipart(
          'PUT',
          '/bookings/${widget.booking!.id}',
          fields,
          imageBytes: _imageBytes,
          imageFilename: _imageName,
        );
      } else {
        await Api.multipart(
          'POST',
          '/bookings',
          fields,
          imageBytes: _imageBytes,
          imageFilename: _imageName,
        );
      }

      if (mounted) {
        snack(
          context,
          _edit ? 'Booking diperbarui' : 'Booking berhasil dibuat',
        );
        Navigator.pop(context, true);
      }
    } on ApiException catch (e) {
      if (mounted) {
        snack(context, e.message, error: true);
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  // ================= PREVIEW GAMBAR =================

  Widget _imagePreview() {
    Widget? img;

    if (_imageBytes != null) {
      img = Image.memory(
        _imageBytes!,
        fit: BoxFit.cover,
        width: double.infinity,
      );
    } else if (_existingImage != null && !_removeImage) {
      img = Image.network(
        _existingImage!,
        fit: BoxFit.cover,
        width: double.infinity,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionHeading(
          title: 'Referensi model cukur',
          subtitle: 'Opsional — tambahkan gambar model yang kamu inginkan.',
        ),
        const SizedBox(height: 12),
        GestureDetector(
          onTap: _imageSheet,
          child: Container(
            height: 205,
            width: double.infinity,
            decoration: BoxDecoration(
              color: const Color(0xFFF3F0EA),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _line),
            ),
            clipBehavior: Clip.antiAlias,
            child: img ??
                const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.add_a_photo_outlined,
                      size: 34,
                      color: _accent,
                    ),
                    SizedBox(height: 9),
                    Text(
                      'Ketuk untuk memilih gambar',
                      style: TextStyle(
                        color: _ink,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      'Maksimal 3 MB',
                      style: TextStyle(
                        color: _muted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
          ),
        ),
        if (img != null)
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () {
                setState(() {
                  _imageBytes = null;
                  _imageName = null;
                  _removeImage = true;
                });
              },
              icon: const Icon(Icons.delete_outline, size: 18),
              label: const Text('Hapus gambar'),
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFFB64D46),
              ),
            ),
          ),
      ],
    );
  }

  // ================= TAMPILAN FORM =================

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: _paper,
        appBar: AppBar(
          backgroundColor: _paper,
          title: Text(_edit ? 'Edit Booking' : 'Booking Baru'),
        ),
        body: _loading
            ? const Center(
                child: CircularProgressIndicator(color: _accent),
              )
            : Form(
                key: _form,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
                  children: [
                    const _SectionHeading(
                      title: 'Pilih layanan',
                      subtitle: 'Tentukan layanan yang ingin kamu pesan.',
                    ),
                    const SizedBox(height: 13),

                    DropdownButtonFormField<ServiceItem>(
                      value: _service,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Layanan',
                        prefixIcon: Icon(Icons.content_cut_rounded),
                      ),
                      items: _services
                          .map(
                            (s) => DropdownMenuItem(
                              value: s,
                              child: Text(
                                '${s.name} - ${rupiah(s.price)}',
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        setState(() => _service = v);
                      },
                      validator: (v) =>
                          v == null ? 'Pilih layanan' : null,
                    ),

                    if (_service != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(13),
                          border: Border.all(color: _line),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _service!.name,
                              style: const TextStyle(
                                color: _ink,
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              rupiah(_service!.price),
                              style: const TextStyle(
                                color: _accent,
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            if (_service!.includeList.isNotEmpty) ...[
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: _service!.includeList
                                    .map(
                                      (e) => Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 9,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFF3F0EA),
                                          borderRadius:
                                              BorderRadius.circular(7),
                                        ),
                                        child: Text(
                                          e,
                                          style: const TextStyle(
                                            color: _ink,
                                            fontSize: 10,
                                          ),
                                        ),
                                      ),
                                    )
                                    .toList(),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],

                    const SizedBox(height: 25),

                    const _SectionHeading(
                      title: 'Jadwal booking',
                      subtitle: 'Pilih tanggal dan jam kunjunganmu.',
                    ),
                    const SizedBox(height: 13),

                    Row(
                      children: [
                         Expanded(
                          child: _PickerButton(
                            icon: Icons.access_time_rounded,
                            label: 'Jam',
                            value: _time == null
                                ? 'Pilih jam'
                                : '${_two(_time!.hour)}:${_two(_time!.minute)}',
                            onTap: _pickTime,
                          ),
                        ),

                        
                        const SizedBox(width: 10),
                       Expanded(
                          child: _PickerButton(
                            icon: Icons.calendar_today_outlined,
                            label: 'Tanggal',
                            value: _date == null
                                ? 'Pilih tanggal'
                                : '${_date!.day}/${_date!.month}/${_date!.year}',
                            onTap: _pickDate,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 9),
                    const Text(
                      'Jam operasional: 09.00–21.00',
                      style: TextStyle(
                        color: _muted,
                        fontSize: 11,
                      ),
                    ),

                    const SizedBox(height: 25),

                    const _SectionHeading(
                      title: 'Catatan tambahan',
                      subtitle: 'Berikan detail model cukur yang kamu inginkan.',
                    ),
                    const SizedBox(height: 13),

                    TextFormField(
                      controller: _notes,
                      maxLines: 4,
                      maxLength: 500,
                      decoration: const InputDecoration(
                        hintText: 'Mis. fade tipis samping, atas 3 cm',
                        alignLabelWithHint: true,
                      ),
                    ),

                    const SizedBox(height: 20),

                    _imagePreview(),

                    const SizedBox(height: 23),

                    SizedBox(
                      height: 53,
                      child: FilledButton(
                        onPressed: _busy ? null : _submit,
                        child: _busy
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                _edit
                                    ? 'Simpan Perubahan'
                                    : 'Kirim Booking',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
      );
}

// ================= KOMPONEN BANTUAN =================

class _SectionHeading extends StatelessWidget {
  final String title;
  final String subtitle;

  const _SectionHeading({
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: _ink,
            fontSize: 17,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.3,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          subtitle,
          style: const TextStyle(
            color: _muted,
            fontSize: 11,
            height: 1.4,
          ),
        ),
      ],
    );
  }
}

class _PickerButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  const _PickerButton({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(13),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(13),
        child: Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: _line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, color: _accent, size: 17),
                  const SizedBox(width: 7),
                  Text(
                    label,
                    style: const TextStyle(
                      color: _muted,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: _ink,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BookingEmpty extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? action;

  const _BookingEmpty({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: const Color(0xFFF0ECE5),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Icon(
                icon,
                color: _accent,
                size: 34,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: _ink,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: _muted,
                fontSize: 12,
                height: 1.5,
              ),
            ),
            if (action != null) ...[
              const SizedBox(height: 16),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}

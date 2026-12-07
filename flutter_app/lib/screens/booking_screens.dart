
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../providers/auth_provider.dart';
import '../services/api.dart';
import '../utils.dart';

// ================= DAFTAR BOOKING =================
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
      appBar: AppBar(
        title: Text(isAdmin ? 'Semua Booking' : 'Booking Saya'),
        actions: [
          IconButton(
            onPressed: _reload,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: isAdmin
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _go(const BookingFormScreen()),
              icon: const Icon(Icons.add),
              label: const Text('Booking Baru'),
            ),
      body: FutureBuilder<List<Booking>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snap.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('${snap.error}'),
                  TextButton(
                    onPressed: _reload,
                    child: const Text('Coba lagi'),
                  ),
                ],
              ),
            );
          }

          final list = snap.data!;

          if (list.isEmpty) {
            return const Center(child: Text('Belum ada booking'));
          }

          return RefreshIndicator(
            onRefresh: () async => _reload(),
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 90),
              itemCount: list.length,
              itemBuilder: (_, i) {
                final b = list[i];

                return Card(
                  child: ListTile(
                    onTap: () => _go(
                      BookingDetailScreen(bookingId: b.id),
                    ),
                    leading: b.imageUrl != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              b.imageUrl!,
                              width: 52,
                              height: 52,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) =>
                                  const Icon(Icons.broken_image),
                            ),
                          )
                        : const CircleAvatar(
                            child: Icon(Icons.content_cut),
                          ),
                    title: Text(b.serviceName),
                    subtitle: Text(
                      '${isAdmin ? '${b.customerName} • ' : ''}'
                      '${b.date} • ${b.time}',
                    ),
                    trailing: Chip(
                      label: Text(
                        statusLabel(b.status),
                        style: const TextStyle(fontSize: 11),
                      ),
                      backgroundColor:
                          statusColor(b.status).withOpacity(0.2),
                      side: BorderSide(color: statusColor(b.status)),
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
                );
              },
            ),
          );
        },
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
        appBar: AppBar(
          title: const Text('Detail Booking'),
        ),
        body: FutureBuilder<Booking>(
          future: _future,
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snap.hasError) {
              return Center(child: Text('${snap.error}'));
            }

            final b = snap.data!;

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (b.imageUrl != null) ...[
                  const Text(
                    'Referensi model cukur',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      b.imageUrl!,
                      height: 260,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      loadingBuilder: (_, child, p) {
                        return p == null
                            ? child
                            : const SizedBox(
                                height: 260,
                                child: Center(
                                  child: CircularProgressIndicator(),
                                ),
                              );
                      },
                      errorBuilder: (_, __, ___) {
                        return const SizedBox(
                          height: 120,
                          child: Center(
                            child: Icon(Icons.broken_image, size: 48),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.content_cut),
                        title: Text(b.serviceName),
                        subtitle: Text(rupiah(b.servicePrice)),
                      ),
                      if (isAdmin && b.customerName != null)
                        ListTile(
                          leading: const Icon(Icons.person),
                          title: Text(b.customerName!),
                        ),
                      ListTile(
                        leading: const Icon(Icons.calendar_today),
                        title: Text(b.date),
                      ),
                      ListTile(
                        leading: const Icon(Icons.access_time),
                        title: Text(b.time),
                      ),
                      ListTile(
                        leading: const Icon(Icons.notes),
                        title: Text(
                          b.notes?.isNotEmpty == true ? b.notes! : '-',
                        ),
                      ),
                      ListTile(
                        leading: Icon(
                          Icons.flag,
                          color: statusColor(b.status),
                        ),
                        title: Text(
                          statusLabel(b.status),
                          style: TextStyle(
                            color: statusColor(b.status),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                if (isAdmin) ...[
                  const Text(
                    'Ubah status',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  Wrap(
                    spacing: 8,
                    children: ['pending', 'confirmed', 'done', 'cancelled']
                        .map(
                          (s) => ChoiceChip(
                            label: Text(statusLabel(s)),
                            selected: b.status == s,
                            onSelected: b.status == s
                                ? null
                                : (_) => _setStatus(b, s),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 12),
                ],
                Row(
                  children: [
                    if (!isAdmin && b.status == 'pending')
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
                          icon: const Icon(Icons.edit),
                          label: const Text('Edit'),
                        ),
                      ),
                    if (!isAdmin && b.status == 'pending')
                      const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.red.shade700,
                        ),
                        onPressed: () => _delete(b),
                        icon: const Icon(Icons.delete),
                        label: const Text('Hapus'),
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

  // Menggunakan bytes agar kompatibel dengan Chrome dan Android.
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

      // Tidak menggunakan File(x.path).
      // readAsBytes kompatibel dengan Flutter Web dan Android.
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
        builder: (_) => SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Pilih dari galeri'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.gallery);
                },
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('Ambil foto'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.camera);
                },
              ),
            ],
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
      );
    } else if (_existingImage != null && !_removeImage) {
      img = Image.network(
        _existingImage!,
        fit: BoxFit.cover,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Gambar model cukur (opsional)',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        const Text(
          'Upload contoh potongan agar barber paham model yang kamu mau.',
          style: TextStyle(color: Colors.grey, fontSize: 12),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: _imageSheet,
          child: Container(
            height: 200,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade700),
            ),
            clipBehavior: Clip.antiAlias,
            child: img ??
                const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add_a_photo_outlined, size: 40),
                    SizedBox(height: 6),
                    Text('Tap untuk pilih gambar'),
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
              icon: const Icon(Icons.close, size: 18),
              label: const Text('Hapus gambar'),
            ),
          ),
      ],
    );
  }

  // ================= TAMPILAN FORM =================
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: Text(_edit ? 'Edit Booking' : 'Booking Baru'),
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : Form(
                key: _form,
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    DropdownButtonFormField<ServiceItem>(
                      value: _service,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Layanan',
                      ),
                      items: _services
                          .map(
                            (s) => DropdownMenuItem(
                              value: s,
                              child: Text(
                                '${s.name} - ${rupiah(s.price)}',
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
                    if (_service != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: _service!.includeList
                              .map(
                                (e) => Chip(
                                  label: Text(
                                    e,
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                  visualDensity: VisualDensity.compact,
                                ),
                              )
                              .toList(),
                        ),
                      ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _pickDate,
                            icon: const Icon(Icons.calendar_today),
                            label: Text(
                              _date == null
                                  ? 'Pilih tanggal'
                                  : '${_date!.day}/${_date!.month}/${_date!.year}',
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _pickTime,
                            icon: const Icon(Icons.access_time),
                            label: Text(
                              _time == null
                                  ? 'Pilih jam'
                                  : '${_two(_time!.hour)}:${_two(_time!.minute)}',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _notes,
                      maxLines: 3,
                      maxLength: 500,
                      decoration: const InputDecoration(
                        labelText: 'Catatan model cukur',
                        hintText:
                            'Mis. fade tipis samping, atas 3 cm',
                      ),
                    ),
                    const SizedBox(height: 8),
                    _imagePreview(),
                    const SizedBox(height: 20),
                    SizedBox(
                      height: 50,
                      child: FilledButton(
                        onPressed: _busy ? null : _submit,
                        child: _busy
                            ? const SizedBox(
                                height: 22,
                                width: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(
                                _edit
                                    ? 'Simpan Perubahan'
                                    : 'Kirim Booking',
                              ),
                      ),
                    ),
                  ],
                ),
              ),
      );
}

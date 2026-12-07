import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../providers/auth_provider.dart';
import '../services/api.dart';
import '../utils.dart';
import 'booking_screens.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _i = 0;

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user!;
    final pages = [const HomeTab(), const BookingListScreen(), const ProfileTab()];
    return Scaffold(
      body: IndexedStack(index: _i, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _i,
        onDestinationSelected: (v) => setState(() => _i = v),
        destinations: [
          const NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Beranda'),
          NavigationDestination(
              icon: const Icon(Icons.event_note_outlined), selectedIcon: const Icon(Icons.event_note),
              label: user.isAdmin ? 'Semua Booking' : 'Booking Saya'),
          const NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profil'),
        ],
      ),
    );
  }
}

// ================= BERANDA: daftar layanan & harga =================
class HomeTab extends StatefulWidget {
  const HomeTab({super.key});
  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  late Future<List<ServiceItem>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<ServiceItem>> _load() async =>
      (await Api.get('/services') as List).map((e) => ServiceItem.fromJson(e)).toList();

  void _reload() => setState(() => _future = _load());

  Future<void> _openForm([ServiceItem? s]) async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _ServiceForm(service: s),
    );
    if (saved == true) _reload();
  }

  Future<void> _delete(ServiceItem s) async {
    if (!await confirm(context, 'Hapus layanan', 'Hapus "${s.name}"?')) return;
    try {
      await Api.delete('/services/${s.id}');
      if (mounted) snack(context, 'Layanan dihapus');
      _reload();
    } on ApiException catch (e) {
      if (mounted) snack(context, e.message, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user!;
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      floatingActionButton: user.isAdmin
          ? FloatingActionButton.extended(onPressed: () => _openForm(), icon: const Icon(Icons.add), label: const Text('Layanan'))
          : null,
      body: RefreshIndicator(
        onRefresh: () async => _reload(),
        child: FutureBuilder<List<ServiceItem>>(
          future: _future,
          builder: (context, snap) {
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 56, 16, 90),
              children: [
                Text('Halo, ${user.name.split(' ').first} 👋', style: const TextStyle(fontSize: 14, color: Colors.grey)),
                const Text('BarberHouse', style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                const Text('Tampil rapi, booking tanpa antri.'),
                const SizedBox(height: 22),
                Text('Layanan & Harga', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: cs.primary)),
                const SizedBox(height: 10),
                if (snap.connectionState == ConnectionState.waiting)
                  const Padding(padding: EdgeInsets.all(40), child: Center(child: CircularProgressIndicator()))
                else if (snap.hasError)
                  Center(child: Column(children: [
                    Text('${snap.error}'),
                    TextButton(onPressed: _reload, child: const Text('Coba lagi')),
                  ]))
                else if (snap.data!.isEmpty)
                  const Center(child: Text('Belum ada layanan'))
                else
                  ...snap.data!.map((s) => _ServiceCard(
                        service: s,
                        isAdmin: user.isAdmin,
                        onEdit: () => _openForm(s),
                        onDelete: () => _delete(s),
                        onBook: () => Navigator.push(context,
                            MaterialPageRoute(builder: (_) => BookingFormScreen(initialService: s))),
                      )),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ServiceCard extends StatelessWidget {
  final ServiceItem service;
  final bool isAdmin;
  final VoidCallback onEdit, onDelete, onBook;
  const _ServiceCard({required this.service, required this.isAdmin, required this.onEdit, required this.onDelete, required this.onBook});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text(service.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
            Text(rupiah(service.price), style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: cs.primary)),
          ]),
          if (service.description != null) Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(service.description!, style: const TextStyle(color: Colors.grey)),
          ),
          const SizedBox(height: 10),
          Wrap(spacing: 6, runSpacing: 6, children: service.includeList
              .map((e) => Chip(label: Text(e, style: const TextStyle(fontSize: 12)), visualDensity: VisualDensity.compact))
              .toList()),
          const SizedBox(height: 6),
          Row(children: [
            const Icon(Icons.schedule, size: 16, color: Colors.grey),
            const SizedBox(width: 4),
            Text('${service.duration} menit', style: const TextStyle(color: Colors.grey)),
            const Spacer(),
            if (isAdmin) ...[
              IconButton(onPressed: onEdit, icon: const Icon(Icons.edit_outlined)),
              IconButton(onPressed: onDelete, icon: const Icon(Icons.delete_outline, color: Colors.redAccent)),
            ] else
              FilledButton.icon(onPressed: onBook, icon: const Icon(Icons.event_available), label: const Text('Booking')),
          ]),
        ]),
      ),
    );
  }
}

// Form tambah/edit layanan (khusus admin)
class _ServiceForm extends StatefulWidget {
  final ServiceItem? service;
  const _ServiceForm({this.service});
  @override
  State<_ServiceForm> createState() => _ServiceFormState();
}

class _ServiceFormState extends State<_ServiceForm> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.service?.name);
  late final _desc = TextEditingController(text: widget.service?.description);
  late final _inc = TextEditingController(text: widget.service?.includes);
  late final _price = TextEditingController(text: widget.service?.price.toString());
  late final _dur = TextEditingController(text: (widget.service?.duration ?? 30).toString());
  bool _busy = false;

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final body = {
      'name': _name.text.trim(),
      'description': _desc.text.trim(),
      'includes': _inc.text.trim(),
      'price': int.parse(_price.text),
      'duration_minutes': int.parse(_dur.text),
    };
    try {
      if (widget.service == null) {
        await Api.postJson('/services', body);
      } else {
        await Api.putJson('/services/${widget.service!.id}', body);
      }
      if (mounted) {
        snack(context, 'Layanan tersimpan');
        Navigator.pop(context, true);
      }
    } on ApiException catch (e) {
      if (mounted) snack(context, e.message, error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
        child: SingleChildScrollView(
          child: Form(
            key: _form,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(widget.service == null ? 'Tambah Layanan' : 'Edit Layanan',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 14),
              TextFormField(controller: _name, decoration: const InputDecoration(labelText: 'Nama layanan'),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null),
              const SizedBox(height: 10),
              TextFormField(controller: _desc, decoration: const InputDecoration(labelText: 'Deskripsi')),
              const SizedBox(height: 10),
              TextFormField(controller: _inc, decoration: const InputDecoration(labelText: 'Isi paket (pisahkan koma)', hintText: 'Cukur,Keramas,Produk')),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(child: TextFormField(controller: _price, keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Harga (Rp)'),
                    validator: (v) => int.tryParse(v ?? '') == null ? 'Angka' : null)),
                const SizedBox(width: 10),
                Expanded(child: TextFormField(controller: _dur, keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Durasi (menit)'),
                    validator: (v) => int.tryParse(v ?? '') == null ? 'Angka' : null)),
              ]),
              const SizedBox(height: 16),
              SizedBox(width: double.infinity, height: 46,
                  child: FilledButton(onPressed: _busy ? null : _save, child: Text(_busy ? 'Menyimpan...' : 'Simpan'))),
            ]),
          ),
        ),
      );
}

// ================= PROFIL =================
class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});
  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user!;
    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        const CircleAvatar(radius: 42, child: Icon(Icons.person, size: 44)),
        const SizedBox(height: 12),
        Center(child: Text(user.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold))),
        Center(child: Text(user.email, style: const TextStyle(color: Colors.grey))),
        const SizedBox(height: 8),
        Center(child: Chip(label: Text(user.isAdmin ? 'Admin' : 'Pelanggan'))),
        if (user.phone != null) ListTile(leading: const Icon(Icons.phone), title: Text(user.phone!)),
        const SizedBox(height: 20),
        OutlinedButton.icon(
          onPressed: () => context.read<AuthProvider>().logout(),
          icon: const Icon(Icons.logout),
          label: const Text('Keluar'),
        ),
      ]),
    );
  }
}


import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../services/api.dart';
import '../utils.dart';

const _ink = Color(0xFF252421);
const _muted = Color(0xFF89857F);
const _accent = Color(0xFF947653);

class _AuthHeader extends StatelessWidget {
  final String subtitle;

  const _AuthHeader(this.subtitle);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 68,
          height: 68,
          decoration: BoxDecoration(
            color: const Color(0xFFF0ECE5),
            borderRadius: BorderRadius.circular(22),
          ),
          child: const Icon(
            Icons.content_cut_rounded,
            color: _ink,
            size: 31,
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'BarberHouse',
          style: TextStyle(
            fontSize: 29,
            fontWeight: FontWeight.w800,
            letterSpacing: -1,
            color: _ink,
          ),
        ),
        const SizedBox(height: 7),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: _muted,
            fontSize: 14,
          ),
        ),
      ],
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _pass = TextEditingController();

  bool _busy = false;
  bool _hide = true;

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;

    setState(() => _busy = true);

    try {
      await context.read<AuthProvider>().login(
        _email.text.trim(),
        _pass.text,
      );
    } on ApiException catch (e) {
      if (mounted) snack(context, e.message, error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 28,
              vertical: 36,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const _AuthHeader(
                      'Potongan terbaik dimulai dari sini.',
                    ),
                    const SizedBox(height: 46),

                    const Text(
                      'Selamat datang',
                      style: TextStyle(
                        color: _ink,
                        fontSize: 23,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.6,
                      ),
                    ),
                    const SizedBox(height: 7),
                    const Text(
                      'Masuk ke akun untuk melanjutkan booking.',
                      style: TextStyle(
                        color: _muted,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 28),

                    const _FieldLabel('EMAIL'),
                    const SizedBox(height: 9),
                    TextFormField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        hintText: 'nama@email.com',
                        prefixIcon: Icon(Icons.mail_outline_rounded),
                      ),
                      validator: (v) =>
                          (v == null || !v.contains('@'))
                              ? 'Email tidak valid'
                              : null,
                    ),
                    const SizedBox(height: 20),

                    const _FieldLabel('PASSWORD'),
                    const SizedBox(height: 9),
                    TextFormField(
                      controller: _pass,
                      obscureText: _hide,
                      decoration: InputDecoration(
                        hintText: 'Masukkan password',
                        prefixIcon: const Icon(Icons.lock_outline_rounded),
                        suffixIcon: IconButton(
                          onPressed: () =>
                              setState(() => _hide = !_hide),
                          icon: Icon(
                            _hide
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            color: _muted,
                          ),
                        ),
                      ),
                      validator: (v) =>
                          (v == null || v.isEmpty)
                              ? 'Password wajib diisi'
                              : null,
                    ),
                    const SizedBox(height: 28),

                    SizedBox(
                      height: 54,
                      child: FilledButton(
                        onPressed: _busy ? null : _submit,
                        child: _busy
                            ? const SizedBox(
                                height: 21,
                                width: 21,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text('Masuk ke akun'),
                      ),
                    ),
                    const SizedBox(height: 23),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'Belum punya akun?',
                          style: TextStyle(
                            color: _muted,
                            fontSize: 13,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const RegisterScreen(),
                              ),
                            );
                          },
                          child: const Text('Daftar'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                    const Center(
                      child: Text(
                        'BARBERHOUSE  •  LOOK GOOD, FEEL GOOD',
                        style: TextStyle(
                          fontSize: 9,
                          color: _muted,
                          letterSpacing: 1.4,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _pass = TextEditingController();

  bool _busy = false;
  bool _hide = true;

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;

    setState(() => _busy = true);

    try {
      await context.read<AuthProvider>().register(
        _name.text.trim(),
        _email.text.trim(),
        _phone.text.trim(),
        _pass.text,
      );

      if (mounted) {
        Navigator.popUntil(context, (r) => r.isFirst);
      }
    } on ApiException catch (e) {
      if (mounted) snack(context, e.message, error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _pass.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Buat akun'),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(28, 18, 28, 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const _AuthHeader(
                      'Bergabung dan nikmati booking lebih mudah.',
                    ),
                    const SizedBox(height: 36),

                    const Text(
                      'Daftar sekarang',
                      style: TextStyle(
                        color: _ink,
                        fontSize: 23,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.6,
                      ),
                    ),
                    const SizedBox(height: 7),
                    const Text(
                      'Lengkapi informasi untuk membuat akun.',
                      style: TextStyle(
                        color: _muted,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 26),

                    const _FieldLabel('NAMA LENGKAP'),
                    const SizedBox(height: 9),
                    TextFormField(
                      controller: _name,
                      decoration: const InputDecoration(
                        hintText: 'Nama kamu',
                        prefixIcon: Icon(Icons.person_outline_rounded),
                      ),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty)
                              ? 'Nama wajib diisi'
                              : null,
                    ),
                    const SizedBox(height: 17),

                    const _FieldLabel('EMAIL'),
                    const SizedBox(height: 9),
                    TextFormField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        hintText: 'nama@email.com',
                        prefixIcon: Icon(Icons.mail_outline_rounded),
                      ),
                      validator: (v) =>
                          (v == null || !v.contains('@'))
                              ? 'Email tidak valid'
                              : null,
                    ),
                    const SizedBox(height: 17),

                    const _FieldLabel('NOMOR TELEPON'),
                    const SizedBox(height: 9),
                    TextFormField(
                      controller: _phone,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        hintText: '08xxxxxxxxxx',
                        prefixIcon: Icon(Icons.phone_outlined),
                      ),
                      validator: (v) =>
                          (v != null &&
                                  v.isNotEmpty &&
                                  !RegExp(r'^[0-9+]{8,15}$').hasMatch(v))
                              ? 'Nomor HP tidak valid'
                              : null,
                    ),
                    const SizedBox(height: 17),

                    const _FieldLabel('PASSWORD'),
                    const SizedBox(height: 9),
                    TextFormField(
                      controller: _pass,
                      obscureText: _hide,
                      decoration: InputDecoration(
                        hintText: 'Minimal 6 karakter',
                        prefixIcon: const Icon(Icons.lock_outline_rounded),
                        suffixIcon: IconButton(
                          onPressed: () =>
                              setState(() => _hide = !_hide),
                          icon: Icon(
                            _hide
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            color: _muted,
                          ),
                        ),
                      ),
                      validator: (v) =>
                          (v == null || v.length < 6)
                              ? 'Password minimal 6 karakter'
                              : null,
                    ),
                    const SizedBox(height: 28),

                    SizedBox(
                      height: 54,
                      child: FilledButton(
                        onPressed: _busy ? null : _submit,
                        child: _busy
                            ? const SizedBox(
                                height: 21,
                                width: 21,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text('Buat akun'),
                      ),
                    ),
                    const SizedBox(height: 15),
                    const Center(
                      child: Text(
                        'Dengan mendaftar, kamu siap tampil lebih rapi.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: _muted,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;

  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: _ink,
        fontSize: 10,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.1,
      ),
    );
  }
}

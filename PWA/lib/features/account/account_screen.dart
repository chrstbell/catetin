import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/app_theme.dart';
import '../../core/env.dart';
import '../../providers/app_providers.dart';
import '../../shared/widgets/otp_field.dart';

/// Halaman untuk mengubah nama tampilan, email, dan kata sandi.
///
/// Pergantian email dan kata sandi selalu dikonfirmasi lewat kode OTP yang
/// dikirim ke email, lalu kodenya dimasukkan ke kotak per digit.
class AccountScreen extends ConsumerStatefulWidget {
  const AccountScreen({super.key});

  @override
  ConsumerState<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends ConsumerState<AccountScreen>
    with WidgetsBindingObserver {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _nameBusy = false;
  bool _obscurePassword = true;

  bool _emailBusy = false;
  bool _emailCodeSent = false;
  String _emailTarget = '';
  String _emailCode = '';
  int _emailOtpKey = 0;
  Timer? _emailCooldownTimer;
  int _emailCooldown = 0;

  bool _passwordBusy = false;
  bool _passwordCodeSent = false;
  String _passwordTarget = '';
  String _passwordCode = '';
  int _passwordOtpKey = 0;
  Timer? _passwordCooldownTimer;
  int _passwordCooldown = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final profile = ref.read(profileProvider).value;
    _nameController.text = profile?.displayName ?? '';
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _emailCooldownTimer?.cancel();
    _passwordCooldownTimer?.cancel();
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Kalau pengguna mengonfirmasi lewat tautan di email, email di sesi
    // berubah tanpa OTP. Saat aplikasi dibuka lagi, samakan profil.
    if (state == AppLifecycleState.resumed) _syncEmailFromSession();
  }

  Future<void> _syncEmailFromSession() async {
    try {
      final session = _client.auth.currentSession;
      if (session == null) return;
      await _client.auth.refreshSession();
      final email = _client.auth.currentUser?.email ?? '';
      final profile = ref.read(profileProvider).value;
      if (email.isEmpty || email == profile?.email) return;
      await ref.read(profileRepositoryProvider).updateEmail(email);
      ref.invalidate(profileProvider);
      if (!mounted) return;
      setState(() => _emailCodeSent = false);
      _toast('Email diperbarui menjadi $email.');
    } catch (_) {
      // Abaikan: sesi mungkin belum diperbarui.
    }
  }

  SupabaseClient get _client => ref.read(supabaseProvider);

  String get _currentEmail =>
      ref.read(currentUserProvider)?.email ?? '';

  void _toast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  static bool _validEmail(String value) =>
      RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value);

  static bool _isRateLimit(AuthException error) {
    final message = error.message.toLowerCase();
    return message.contains('rate limit') || message.contains('too many');
  }

  void _startEmailCooldown([int seconds = 60]) {
    _emailCooldownTimer?.cancel();
    setState(() => _emailCooldown = seconds);
    _emailCooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        _emailCooldown = _emailCooldown > 0 ? _emailCooldown - 1 : 0;
        if (_emailCooldown == 0) timer.cancel();
      });
    });
  }

  void _startPasswordCooldown([int seconds = 60]) {
    _passwordCooldownTimer?.cancel();
    setState(() => _passwordCooldown = seconds);
    _passwordCooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        _passwordCooldown = _passwordCooldown > 0 ? _passwordCooldown - 1 : 0;
        if (_passwordCooldown == 0) timer.cancel();
      });
    });
  }

  Future<void> _saveName() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      _toast('Nama tampilan tidak boleh kosong.');
      return;
    }
    setState(() => _nameBusy = true);
    try {
      await ref.read(profileRepositoryProvider).updateDisplayName(name);
      ref.invalidate(profileProvider);
      _toast('Nama tampilan diperbarui.');
    } catch (error) {
      _toast('Gagal menyimpan nama: $error');
    } finally {
      if (mounted) setState(() => _nameBusy = false);
    }
  }

  Future<void> _requestEmailChange() async {
    final newEmail = _emailController.text.trim().toLowerCase();
    if (!_validEmail(newEmail)) {
      _toast('Format email belum benar.');
      return;
    }
    if (newEmail == _currentEmail.toLowerCase()) {
      _toast('Email barunya sama dengan yang sekarang.');
      return;
    }
    setState(() => _emailBusy = true);
    try {
      await _client.auth.updateUser(UserAttributes(email: newEmail));
      if (!mounted) return;
      setState(() {
        _emailCodeSent = true;
        _emailTarget = newEmail;
        _emailCode = '';
        _emailOtpKey++;
      });
      _startEmailCooldown();
      _toast('Kode dikirim ke $newEmail. Cek kotak masuk.');
    } on AuthException catch (error) {
      if (_isRateLimit(error)) _startEmailCooldown();
      _toast(_friendlyAuthMessage(error, fallback: 'Gagal mengirim kode.'));
    } catch (error) {
      _toast('Gagal mengirim kode: $error');
    } finally {
      if (mounted) setState(() => _emailBusy = false);
    }
  }

  Future<void> _verifyEmailChange(String code) async {
    if (_emailBusy) return;
    setState(() => _emailBusy = true);
    try {
      await _client.auth.verifyOTP(
        type: OtpType.emailChange,
        email: _emailTarget,
        token: code,
      );
      await ref.read(profileRepositoryProvider).updateEmail(_emailTarget);
      ref.invalidate(profileProvider);
      final updated = _emailTarget;
      if (!mounted) return;
      setState(() {
        _emailCodeSent = false;
        _emailCode = '';
        _emailController.clear();
      });
      _toast('Emailmu sudah diganti ke $updated.');
    } on AuthException catch (error) {
      _toast(
        _friendlyAuthMessage(error, fallback: 'Kode verifikasinya tidak cocok.'),
      );
    } catch (error) {
      _toast('Gagal memverifikasi kode: $error');
    } finally {
      if (mounted) setState(() => _emailBusy = false);
    }
  }

  Future<void> _requestPasswordChange() async {
    final password = _passwordController.text;
    if (password.length < 8) {
      _toast('Kata sandi minimal 8 karakter.');
      return;
    }
    if (password != _confirmController.text) {
      _toast('Kata sandi yang diulang belum sama.');
      return;
    }
    setState(() => _passwordBusy = true);
    try {
      await _client.auth.reauthenticate();
      if (!mounted) return;
      setState(() {
        _passwordCodeSent = true;
        _passwordTarget = password;
        _passwordCode = '';
        _passwordOtpKey++;
      });
      _startPasswordCooldown();
      _toast('Kode dikirim ke $_currentEmail. Cek kotak masuk.');
    } on AuthException catch (error) {
      if (_isRateLimit(error)) _startPasswordCooldown();
      _toast(_friendlyAuthMessage(error, fallback: 'Gagal mengirim kode.'));
    } catch (error) {
      _toast('Gagal mengirim kode: $error');
    } finally {
      if (mounted) setState(() => _passwordBusy = false);
    }
  }

  Future<void> _verifyPasswordChange(String code) async {
    if (_passwordBusy) return;
    setState(() => _passwordBusy = true);
    try {
      await _client.auth.updateUser(
        UserAttributes(
          email: _currentEmail,
          password: _passwordTarget,
          nonce: code,
        ),
      );
      if (!mounted) return;
      setState(() {
        _passwordCodeSent = false;
        _passwordCode = '';
        _passwordTarget = '';
        _passwordController.clear();
        _confirmController.clear();
      });
      _toast('Kata sandi sudah diperbarui.');
    } on AuthException catch (error) {
      _toast(
        _friendlyAuthMessage(error, fallback: 'Kode verifikasinya tidak cocok.'),
      );
    } catch (error) {
      _toast('Gagal memperbarui kata sandi: $error');
    } finally {
      if (mounted) setState(() => _passwordBusy = false);
    }
  }

  String _friendlyAuthMessage(AuthException error, {required String fallback}) {
    final message = error.message.toLowerCase();
    if (message.contains('rate limit') || message.contains('too many')) {
      return 'Batas kirim email tercapai. Pengirim bawaan hanya bisa '
          '2 email per jam. Tunggu ±1 jam, atau pasang SMTP sendiri di '
          'dashboard Supabase.';
    }
    if (message.contains('expired') || message.contains('invalid')) {
      return 'Kode salah atau sudah kedaluwarsa. Kirim ulang kodenya.';
    }
    if (message.contains('already') || message.contains('exists')) {
      return 'Email tersebut sudah dipakai akun lain.';
    }
    return '$fallback ${error.message}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final profile = ref.watch(profileProvider).value;
    final email = _currentEmail.isNotEmpty
        ? _currentEmail
        : profile?.email ?? 'Belum ada email';

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: AppTheme.usesSystemTint(context)
                    ? theme.colorScheme.primaryContainer
                    : AppPalette.blueSoft,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(
                Icons.manage_accounts_rounded,
                color: AppTheme.usesSystemTint(context)
                    ? theme.colorScheme.onPrimaryContainer
                    : AppPalette.blue,
                size: 21,
              ),
            ),
            const SizedBox(width: 11),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Akun & keamanan', style: theme.textTheme.titleLarge),
                Text(
                  'Profil, email, dan kata sandi',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
          children: [
            _CardSection(
              icon: Icons.person_rounded,
              iconBackground: AppPalette.blueSoft,
              iconColor: AppPalette.blue,
              title: 'Nama tampilan',
              subtitle: 'Nama yang muncul di beranda dan widget.',
              children: [
                TextField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(
                    labelText: 'Nama tampilan',
                    hintText: 'Nama kamu',
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: _nameBusy ? null : _saveName,
                  child: _nameBusy
                      ? const _ButtonSpinner()
                      : const Text('Simpan nama'),
                ),
              ],
            ),
            const SizedBox(height: 14),
            _CardSection(
              icon: Icons.alternate_email_rounded,
              iconBackground: AppPalette.lilacSoft,
              iconColor: AppPalette.lilac,
              title: 'Email',
              subtitle: 'Email dipakai untuk masuk dan menerima kode.',
              children: [
                _CurrentValue(label: 'Email saat ini', value: email),
                const SizedBox(height: 12),
                TextField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  autocorrect: false,
                  decoration: const InputDecoration(
                    labelText: 'Email baru',
                    hintText: 'nama@email.com',
                  ),
                ),
                if (_emailCodeSent) ...[
                  const SizedBox(height: 14),
                  _OtpNotice(
                    message:
                        'Masukkan ${Env.otpLength} digit kode dari email baru. '
                        'Kalau emailnya berisi tautan, buka tautannya, lalu '
                        'balik ke aplikasi ini.',
                  ),
                  const SizedBox(height: 12),
                  OtpField(
                    key: ValueKey('email-otp-$_emailOtpKey'),
                    length: Env.otpLength,
                    enabled: !_emailBusy,
                    onChanged: (value) => _emailCode = value,
                    onCompleted: _verifyEmailChange,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextButton(
                          onPressed: _emailBusy || _emailCooldown > 0
                              ? null
                              : _requestEmailChange,
                          child: Text(
                            _emailCooldown > 0
                                ? 'Tunggu $_emailCooldown dtk'
                                : 'Kirim ulang',
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: FilledButton(
                          onPressed: _emailBusy
                              ? null
                              : () => _verifyEmailFromButton(),
                          child: _emailBusy
                              ? const _ButtonSpinner()
                              : const Text('Verifikasi'),
                        ),
                      ),
                    ],
                  ),
                ] else ...[
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: _emailBusy || _emailCooldown > 0
                        ? null
                        : _requestEmailChange,
                    child: _emailBusy
                        ? const _ButtonSpinner()
                        : Text(
                            _emailCooldown > 0
                                ? 'Tunggu $_emailCooldown dtk'
                                : 'Kirim kode ke email baru',
                          ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 14),
            _CardSection(
              icon: Icons.lock_rounded,
              iconBackground: AppPalette.mintSoft,
              iconColor: AppPalette.mintInk,
              title: 'Kata sandi',
              subtitle: 'Minimal 8 karakter. Kode dikirim ke email.',
              children: [
                TextField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  autocorrect: false,
                  enableSuggestions: false,
                  decoration: InputDecoration(
                    labelText: 'Kata sandi baru',
                    suffixIcon: IconButton(
                      onPressed: () => setState(
                        () => _obscurePassword = !_obscurePassword,
                      ),
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_rounded
                            : Icons.visibility_off_rounded,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _confirmController,
                  obscureText: _obscurePassword,
                  autocorrect: false,
                  enableSuggestions: false,
                  decoration: const InputDecoration(
                    labelText: 'Ulangi kata sandi baru',
                  ),
                ),
                if (_passwordCodeSent) ...[
                  const SizedBox(height: 14),
                  _OtpNotice(
                    message:
                        'Masukkan ${Env.otpLength} digit kode yang dikirim ke '
                        '$_currentEmail.',
                  ),
                  const SizedBox(height: 12),
                  OtpField(
                    key: ValueKey('password-otp-$_passwordOtpKey'),
                    length: Env.otpLength,
                    enabled: !_passwordBusy,
                    onChanged: (value) => _passwordCode = value,
                    onCompleted: _verifyPasswordChange,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextButton(
                          onPressed: _passwordBusy || _passwordCooldown > 0
                              ? null
                              : _requestPasswordChange,
                          child: Text(
                            _passwordCooldown > 0
                                ? 'Tunggu $_passwordCooldown dtk'
                                : 'Kirim ulang',
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: FilledButton(
                          onPressed: _passwordBusy
                              ? null
                              : () => _verifyPasswordFromButton(),
                          child: _passwordBusy
                              ? const _ButtonSpinner()
                              : const Text('Simpan kata sandi'),
                        ),
                      ),
                    ],
                  ),
                ] else ...[
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: _passwordBusy || _passwordCooldown > 0
                        ? null
                        : _requestPasswordChange,
                    child: _passwordBusy
                        ? const _ButtonSpinner()
                        : Text(
                            _passwordCooldown > 0
                                ? 'Tunggu $_passwordCooldown dtk'
                                : 'Kirim kode verifikasi',
                          ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _verifyEmailFromButton() {
    if (_emailCode.length < Env.otpLength) {
      _toast('Masukkan ${Env.otpLength} digit kode dulu.');
      return;
    }
    _verifyEmailChange(_emailCode);
  }

  void _verifyPasswordFromButton() {
    if (_passwordCode.length < Env.otpLength) {
      _toast('Masukkan ${Env.otpLength} digit kode dulu.');
      return;
    }
    _verifyPasswordChange(_passwordCode);
  }
}class _CardSection extends StatelessWidget {
  const _CardSection({
    required this.icon,
    required this.iconBackground,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.children,
  });

  final IconData icon;
  final Color iconBackground;
  final Color iconColor;
  final String title;
  final String subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: iconBackground,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, color: iconColor, size: 21),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: theme.textTheme.titleMedium),
                      Text(
                        subtitle,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _CurrentValue extends StatelessWidget {
  const _CurrentValue({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHigh.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _OtpNotice extends StatelessWidget {
  const _OtpNotice({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final systemTint = AppTheme.usesSystemTint(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: systemTint ? scheme.primaryContainer : AppPalette.blueTint,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.mark_email_read_rounded,
            size: 18,
            color: systemTint
                ? scheme.onPrimaryContainer
                : AppPalette.blueInk,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodySmall?.copyWith(
                color: systemTint
                    ? scheme.onPrimaryContainer
                    : AppPalette.blueInk,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ButtonSpinner extends StatelessWidget {
  const _ButtonSpinner();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: 20,
      height: 20,
      child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white),
    );
  }
}

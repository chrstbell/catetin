import 'dart:math' as math;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/app_theme.dart';
import '../../data/notifications/push_service.dart';
import '../../providers/app_providers.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isRegister = false;
  bool _obscure = true;
  bool _loading = false;
  bool _googleLoading = false;
  String? _error;
  String? _info;

  @override
  void initState() {
    super.initState();
    for (final controller in [
      _nameController,
      _emailController,
      _passwordController,
    ]) {
      controller.addListener(_clearErrorOnEdit);
    }
  }

  void _clearErrorOnEdit() {
    if (_error != null) setState(() => _error = null);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    if (!email.contains('@') || email.length < 5) {
      setState(() => _error = 'Emailnya belum benar, coba cek lagi ya.');
      return;
    }
    if (password.length < 6) {
      setState(() => _error = 'Kata sandi mesti 6 karakter atau lebih.');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
      _info = null;
    });

    try {
      final auth = ref.read(authRepositoryProvider);
      if (_isRegister) {
        final result = await auth.signUp(
          email: email,
          password: password,
          displayName: _nameController.text,
        );
        if (result.needsEmailConfirmation) {
          setState(() {
            _isRegister = false;
            _info =
                'Akun sudah jadi. Cek email untuk konfirmasi, lalu masuk ya.';
            _loading = false;
          });
          return;
        }
      } else {
        await auth.signIn(email: email, password: password);
      }
      await PushService.init(ref.read(supabaseProvider));
      if (mounted) setState(() => _loading = false);
    } on AuthException catch (error) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = error.message;
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = error.toString();
        });
      }
    }
  }

  Future<void> _signInWithGoogle() async {
    setState(() {
      _googleLoading = true;
      _error = null;
      _info = null;
    });
    try {
      // Kembali ke halaman ini (termasuk subpath GitHub Pages) setelah
      // memilih akun Google. URL ini harus terdaftar di Redirect URLs Supabase.
      final redirect = '${Uri.base.origin}${Uri.base.path}';
      final launched = await ref
          .read(authRepositoryProvider)
          .signInWithGoogle(redirectTo: redirect);
      if (!mounted) return;
      setState(() {
        _googleLoading = false;
        if (!launched) {
          _error = 'Halaman masuk Google tidak bisa dibuka. Coba lagi ya.';
        }
      });
    } on AuthException catch (error) {
      if (!mounted) return;
      setState(() {
        _googleLoading = false;
        _error = error.message;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _googleLoading = false;
        _error = 'Masuk dengan Google gagal: $error';
      });
    }
  }

  Future<void> _resetPassword() async {
    final email = _emailController.text.trim();
    if (!email.contains('@')) {
      setState(() => _error = 'Isi emailmu dulu ya, biar link reset bisa dikirim.');
      return;
    }
    try {
      await ref.read(authRepositoryProvider).sendPasswordReset(email);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Link reset sudah dikirim. Cek emailmu ya.')),
      );
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = 'Link reset gagal dikirim: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final googleEnabled =
        kIsWeb &&
        (ref.watch(oauthProvidersProvider).value?.contains('google') ?? false);
    return Scaffold(
      body: Stack(
        children: [
          const Positioned(
            top: -70,
            right: -60,
            child: _SoftCircle(size: 210, color: AppPalette.blueSoft),
          ),
          const Positioned(
            top: 160,
            left: -64,
            child: _SoftCircle(size: 150, color: AppPalette.lilacSoft),
          ),
          const Positioned(
            top: 82,
            right: 54,
            child: Icon(
              Icons.auto_awesome_rounded,
              color: AppPalette.blue,
              size: 20,
            ),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(22, 20, 22, 24),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight - 44,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _Header(isRegister: _isRegister),
                        const SizedBox(height: 26),
                        Container(
                          padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surface,
                            borderRadius: BorderRadius.circular(28),
                            border: Border.all(
                              color: theme.colorScheme.outlineVariant.withValues(
                                alpha: 0.5,
                              ),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppPalette.navy.withValues(alpha: 0.07),
                                blurRadius: 30,
                                offset: const Offset(0, 16),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                _isRegister
                                    ? 'Buat akun baru'
                                    : 'Hai, selamat datang!',
                                style: theme.textTheme.titleLarge,
                              ),
                              const SizedBox(height: 3),
                              Text(
                                _isRegister
                                    ? 'Satu akun, bisa dipakai di semua perangkatmu.'
                                    : 'Masuk dulu, biar catatanmu tetap nyambung.',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 18),
                              if (_isRegister) ...[
                                TextField(
                                  controller: _nameController,
                                  textCapitalization: TextCapitalization.words,
                                  decoration: const InputDecoration(
                                    labelText: 'Nama panggilan',
                                    prefixIcon: Icon(
                                      Icons.face_rounded,
                                      size: 20,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 11),
                              ],
                              TextField(
                                controller: _emailController,
                                keyboardType: TextInputType.emailAddress,
                                autocorrect: false,
                                decoration: const InputDecoration(
                                  labelText: 'Email',
                                  prefixIcon: Icon(
                                    Icons.mail_outline_rounded,
                                    size: 20,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 11),
                              TextField(
                                controller: _passwordController,
                                obscureText: _obscure,
                                decoration: InputDecoration(
                                  labelText: 'Kata sandi',
                                  prefixIcon: const Icon(
                                    Icons.lock_outline_rounded,
                                    size: 20,
                                  ),
                                  suffixIcon: IconButton(
                                    onPressed: () =>
                                        setState(() => _obscure = !_obscure),
                                    icon: Icon(
                                      _obscure
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined,
                                      size: 20,
                                    ),
                                  ),
                                ),
                              ),
                              if (_error != null) ...[
                                const SizedBox(height: 12),
                                _MessageBox(
                                  message: _error!,
                                  color: AppPalette.dangerSoft,
                                  // Kotak peringatan selalu pink terang, jadi
                                  // teksnya pakai merah tua tetap (bukan
                                  // onErrorContainer mode gelap yang ikut terang).
                                  textColor: AppPalette.dangerInk,
                                  icon: Icons.error_outline_rounded,
                                ),
                              ],
                              if (_info != null) ...[
                                const SizedBox(height: 12),
                                _MessageBox(
                                  message: _info!,
                                  color: AppPalette.mintSoft,
                                  textColor: AppPalette.mintInk,
                                  icon: Icons.mark_email_read_outlined,
                                ),
                              ],
                              const SizedBox(height: 16),
                              FilledButton(
                                onPressed: (_loading || _googleLoading)
                                    ? null
                                    : _submit,
                                child: _loading
                                    ? SizedBox(
                                        width: 22,
                                        height: 22,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2.4,
                                          color: Colors.white,
                                        ),
                                      )
                                    : Text(_isRegister ? 'Daftar' : 'Masuk'),
                              ),
                              if (googleEnabled) ...[
                                const SizedBox(height: 14),
                                Row(
                                  children: [
                                    const Expanded(child: Divider(height: 1)),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                      ),
                                      child: Text(
                                        'atau',
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                              color: theme
                                                  .colorScheme
                                                  .onSurfaceVariant,
                                              fontWeight: FontWeight.w600,
                                            ),
                                      ),
                                    ),
                                    const Expanded(child: Divider(height: 1)),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                OutlinedButton(
                                  onPressed: (_loading || _googleLoading)
                                      ? null
                                      : _signInWithGoogle,
                                  child: _googleLoading
                                      ? const SizedBox(
                                          width: 22,
                                          height: 22,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2.4,
                                          ),
                                        )
                                      : const Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            _GoogleLogo(size: 19),
                                            SizedBox(width: 10),
                                            Flexible(
                                              child: Text(
                                                'Lanjut dengan Google',
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ],
                                        ),
                                ),
                              ],
                              const SizedBox(height: 4),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    _isRegister
                                        ? 'Sudah punya akun?'
                                        : 'Belum punya akun?',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: _loading
                                        ? null
                                        : () {
                                            setState(() {
                                              _isRegister = !_isRegister;
                                              _error = null;
                                              _info = null;
                                            });
                                          },
                                    style: TextButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 7,
                                      ),
                                      minimumSize: const Size(0, 36),
                                      tapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                    ),
                                    child: Text(
                                      _isRegister ? 'Masuk' : 'Daftar',
                                    ),
                                  ),
                                ],
                              ),
                              if (!_isRegister)
                                Center(
                                  child: TextButton(
                                    onPressed: _loading ? null : _resetPassword,
                                    style: TextButton.styleFrom(
                                      foregroundColor: theme
                                          .colorScheme
                                          .onSurfaceVariant,
                                      minimumSize: const Size(0, 34),
                                      tapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                    ),
                                    child: const Text(
                                      'Lupa kata sandi?',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.lock_rounded,
                              size: 13,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                'Datamu aman dan hanya bisa diakses olehmu.',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.isRegister});

  final bool isRegister;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Column(
      children: [
        Container(
          height: 158,
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: AppPalette.heroGradient(theme.brightness),
            ),
            borderRadius: BorderRadius.circular(30),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(30),
            child: Stack(
              children: [
                Positioned(
                  right: -38,
                  top: -52,
                  child: Container(
                    width: 150,
                    height: 150,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(
                        alpha: isDark ? 0.06 : 0.5,
                      ),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Positioned(
                  left: -30,
                  bottom: -56,
                  child: Container(
                    width: 128,
                    height: 128,
                    decoration: BoxDecoration(
                      color: AppPalette.blue.withValues(
                        alpha: isDark ? 0.18 : 0.08,
                      ),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Positioned(
                  left: 34,
                  top: 34,
                  child: Icon(
                    Icons.auto_awesome_rounded,
                    size: 17,
                    color: (isDark ? Colors.white : AppPalette.blueInk)
                        .withValues(alpha: 0.45),
                  ),
                ),
                Positioned(
                  right: 38,
                  bottom: 34,
                  child: Icon(
                    Icons.auto_awesome_rounded,
                    size: 11,
                    color: (isDark ? Colors.white : AppPalette.blueInk)
                        .withValues(alpha: 0.35),
                  ),
                ),
                Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(28),
                    child: Image.asset(
                      'assets/branding/catetin_icon.png',
                      width: 112,
                      height: 112,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text.rich(
          TextSpan(
            children: [
              const TextSpan(text: 'Catet'),
              TextSpan(
                text: 'in',
                style: TextStyle(color: theme.colorScheme.primary),
              ),
            ],
          ),
          textAlign: TextAlign.center,
          style: theme.textTheme.displaySmall?.copyWith(fontSize: 32),
        ),
        const SizedBox(height: 2),
        Text(
          isRegister
              ? 'Mulai catat, biar bulanmu lebih tenang.'
              : 'Catat kecilnya, biar bulannya tenang.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _SoftCircle extends StatelessWidget {
  const _SoftCircle({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _MessageBox extends StatelessWidget {
  const _MessageBox({
    required this.message,
    required this.color,
    required this.textColor,
    required this.icon,
  });

  final String message;
  final Color color;
  final Color textColor;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: textColor),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: textColor, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

/// Logo "G" Google berwarna, digambar sendiri supaya tidak perlu aset tambahan.
class _GoogleLogo extends StatelessWidget {
  const _GoogleLogo({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _GoogleLogoPainter()),
    );
  }
}

class _GoogleLogoPainter extends CustomPainter {
  static const _red = Color(0xFFEA4335);
  static const _yellow = Color(0xFFFBBC05);
  static const _green = Color(0xFF34A853);
  static const _blue = Color(0xFF4285F4);

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.shortestSide * 0.2;
    final radius = (size.shortestSide - stroke) / 2;
    final center = Offset(size.width / 2, size.height / 2);
    final rect = Rect.fromCircle(center: center, radius: radius);

    Paint paint(Color color) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;

    double rad(double degrees) => degrees * math.pi / 180;

    // Busur: merah (atas), kuning (kiri), hijau (bawah), biru (kanan).
    canvas.drawArc(rect, rad(-135), rad(85), false, paint(_red));
    canvas.drawArc(rect, rad(135), rad(90), false, paint(_yellow));
    canvas.drawArc(rect, rad(45), rad(90), false, paint(_green));
    canvas.drawArc(rect, rad(0), rad(45), false, paint(_blue));

    // Batang mendatar khas huruf G.
    final bar = Paint()..color = _blue;
    canvas.drawRect(
      Rect.fromLTWH(
        center.dx - size.width * 0.02,
        center.dy - stroke / 2,
        size.width / 2 + size.width * 0.02,
        stroke,
      ),
      bar,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

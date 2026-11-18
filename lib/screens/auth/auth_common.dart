import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../app_state.dart';
import '../../config.dart';
import '../../l10n/strings.dart';
import '../../services/local_auth.dart';
import '../../services/supabase_repository.dart';
import '../splash_screen.dart';

final _emailRe = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

String? validateEmail(S s, String? v) {
  final t = v?.trim() ?? '';
  if (t.isEmpty) return s.requiredField;
  if (!_emailRe.hasMatch(t)) return s.invalidEmail;
  return null;
}

String? validatePassword(S s, String? v) {
  if (v == null || v.isEmpty) return s.requiredField;
  if (v.length < 6) return s.passwordTooShort;
  return null;
}

/// Đổi lỗi Supabase Auth thành câu dễ hiểu cho người dùng.
String authErrorMessage(S s, Object e) {
  if (e is LocalAuthException) {
    return switch (e.code) {
      LocalAuthError.invalidCredentials => s.errInvalidCredentials,
      LocalAuthError.userExists => s.errUserExists,
      LocalAuthError.weakPassword => s.passwordTooShort,
    };
  }
  if (e is AuthException) {
    final code = e.code ?? '';
    final msg = e.message.toLowerCase();
    if (code == 'invalid_credentials' || msg.contains('invalid login')) return s.errInvalidCredentials;
    if (code == 'email_not_confirmed' || msg.contains('not confirmed')) return s.errEmailNotConfirmed;
    if (code == 'user_already_exists' || msg.contains('already registered')) return s.errUserExists;
    if (code == 'weak_password') return s.errWeakPassword;
    if (e is AuthRetryableFetchException) return s.errNetwork;
    return s.errGeneric(e.message);
  }
  final text = e.toString();
  if (text.contains('SocketException') || text.contains('ClientException') || text.contains('Failed host lookup')) {
    return s.errNetwork;
  }
  return s.errGeneric(text);
}

/// Khung chung của hai màn đăng nhập / đăng ký: phong cảnh phía trên, logo nổi,
/// tiêu đề căn trái và form bên dưới.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.children,
    this.showBack = false,
  });

  final String title;
  final String subtitle;
  final List<Widget> children;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final headerHeight = (MediaQuery.sizeOf(context).height * 0.3).clamp(180.0, 280.0);

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(
              height: headerHeight,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(36)),
                      child: const _BrandHeader(),
                    ),
                  ),
                  if (showBack)
                    SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: IconButton.filledTonal(
                          style: IconButton.styleFrom(backgroundColor: Colors.white.withValues(alpha: 0.75)),
                          color: const Color(0xFF1F2A44),
                          icon: const BackButtonIcon(),
                          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                          onPressed: () => Navigator.maybePop(context),
                        ),
                      ),
                    ),
                  const Positioned(left: 0, right: 0, bottom: -36, child: Center(child: AppLogo(size: 76))),
                ],
              ),
            ),
            const SizedBox(height: 52),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(title, textAlign: TextAlign.center, style: text.headlineMedium),
                      const SizedBox(height: 6),
                      Text(
                        subtitle,
                        textAlign: TextAlign.center,
                        style: text.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                      const SizedBox(height: 28),
                      ...children,
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    required this.controller,
    required this.label,
    this.validator,
    this.enabled = true,
    this.textInputAction,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String label;
  final FormFieldValidator<String>? validator;
  final bool enabled;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) => TextFormField(
        controller: widget.controller,
        enabled: widget.enabled,
        obscureText: _hidden,
        validator: widget.validator,
        textInputAction: widget.textInputAction,
        onFieldSubmitted: widget.onSubmitted,
        autofillHints: const [AutofillHints.password],
        decoration: InputDecoration(
          labelText: widget.label,
          prefixIcon: const Icon(Icons.lock_outline),
          suffixIcon: IconButton(
            icon: Icon(_hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined),
            onPressed: () => setState(() => _hidden = !_hidden),
          ),
        ),
      );
}

class AuthMessage extends StatelessWidget {
  const AuthMessage({super.key, required this.text, this.isError = true});

  final String text;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isError ? scheme.errorContainer : scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(isError ? Icons.error_outline : Icons.mark_email_read_outlined,
              color: isError ? scheme.onErrorContainer : scheme.onSecondaryContainer),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text,
                style: TextStyle(color: isError ? scheme.onErrorContainer : scheme.onSecondaryContainer)),
          ),
        ],
      ),
    );
  }
}

/// Nút "Tiếp tục với Google / Facebook" + đường phân cách "hoặc dùng email".
class SocialSignInButtons extends StatefulWidget {
  const SocialSignInButtons({super.key, required this.onError});

  final ValueChanged<String> onError;

  @override
  State<SocialSignInButtons> createState() => _SocialSignInButtonsState();
}

class _SocialSignInButtonsState extends State<SocialSignInButtons> {
  OAuthProvider? _busy;

  Future<void> _signIn(OAuthProvider provider) async {
    final s = S.of(context);
    final repo = AppScope.read(context).repo;
    if (repo is! SupabaseRepository) {
      widget.onError(s.oauthNeedsSetup);
      return;
    }
    setState(() => _busy = provider);
    try {
      // Mở trang đăng nhập của Google/Facebook; RootGate tự chuyển màn khi xong.
      await repo.signInWithProvider(provider);
    } catch (e) {
      widget.onError(authErrorMessage(s, e));
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final scheme = Theme.of(context).colorScheme;
    final available = AppScope.of(context).repo.supportsSocialSignIn;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SocialButton(
          logo: const _GoogleLogo(),
          label: s.continueWithGoogle,
          busy: _busy == OAuthProvider.google,
          onTap: available && _busy == null ? () => _signIn(OAuthProvider.google) : null,
        ),
        if (AppConfig.facebookLogin) ...[
          const SizedBox(height: 10),
          _SocialButton(
            logo: const _FacebookLogo(),
            label: s.continueWithFacebook,
            busy: _busy == OAuthProvider.facebook,
            onTap: available && _busy == null ? () => _signIn(OAuthProvider.facebook) : null,
          ),
        ],
        if (!available)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              s.socialNeedsServer,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
            ),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Row(
            children: [
              const Expanded(child: Divider()),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(s.orUseEmail, style: TextStyle(color: scheme.onSurfaceVariant)),
              ),
              const Expanded(child: Divider()),
            ],
          ),
        ),
      ],
    );
  }
}

class _SocialButton extends StatelessWidget {
  const _SocialButton({required this.logo, required this.label, required this.onTap, this.busy = false});

  final Widget logo;
  final String label;
  final VoidCallback? onTap;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(54),
        backgroundColor: dark ? scheme.surfaceContainerHigh : Colors.white,
        foregroundColor: scheme.onSurface,
        side: BorderSide(color: scheme.outlineVariant),
      ),
      onPressed: onTap,
      child: Row(
        children: [
          SizedBox.square(
            dimension: 22,
            child: busy ? const CircularProgressIndicator(strokeWidth: 2) : logo,
          ),
          Expanded(child: Text(label, textAlign: TextAlign.center)),
          const SizedBox(width: 22),
        ],
      ),
    );
  }
}

class _FacebookLogo extends StatelessWidget {
  const _FacebookLogo();

  @override
  Widget build(BuildContext context) => Container(
        decoration: const BoxDecoration(color: Color(0xFF1877F2), shape: BoxShape.circle),
        alignment: Alignment.bottomCenter,
        child: const Text(
          'f',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            height: 1.15,
            fontWeight: FontWeight.w800,
            fontFamily: 'Arial',
          ),
        ),
      );
}

class _GoogleLogo extends StatelessWidget {
  const _GoogleLogo();

  @override
  Widget build(BuildContext context) => CustomPaint(painter: _GooglePainter());
}

/// Chữ "G" bốn màu của Google, vẽ bằng các cung tròn.
class _GooglePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.2;
    final r = (size.width - stroke) / 2;
    final c = size.center(Offset.zero);
    final rect = Rect.fromCircle(center: c, radius: r);
    double rad(double deg) => deg * pi / 180;
    Paint p(Color color) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;

    canvas.drawArc(rect, rad(205), rad(115), false, p(const Color(0xFFEA4335))); // đỏ
    canvas.drawArc(rect, rad(150), rad(55), false, p(const Color(0xFFFBBC05))); // vàng
    canvas.drawArc(rect, rad(40), rad(110), false, p(const Color(0xFF34A853))); // xanh lá
    canvas.drawArc(rect, rad(0), rad(40), false, p(const Color(0xFF4285F4))); // xanh dương
    canvas.drawRect(
      Rect.fromLTWH(c.dx, c.dy - stroke / 2, r + stroke / 2, stroke),
      Paint()..color = const Color(0xFF4285F4),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Thông báo gửi từ màn Đăng ký về màn Đăng nhập ("Đăng ký thành công…")
/// kèm email để điền sẵn. Dùng ValueNotifier để vẫn hiện được kể cả khi màn
/// đăng ký bị đóng tự động.
final authNotice = ValueNotifier<({String message, String? email})?>(null);

/// Nền đầu trang đăng nhập/đăng ký: dải màu thương hiệu (cùng tông với logo),
/// điểm vài vòng tròn mờ và đường lộ trình chấm chấm — gọn, không dùng ảnh chụp.
class _BrandHeader extends StatelessWidget {
  const _BrandHeader();

  @override
  Widget build(BuildContext context) => const DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFF7A45), Color(0xFFE9505E), Color(0xFFD6336C)],
          ),
        ),
        child: CustomPaint(painter: _RoutePainter(), size: Size.infinite),
      );
}

class _RoutePainter extends CustomPainter {
  const _RoutePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final soft = Paint()..color = Colors.white.withValues(alpha: 0.10);
    canvas.drawCircle(Offset(size.width * 0.88, size.height * 0.18), size.height * 0.42, soft);
    canvas.drawCircle(Offset(size.width * 0.06, size.height * 0.95), size.height * 0.35, soft);

    // Đường lộ trình chấm chấm nối 3 điểm dừng.
    final path = Path()
      ..moveTo(size.width * 0.12, size.height * 0.62)
      ..cubicTo(size.width * 0.32, size.height * 0.20, size.width * 0.55, size.height * 0.80, size.width * 0.86, size.height * 0.44);
    final dash = Paint()
      ..color = Colors.white.withValues(alpha: 0.55)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    for (final metric in path.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 16) {
        canvas.drawPath(metric.extractPath(d, d + 7), dash);
      }
    }
    final dot = Paint()..color = Colors.white.withValues(alpha: 0.9);
    for (final t in [0.0, 0.5, 1.0]) {
      final m = path.computeMetrics().first;
      final pos = m.getTangentForOffset(m.length * t)!.position;
      canvas.drawCircle(pos, 7, dot);
      canvas.drawCircle(pos, 12, Paint()..color = Colors.white.withValues(alpha: 0.25));
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

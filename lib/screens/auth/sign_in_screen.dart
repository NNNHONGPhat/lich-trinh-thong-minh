import 'package:material_ui/material_ui.dart';

import '../../app_state.dart';
import '../../l10n/strings.dart';
import '../../services/local_repository.dart';
import 'auth_common.dart';
import 'sign_up_screen.dart';

/// Đăng nhập bằng email / mật khẩu (luôn dùng được: tài khoản trên máy hoặc
/// Supabase), Google (khi có máy chủ), hoặc dùng thử không cần tài khoản.
class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;
  String? _info;

  @override
  void initState() {
    super.initState();
    authNotice.addListener(_showNotice);
    _showNotice();
  }

  /// Nhận thông báo từ màn Đăng ký: hiện "Đăng ký thành công" và điền sẵn email.
  void _showNotice() {
    final notice = authNotice.value;
    if (notice == null) return;
    authNotice.value = null;
    if (notice.email != null) _email.text = notice.email!;
    _password.clear();
    if (mounted) {
      setState(() {
        _info = notice.isError ? null : notice.message;
        _error = notice.isError ? notice.message : null;
      });
    }
  }

  @override
  void dispose() {
    authNotice.removeListener(_showNotice);
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    final s = S.of(context);
    setState(() {
      _busy = true;
      _error = null;
      _info = null;
    });
    try {
      await action();
      // Thành công: RootGate nghe sự kiện đăng nhập và tự chuyển màn.
    } catch (e) {
      if (mounted) setState(() => _error = authErrorMessage(s, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _signIn() async {
    if (!_form.currentState!.validate()) return;
    final repo = AppScope.read(context).repo;
    await _run(() => repo.signInWithEmail(_email.text, _password.text));
  }

  Future<void> _forgotPassword() async {
    final s = S.of(context);
    final email = _email.text.trim();
    if (validateEmail(s, email) != null) {
      setState(() {
        _error = s.enterEmailFirst;
        _info = null;
      });
      return;
    }
    final repo = AppScope.read(context).repo;
    await _run(() async {
      await repo.resetPassword(email);
      if (mounted) setState(() => _info = s.resetSent(email));
    });
    if (_info == null || !mounted) return;
    final code = await _askResetCode(s, email);
    if (code == null || code.isEmpty || !mounted) return;
    await _run(() => repo.verifyResetCode(email, code));
  }

  /// Nhập mã trong email. Đóng hộp này nếu muốn dùng link trong email.
  Future<String?> _askResetCode(S s, String email) {
    var code = '';
    return showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(s.resetCodeTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(s.resetCodeBody(email)),
            const SizedBox(height: 12),
            TextField(
              key: const ValueKey('reset-code'),
              keyboardType: TextInputType.number,
              autofillHints: const [AutofillHints.oneTimeCode],
              decoration: InputDecoration(labelText: s.resetCode),
              onChanged: (v) => code = v.trim(),
              onSubmitted: (_) => Navigator.pop(c, code),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: Text(s.useEmailLink)),
          FilledButton(onPressed: () => Navigator.pop(c, code), child: Text(s.confirmCode)),
        ],
      ),
    );
  }

  Future<void> _openSignUp() =>
      Navigator.push<void>(context, MaterialPageRoute(builder: (_) => const SignUpScreen()));

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final repo = AppScope.of(context).repo;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return AuthScaffold(
      title: s.welcomeBack,
      subtitle: s.signInSubtitle,
      children: [
        if (_error != null) AuthMessage(text: _error!),
        if (_info != null) AuthMessage(text: _info!, isError: false),
        SocialSignInButtons(
          onError: (m) => setState(() {
            _error = m;
            _info = null;
          }),
        ),
        Form(
          key: _form,
          child: AutofillGroup(
            child: Column(
              children: [
                TextFormField(
                  controller: _email,
                  enabled: !_busy,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.email],
                  validator: (v) => validateEmail(s, v),
                  decoration: InputDecoration(labelText: s.email, prefixIcon: const Icon(Icons.mail_outline)),
                ),
                const SizedBox(height: 16),
                PasswordField(
                  controller: _password,
                  label: s.password,
                  enabled: !_busy,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _signIn(),
                  validator: (v) => (v == null || v.isEmpty) ? s.requiredField : null,
                ),
              ],
            ),
          ),
        ),
        if (repo.supportsPasswordReset)
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(onPressed: _busy ? null : _forgotPassword, child: Text(s.forgotPassword)),
          ),
        const SizedBox(height: 16),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54)),
          onPressed: _busy ? null : _signIn,
          child: _busy
              ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
              : Text(s.signIn),
        ),
        const SizedBox(height: 12),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(s.noAccount),
            TextButton(onPressed: _busy ? null : _openSignUp, child: Text(s.signUp)),
          ],
        ),
        if (repo.supportsGuest)
          TextButton(
            onPressed: _busy ? null : () => _run(repo.continueAsGuest),
            child: Text(s.continueAsGuest),
          ),
        if (repo is LocalRepository)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.phone_android_rounded, size: 16, color: scheme.onSurfaceVariant),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    s.localAccountNote,
                    style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant, height: 1.4),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

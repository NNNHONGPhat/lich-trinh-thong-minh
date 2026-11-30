import 'package:material_ui/material_ui.dart';

import '../../app_state.dart';
import '../../l10n/strings.dart';
import '../../services/repository.dart';
import 'auth_common.dart';

/// Đăng ký tài khoản. Nếu Supabase bật xác nhận email, màn này đóng lại và
/// trả về thông báo để màn đăng nhập hiển thị.
class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _signUp() async {
    final s = S.of(context);
    if (!_form.currentState!.validate()) return;
    final repo = AppScope.read(context).repo;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final email = _email.text.trim().toLowerCase();
      final result = await repo.signUpWithEmail(_email.text, _password.text);
      // Quay về màn Đăng nhập, báo thành công và điền sẵn email.
      authNotice.value = (
        message: result == SignUpResult.confirmEmail ? s.confirmEmailSent : s.signUpSuccess,
        email: email,
        isError: false,
      );
      if (mounted && Navigator.canPop(context)) Navigator.pop(context);
    } catch (e) {
      if (mounted) setState(() => _error = authErrorMessage(s, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return AuthScaffold(
      showBack: true,
      title: s.createAccount,
      subtitle: s.signUpSubtitle,
      children: [
        if (_error != null) AuthMessage(text: _error!),
        SocialSignInButtons(onError: (m) => setState(() => _error = m)),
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
                  decoration: InputDecoration(
                    labelText: s.email,
                    prefixIcon: const Icon(Icons.mail_outline),
                  ),
                ),
                const SizedBox(height: 16),
                PasswordField(
                  controller: _password,
                  label: s.password,
                  enabled: !_busy,
                  textInputAction: TextInputAction.next,
                  validator: (v) => validatePassword(s, v),
                ),
                const SizedBox(height: 16),
                PasswordField(
                  controller: _confirm,
                  label: s.confirmPassword,
                  enabled: !_busy,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _signUp(),
                  validator: (v) => v != _password.text ? s.passwordMismatch : null,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54)),
          onPressed: _busy ? null : _signUp,
          child: _busy
              ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
              : Text(s.signUp),
        ),
        const SizedBox(height: 16),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(s.haveAccount),
            TextButton(onPressed: _busy ? null : () => Navigator.pop(context), child: Text(s.signIn)),
          ],
        ),
      ],
    );
  }
}

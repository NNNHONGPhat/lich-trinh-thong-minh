import 'package:material_ui/material_ui.dart';

import '../../app_state.dart';
import '../../l10n/strings.dart';
import 'auth_common.dart';

/// Đặt mật khẩu mới, hiện sau khi mở link hoặc nhập mã khôi phục trong email.
/// Xong thì đăng xuất mọi thiết bị và quay về màn đăng nhập.
class NewPasswordScreen extends StatefulWidget {
  const NewPasswordScreen({super.key});

  @override
  State<NewPasswordScreen> createState() => _NewPasswordScreenState();
}

class _NewPasswordScreenState extends State<NewPasswordScreen> {
  final _form = GlobalKey<FormState>();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    final s = S.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } catch (e) {
      if (mounted) setState(() => _error = authErrorMessage(s, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final s = S.of(context);
    final repo = AppScope.read(context).repo;
    final email = repo.accountEmail;
    await _run(() async {
      await repo.updatePassword(_password.text);
      authNotice.value = (message: s.passwordChanged, email: email, isError: false);
      await repo.finishPasswordRecovery();
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final email = AppScope.of(context).repo.accountEmail;
    return AuthScaffold(
      title: s.newPasswordTitle,
      subtitle: email ?? '',
      children: [
        if (_error != null) AuthMessage(text: _error!),
        Form(
          key: _form,
          child: Column(
            children: [
              PasswordField(
                controller: _password,
                label: s.newPassword,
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
                onSubmitted: (_) => _save(),
                validator: (v) => v != _password.text ? s.passwordMismatch : null,
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54)),
          onPressed: _busy ? null : _save,
          child: _busy
              ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
              : Text(s.saveNewPassword),
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: _busy ? null : () => _run(() => AppScope.read(context).repo.signOut()),
          child: Text(s.cancel),
        ),
      ],
    );
  }
}

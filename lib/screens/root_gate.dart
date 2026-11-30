import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../l10n/strings.dart';
import '../settings.dart';
import 'auth/auth_common.dart';
import 'auth/new_password_screen.dart';
import 'auth/sign_in_screen.dart';
import 'home_screen.dart';
import 'onboarding_screen.dart';
import 'routine_screen.dart';
import 'splash_screen.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();

/// Màn khởi động, quyết định hiển thị gì theo trạng thái:
///
///   Splash -> Giới thiệu (lần đầu) -> Đăng nhập (nếu chưa) -> Nhịp sinh hoạt
///   (nếu chưa có) -> Màn chính.
///
/// Đăng nhập / đăng xuất (tài khoản trên máy hoặc Supabase) đều đi qua đây,
/// nên các màn khác không cần tự điều hướng về màn chính.
class RootGate extends StatefulWidget {
  const RootGate({super.key});

  /// Thời gian tối thiểu hiển thị splash để không bị nháy.
  static const splashDuration = Duration(milliseconds: 1500);

  @override
  State<RootGate> createState() => _RootGateState();
}

class _RootGateState extends State<RootGate> {
  bool _splashDone = false;
  bool _loadScheduled = false;
  Object? _error;
  Timer? _splashTimer;
  StreamSubscription<void>? _authSub;

  @override
  void initState() {
    super.initState();
    _splashTimer = Timer(RootGate.splashDuration, () {
      if (mounted) setState(() => _splashDone = true);
    });
    _authSub = AppScope.read(context).repo.authChanges.listen((_) => _onAuthChanged());
  }

  @override
  void dispose() {
    _splashTimer?.cancel();
    _authSub?.cancel();
    super.dispose();
  }

  void _onAuthChanged() {
    if (!mounted) return;
    final state = AppScope.read(context);
    // Link hết hạn / đã dùng: chỉ báo ở màn đăng nhập, người đang dùng app không bị ảnh hưởng.
    final linkError = state.repo.takeLinkError();
    if (linkError != null) {
      if (state.repo.needsSignIn) {
        authNotice.value = (message: S.of(context).linkUnusable, email: null, isError: true);
      }
      return;
    }
    // Đóng các màn đang mở chồng lên (đăng ký, cài đặt…) để về màn gốc.
    rootNavigatorKey.currentState?.popUntil((r) => r.isFirst);
    // Đổi tài khoản / đăng xuất: nạp lại dữ liệu của người dùng mới.
    if (state.loaded) state.reset();
    setState(() => _error = null);
  }

  void _scheduleLoad(AppState state) {
    if (_loadScheduled || state.loaded || _error != null) return;
    _loadScheduled = true;
    Future.microtask(() async {
      try {
        await state.load();
      } catch (e) {
        if (mounted) setState(() => _error = e);
      } finally {
        _loadScheduled = false;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final settings = SettingsScope.of(context);
    final state = AppScope.of(context);

    if (!_splashDone) return const SplashScreen();
    if (!settings.introSeen) return OnboardingScreen(onDone: () => settings.setIntroSeen(true));
    if (state.repo.needsSignIn) return const SignInScreen();
    if (state.repo.inPasswordRecovery) return const NewPasswordScreen();
    if (_error != null) {
      return _ErrorView(error: _error!, onRetry: () => setState(() => _error = null));
    }
    if (!state.loaded) {
      _scheduleLoad(state);
      return const SplashScreen();
    }
    if (state.routine == null) return const RoutineScreen(onboarding: true);
    return const HomeScreen();
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off, size: 48),
              const SizedBox(height: 12),
              Text(s.loadError(error), textAlign: TextAlign.center),
              const SizedBox(height: 12),
              FilledButton(onPressed: onRetry, child: Text(s.retry)),
            ],
          ),
        ),
      ),
    );
  }
}

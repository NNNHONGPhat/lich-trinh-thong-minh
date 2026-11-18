import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app_state.dart';
import 'config.dart';
import 'l10n/strings.dart';
import 'screens/root_gate.dart';
import 'services/local_repository.dart';
import 'services/reminders.dart';
import 'services/repository.dart';
import 'services/supabase_repository.dart';
import 'services/update_checker.dart';
import 'settings.dart';
import 'ui/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  Repository repo;
  if (AppConfig.hasSupabase) {
    // Supabase tự khôi phục phiên đăng nhập đã lưu trên máy.
    await Supabase.initialize(
      url: AppConfig.supabaseUrl,
      publishableKey: AppConfig.supabaseAnonKey,
    );
    repo = SupabaseRepository(Supabase.instance.client);
  } else {
    final local = LocalRepository();
    await local.init(); // đọc tài khoản đang đăng nhập trên máy
    repo = local;
  }

  final settings = AppSettings();
  await settings.load();
  if (UpdateChecker.supported) await UpdateChecker.currentVersion();

  final state = AppState(repo);
  final reminders = ReminderService(state: state, settings: settings);
  await reminders.init();

  runApp(
    HabitPlannerApp(state: state, settings: settings, reminders: reminders),
  );
}

class HabitPlannerApp extends StatelessWidget {
  const HabitPlannerApp({
    super.key,
    required this.state,
    required this.settings,
    this.reminders,
  });

  final AppState state;
  final AppSettings settings;

  /// Null trong test: dùng bản không có thông báo hệ thống.
  final ReminderService? reminders;

  @override
  Widget build(BuildContext context) {
    return SettingsScope(
      settings: settings,
      child: ReminderScope(
        service: reminders ?? ReminderService(state: state, settings: settings),
        child: AppScope(
          state: state,
          child: ListenableBuilder(
            listenable: settings,
            builder: (context, _) => MaterialApp(
              navigatorKey: rootNavigatorKey,
              onGenerateTitle: (context) => S.of(context).appName,
              debugShowCheckedModeBanner: false,
              locale: settings.locale,
              supportedLocales: S.supportedLocales,
              localizationsDelegates: GlobalMaterialLocalizations.delegates,
              themeMode: settings.themeMode,
              theme: buildTheme(Brightness.light),
              darkTheme: buildTheme(Brightness.dark),
              home: const RootGate(),
            ),
          ),
        ),
      ),
    );
  }
}

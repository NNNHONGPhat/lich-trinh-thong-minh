import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../l10n/strings.dart';
import '../services/location.dart';
import '../services/reminders.dart';
import '../services/update_checker.dart';
import '../settings.dart';
import '../ui/update_dialog.dart';
import 'photo_credits_screen.dart';
import 'routine_screen.dart';

/// Phiên bản đang cài (đọc từ hệ thống lúc mở app; web / test dùng số trong pubspec).
String get appVersion => UpdateChecker.installed.isEmpty ? '1.10.0' : UpdateChecker.installed;

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _signOut(BuildContext context) async {
    final s = S.of(context);
    final state = AppScope.read(context);
    // Khách: không cần hỏi lại, chỉ quay về màn đăng nhập để tạo tài khoản.
    if (state.repo.accountEmail != null) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: Text(s.signOutConfirm),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c, false), child: Text(s.cancel)),
            FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(s.signOut)),
          ],
        ),
      );
      if (ok != true) return;
    }
    // RootGate nghe sự kiện đăng xuất và quay về màn đăng nhập.
    await state.signOut();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final settings = SettingsScope.of(context);
    final repo = AppScope.of(context).repo;
    final email = repo.accountEmail;
    final lang = settings.locale.languageCode;

    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            Text(s.navAccount, style: text.headlineMedium),
            const SizedBox(height: 20),
            // Thẻ tài khoản
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: scheme.secondary,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: scheme.primary,
                    foregroundColor: scheme.onPrimary,
                    child: email != null
                        ? Text(email[0].toUpperCase(), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 20))
                        : const Icon(Icons.offline_bolt_rounded),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          email ?? s.guestMode,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.titleMedium?.copyWith(color: scheme.onSecondary, fontWeight: FontWeight.w700),
                        ),
                        Text(
                          email != null ? s.signedInAs : s.guestModeSub,
                          style: text.bodySmall?.copyWith(color: scheme.onSecondary.withValues(alpha: 0.7)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            _Section(
              title: s.appearance,
              children: [
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: SegmentedButton<ThemeMode>(
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment(
                          value: ThemeMode.system,
                          icon: const Icon(Icons.brightness_auto_outlined),
                          label: Text(s.themeSystem)),
                      ButtonSegment(
                          value: ThemeMode.light, icon: const Icon(Icons.light_mode_outlined), label: Text(s.themeLight)),
                      ButtonSegment(
                          value: ThemeMode.dark, icon: const Icon(Icons.dark_mode_outlined), label: Text(s.themeDark)),
                    ],
                    selected: {settings.themeMode},
                    onSelectionChanged: (v) => settings.setThemeMode(v.first),
                  ),
                ),
              ],
            ),
            _Section(
              title: s.reminders,
              children: [
                SwitchListTile(
                  secondary: Icon(Icons.notifications_active_outlined, color: scheme.primary),
                  title: Text(s.remindersOn, style: const TextStyle(fontWeight: FontWeight.w600)),
                  value: settings.remindersEnabled,
                  onChanged: (v) async {
                    final reminders = ReminderScope.of(context);
                    final messenger = ScaffoldMessenger.of(context);
                    if (v && reminders.supportsSystemNotifications) {
                      final granted = await reminders.requestPermission();
                      if (!granted) messenger.showSnackBar(SnackBar(content: Text(s.notifPermissionDenied)));
                    }
                    await settings.setRemindersEnabled(v);
                  },
                ),
                if (settings.remindersEnabled)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final n in AppSettings.leadOptions)
                          ChoiceChip(
                            label: Text(n == 0 ? s.itsTime : s.leadTime(n)),
                            selected: settings.reminderLead == n,
                            onSelected: (_) => settings.setReminderLead(n),
                          ),
                      ],
                    ),
                  ),
                if (settings.remindersEnabled && ReminderScope.of(context).supportsSystemNotifications)
                  SwitchListTile(
                    secondary: Icon(Icons.alarm_rounded, color: scheme.primary),
                    title: Text(s.alarmStyleTitle, style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(s.alarmStyleSub),
                    value: settings.alarmStyle,
                    onChanged: (v) async {
                      await settings.setAlarmStyle(v);
                      if (v && context.mounted) await ReminderScope.of(context).requestPermission();
                    },
                  ),
                if (settings.remindersEnabled && ReminderScope.of(context).supportsSystemNotifications)
                  ListTile(
                    leading: Icon(Icons.notifications_rounded, color: scheme.primary),
                    title: Text(s.testReminder, style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(s.testReminderSub),
                    onTap: () async {
                      final reminders = ReminderScope.of(context);
                      final messenger = ScaffoldMessenger.of(context);
                      final granted = await reminders.requestPermission();
                      final ok = granted && await reminders.testReminder();
                      messenger.showSnackBar(
                        SnackBar(content: Text(ok ? s.testReminderScheduled : s.notifPermissionDenied)),
                      );
                    },
                  ),
                if (ReminderScope.of(context).supportsSystemNotifications)
                  ListTile(
                    leading: Icon(Icons.my_location_rounded, color: scheme.primary),
                    title: Text(s.locationTitle, style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(s.locationSub),
                    onTap: () async {
                      final messenger = ScaffoldMessenger.of(context);
                      if (await LocationService.requestPermission()) {
                        await LocationService.refresh();
                      } else {
                        messenger.showSnackBar(SnackBar(content: Text(s.locationDenied)));
                      }
                    },
                  ),
                if (!ReminderScope.of(context).supportsSystemNotifications)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                    child: Text(
                      s.remindersWebNote,
                      style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant, height: 1.4),
                    ),
                  ),
              ],
            ),
            _Section(
              title: s.language,
              children: [
                for (final (code, name, flag) in const [
                  ('vi', 'Tiếng Việt', '🇻🇳'),
                  ('en', 'English', '🇬🇧'),
                ])
                  ListTile(
                    leading: Text(flag, style: const TextStyle(fontSize: 24)),
                    title: Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
                    trailing: lang == code ? Icon(Icons.check_circle_rounded, color: scheme.primary) : null,
                    onTap: () => settings.setLocale(Locale(code)),
                  ),
              ],
            ),
            _Section(
              title: s.general,
              children: [
                _NavTile(
                  icon: Icons.schedule_rounded,
                  title: s.editRoutine,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const RoutineScreen()),
                  ),
                ),
                _NavTile(
                  icon: Icons.photo_library_outlined,
                  title: s.photoCredits,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const PhotoCreditsScreen()),
                  ),
                ),
                _NavTile(
                  icon: Icons.slideshow_rounded,
                  title: s.replayIntro,
                  onTap: () => settings.setIntroSeen(false),
                ),
                if (UpdateChecker.supported)
                  _NavTile(
                    icon: Icons.system_update_rounded,
                    title: s.checkUpdates,
                    onTap: () async {
                      final messenger = ScaffoldMessenger.of(context);
                      final u = await UpdateChecker.check();
                      if (!context.mounted) return;
                      if (u != null) {
                        await showUpdateDialog(context, u);
                      } else {
                        messenger.showSnackBar(SnackBar(content: Text(s.upToDate)));
                      }
                    },
                  ),
                _NavTile(
                  icon: Icons.info_outline_rounded,
                  title: s.about,
                  subtitle: '${s.version} $appVersion',
                  onTap: () => showAboutDialog(
                    context: context,
                    applicationName: s.appName,
                    applicationVersion: appVersion,
                    applicationLegalese: s.tagline,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: email != null ? scheme.error : scheme.primary,
                side: BorderSide(color: (email != null ? scheme.error : scheme.primary).withValues(alpha: 0.5)),
              ),
              onPressed: () => _signOut(context),
              icon: const Icon(Icons.logout_rounded),
              label: Text(email != null ? s.signOut : s.createAccountCta),
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 24, 4, 8),
          child: Text(
            title.toUpperCase(),
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                ),
          ),
        ),
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) const Divider(indent: 16, endIndent: 16),
                children[i],
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _NavTile extends StatelessWidget {
  const _NavTile({required this.icon, required this.title, required this.onTap, this.subtitle});

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(color: scheme.primaryContainer, borderRadius: BorderRadius.circular(11)),
        child: Icon(icon, size: 20, color: scheme.onPrimaryContainer),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: subtitle == null ? null : Text(subtitle!),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: onTap,
    );
  }
}

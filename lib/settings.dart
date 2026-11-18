import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Cài đặt của app trên thiết bị: ngôn ngữ, giao diện, đã xem giới thiệu chưa,
/// nhắc nhở. Lưu trong SharedPreferences.
class AppSettings extends ChangeNotifier {
  static const _kLocale = 'settings.locale';
  static const _kTheme = 'settings.theme_mode';
  static const _kIntro = 'settings.intro_seen';
  static const _kReminders = 'settings.reminders';
  static const _kLead = 'settings.reminder_lead';

  /// Các mức "nhắc trước" cho người dùng chọn (phút).
  static const leadOptions = [0, 5, 10, 15, 30];

  Locale locale = const Locale('vi');
  ThemeMode themeMode = ThemeMode.system;
  bool introSeen = false;
  bool remindersEnabled = true;
  int reminderLead = 10;

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    locale = Locale(p.getString(_kLocale) ?? 'vi');
    themeMode = ThemeMode.values.asNameMap()[p.getString(_kTheme)] ?? ThemeMode.system;
    introSeen = p.getBool(_kIntro) ?? false;
    remindersEnabled = p.getBool(_kReminders) ?? true;
    reminderLead = p.getInt(_kLead) ?? 10;
    notifyListeners();
  }

  Future<void> setLocale(Locale value) async {
    locale = value;
    notifyListeners();
    await (await SharedPreferences.getInstance()).setString(_kLocale, value.languageCode);
  }

  Future<void> setThemeMode(ThemeMode value) async {
    themeMode = value;
    notifyListeners();
    await (await SharedPreferences.getInstance()).setString(_kTheme, value.name);
  }

  Future<void> setIntroSeen(bool value) async {
    introSeen = value;
    notifyListeners();
    await (await SharedPreferences.getInstance()).setBool(_kIntro, value);
  }

  Future<void> setRemindersEnabled(bool value) async {
    remindersEnabled = value;
    notifyListeners();
    await (await SharedPreferences.getInstance()).setBool(_kReminders, value);
  }

  Future<void> setReminderLead(int minutes) async {
    reminderLead = minutes;
    notifyListeners();
    await (await SharedPreferences.getInstance()).setInt(_kLead, minutes);
  }

}

class SettingsScope extends InheritedNotifier<AppSettings> {
  const SettingsScope({super.key, required AppSettings settings, required super.child})
      : super(notifier: settings);

  static AppSettings of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SettingsScope>()!.notifier!;

  static AppSettings read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<SettingsScope>()!.notifier!;
}

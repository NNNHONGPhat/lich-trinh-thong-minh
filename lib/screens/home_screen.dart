import 'package:material_ui/material_ui.dart';

import '../l10n/strings.dart';
import '../services/location.dart';
import '../services/reminders.dart';
import '../services/update_checker.dart';
import '../settings.dart';
import '../ui/update_dialog.dart';
import 'explore_home.dart';
import 'habits_dashboard.dart';
import 'reminder_banner.dart';
import 'saved_tab.dart';
import 'settings_screen.dart';
import 'trips_tab.dart';

/// Màn chính 5 tab kiểu app du lịch: Trang chủ · Thói quen · Chuyến đi · Đã lưu ·
/// Tài khoản, kèm thanh nhắc lịch nổi trên cùng.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  /// Tab mở sẵn (mặc định Trang chủ). Dùng --dart-define=INITIAL_TAB=1 để chụp màn hình tab khác.
  int _tab = const int.fromEnvironment('INITIAL_TAB');

  void _open(int i) => setState(() => _tab = i);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _askPermissionsOnce();
      await _checkUpdate();
    });
  }

  /// Mỗi lần mở app: có bản mới trên trang tải thì báo.
  Future<void> _checkUpdate() async {
    final u = await UpdateChecker.check();
    if (u != null && mounted) await showUpdateDialog(context, u);
  }

  /// Lần đầu vào app: giải thích rồi xin quyền thông báo, báo thức và vị trí như các app khác.
  Future<void> _askPermissionsOnce() async {
    final settings = SettingsScope.read(context);
    final reminders = ReminderScope.of(context);
    if (settings.askedPermissions || !reminders.isReady || !mounted) return;
    final s = S.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        icon: const Icon(Icons.notifications_active_rounded),
        title: Text(s.permsTitle),
        content: Text(s.permsBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(s.permsLater)),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(s.permsAllow)),
        ],
      ),
    );
    await settings.setAskedPermissions();
    if (ok != true) return;
    await reminders.requestPermission();
    if (await LocationService.requestPermission()) await LocationService.refresh();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Scaffold(
      body: Stack(
        children: [
          IndexedStack(
            index: _tab,
            children: [
              ExploreHome(onOpenTab: _open),
              const HabitsDashboard(),
              const TripsTab(),
              const SavedTab(),
              const SettingsScreen(),
            ],
          ),
          const Positioned(left: 0, right: 0, top: 0, child: ReminderBanner()),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: _open,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home_rounded),
            label: s.navHome,
          ),
          NavigationDestination(
            icon: const Icon(Icons.local_fire_department_outlined),
            selectedIcon: const Icon(Icons.local_fire_department_rounded),
            label: s.navHabits,
          ),
          NavigationDestination(
            icon: const Icon(Icons.luggage_outlined),
            selectedIcon: const Icon(Icons.luggage_rounded),
            label: s.navTrips,
          ),
          NavigationDestination(
            icon: const Icon(Icons.favorite_border_rounded),
            selectedIcon: const Icon(Icons.favorite_rounded),
            label: s.navSaved,
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline_rounded),
            selectedIcon: const Icon(Icons.person_rounded),
            label: s.navAccount,
          ),
        ],
      ),
    );
  }
}

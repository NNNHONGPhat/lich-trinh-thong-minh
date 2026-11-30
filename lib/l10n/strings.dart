import 'package:material_ui/material_ui.dart';

import '../models/trip_prefs.dart';

/// Toàn bộ chuỗi hiển thị của app bằng tiếng Việt và tiếng Anh.
///
/// Dùng trong widget: `final s = S.of(context);` rồi `s.signIn`, `s.category('nature')`…
/// Thêm chuỗi mới: thêm một getter với `_t('tiếng Việt', 'English')`.
class S {
  const S({this.vi = true});

  final bool vi;

  static const supportedLocales = [Locale('vi'), Locale('en')];

  static S of(BuildContext context) =>
      S(vi: Localizations.localeOf(context).languageCode != 'en');

  String _t(String v, String e) => vi ? v : e;

  // ---------- Chung ----------
  String get appName => _t('Lịch trình thông minh', 'Smart Planner');
  String get tagline => _t('Lịch trình theo thói quen của bạn', 'Plans that fit your habits');
  String get cancel => _t('Huỷ', 'Cancel');
  String get save => _t('Lưu', 'Save');
  String get delete => _t('Xoá', 'Delete');
  String get edit => _t('Chỉnh sửa', 'Edit');
  String get rename => _t('Đổi tên', 'Rename');
  String get perPerson => _t('/người', 'per person');
  String get estimatedByType => _t('ước tính theo loại quán', 'estimated by type of place');
  String get todaysPick => _t('Gợi ý hôm nay', "Today's pick");
  String get editTripTitle => _t('Chỉnh sửa chuyến đi', 'Edit trip');
  String get updateItinerary => _t('Cập nhật lịch trình', 'Update itinerary');
  String get adjustTitle => _t('Điều chỉnh theo thực tế', 'Adjust to reality');
  String get runningLate => _t('Trễ giờ', 'Running late');
  String get rainyDay => _t('Trời mưa', 'It\'s raining');
  String get addStop => _t('Thêm điểm', 'Add a stop');
  String get lateHowMuch => _t('Trễ bao lâu? Các điểm chưa đi sẽ dời theo.', 'How late? Remaining stops shift later.');
  String minutesLabel(int m) => m < 60 ? _t('$m phút', '$m min') : _t('${m ~/ 60} giờ${m % 60 > 0 ? ' ${m % 60}' : ''}', '${m ~/ 60} h${m % 60 > 0 ? ' ${m % 60}' : ''}');
  String shifted(int m) => _t('Đã dời các điểm còn lại thêm $m phút.', 'Remaining stops moved $m min later.');
  String overflowWarn(int n) => _t('$n điểm bị đẩy quá nửa đêm, bạn nên bỏ bớt.', '$n stops now run past midnight; consider removing some.');
  String rainSwapped(int n) => _t('Đã đổi $n điểm ngoài trời sang nơi trong nhà.', 'Swapped $n outdoor stops for indoor ones.');
  String get rainNothing => _t('Không còn điểm ngoài trời nào cần đổi hôm nay.', 'No outdoor stops left to swap today.');
  String get rainNote => _t('Đổi vì trời mưa', 'Swapped because of rain');
  String get changeTime => _t('Đổi giờ', 'Change time');
  String get swapPlace => _t('Đổi sang địa điểm khác', 'Swap for another place');
  String get removeFromPlan => _t('Xoá khỏi lịch', 'Remove from plan');
  String get indoorOnly => _t('Chỉ nơi trong nhà', 'Indoor only');
  String get noAlternatives => _t('Không tìm thấy nơi phù hợp đang mở cửa giờ này.', 'No suitable place open at this time.');
  String get pickStopTime => _t('Giờ đến điểm mới', 'Time for the new stop');
  String get reportPrice => _t('Báo giá đúng', 'Report the real price');
  String get reportPriceShort => _t('Báo giá', 'Report');
  String get reportPriceHint => _t('Bạn đã trả khoảng bao nhiêu cho một người ở đây?',
      'About how much did you pay per person here?');
  String get reportPriceSub =>
      _t('Đã ăn / uống ở đây? Báo giá để mọi người biết giá thật.', 'Been here? Share the price so others know.');
  String get noPriceReports => _t('Chưa ai báo giá', 'No price reports yet');
  String userReportedPrice(String money, int n) =>
      _t('Người dùng báo: ~$money/người ($n lượt)', 'Users report: ~$money per person ($n reports)');
  String get reportThanks => _t('Cảm ơn bạn đã báo giá!', 'Thanks for sharing the price!');
  String get reportPriceInvalid =>
      _t('Giá không hợp lệ (1.000 – 10.000.000 đ).', 'Invalid price (1,000 – 10,000,000 VND).');
  String get open => _t('Mở', 'Open');
  String get undo => _t('Hoàn tác', 'Undo');
  String deletedItem(String name) => _t('Đã xoá "$name"', 'Deleted "$name"');
  String deleteTripQ(String name) => _t('Xoá chuyến "$name"?', 'Delete trip "$name"?');
  String get swipeHint => _t('Vuốt sang trái để xoá · nhấn giữ để sửa', 'Swipe left to delete · long-press to edit');
  String get retry => _t('Thử lại', 'Retry');
  String loadError(Object e) => _t('Không tải được dữ liệu:\n$e', 'Could not load data:\n$e');

  String duration(int minutes) {
    final h = minutes ~/ 60;
    final m = minutes % 60;
    if (vi) {
      if (h == 0) return '$m phút';
      return m == 0 ? '$h giờ' : '$h giờ $m phút';
    }
    if (h == 0) return '$m min';
    return m == 0 ? '${h}h' : '${h}h ${m}m';
  }

  // ---------- Giới thiệu ----------
  String get skip => _t('Bỏ qua', 'Skip');
  String get next => _t('Tiếp', 'Next');
  String get getStarted => _t('Bắt đầu', 'Get started');
  List<(IconData, String, String)> get introPages => [
        (
          Icons.today_outlined,
          _t('Thói quen mỗi ngày', 'Daily habits'),
          _t('Tạo thói quen, chọn ngày và giờ nhắc, tự đặt thời gian làm và nghỉ. App gợi ý giờ không trùng giờ ăn.',
              'Create habits, pick days and a reminder, set how long they take and the rest after. The app suggests times clear of meals.'),
        ),
        (
          Icons.flight_takeoff_outlined,
          _t('Chuyến đi hợp gu', 'Trips that match your taste'),
          _t('Chọn điểm đến, app gợi ý lịch tham quan theo sở thích, ngân sách và nhịp đi chơi của bạn.',
              'Pick a destination and get an itinerary built around your interests, budget and pace.'),
        ),
        (
          Icons.local_fire_department_outlined,
          _t('Giữ chuỗi, lên cấp', 'Keep the streak, level up'),
          _t('Check-in mỗi ngày để giữ chuỗi 🔥, nhận XP và lên cấp. Lỡ một ngày đã có Đóng băng chuỗi ❄️.',
              'Check in daily to keep your streak 🔥, earn XP and level up. Missed a day? Streak freezes ❄️ have you covered.'),
        ),
      ];

  // ---------- Xác thực ----------
  String get signIn => _t('Đăng nhập', 'Sign in');
  String get signUp => _t('Đăng ký', 'Sign up');
  String get welcomeBack => _t('Chào mừng trở lại', 'Welcome back');
  String get signInSubtitle => _t('Đăng nhập để tiếp tục', 'Sign in to continue');
  String get createAccount => _t('Tạo tài khoản', 'Create your account');
  String get signUpSubtitle =>
      _t('Đồng bộ lịch trình trên mọi thiết bị', 'Sync your plans across all your devices');
  String get email => 'Email';
  String get password => _t('Mật khẩu', 'Password');
  String get confirmPassword => _t('Nhập lại mật khẩu', 'Confirm password');
  String get forgotPassword => _t('Quên mật khẩu?', 'Forgot password?');
  String get noAccount => _t('Chưa có tài khoản?', "Don't have an account?");
  String get haveAccount => _t('Đã có tài khoản?', 'Already have an account?');
  String get requiredField => _t('Không được để trống', 'This field is required');
  String get invalidEmail => _t('Email không hợp lệ', 'Invalid email address');
  String get passwordTooShort => _t('Mật khẩu tối thiểu 6 ký tự', 'Password must be at least 6 characters');
  String get passwordMismatch => _t('Mật khẩu nhập lại không khớp', 'Passwords do not match');
  String get enterEmailFirst =>
      _t('Nhập email để nhận link đặt lại mật khẩu', 'Enter your email to get a reset link');
  String resetSent(String email) =>
      _t('Đã yêu cầu đặt lại mật khẩu cho $email', 'Password reset requested for $email');
  String get newPasswordTitle => _t('Đặt mật khẩu mới', 'Set a new password');
  String get newPassword => _t('Mật khẩu mới', 'New password');
  String get saveNewPassword => _t('Lưu mật khẩu mới', 'Save new password');
  String get passwordChanged =>
      _t('Đã đổi mật khẩu. Mời bạn đăng nhập lại.', 'Password changed. Please sign in again.');
  String get resetCodeTitle => _t('Kiểm tra email', 'Check your email');
  String resetCodeBody(String email) => _t(
      'Nếu $email đã đăng ký, bạn sẽ nhận được email. Nhập mã trong email, hoặc mở link trong email trên chính máy này.',
      'If $email is registered you will get an email. Enter its code, or open its link on this device.');
  String get resetCode => _t('Mã trong email', 'Code from the email');
  String get confirmCode => _t('Xác nhận mã', 'Confirm code');
  String get useEmailLink => _t('Dùng link', 'Use the link');
  String get errResetCode => _t('Mã sai hoặc đã hết hạn', 'The code is wrong or has expired');
  String get errSamePassword =>
      _t('Mật khẩu mới phải khác mật khẩu cũ', 'The new password must differ from the old one');
  String get linkUnusable => _t('Link không dùng được hoặc đã hết hạn. Hãy thử lại.',
      'The link is invalid or has expired. Please try again.');
  String get signUpSuccess =>
      _t('Đăng ký thành công! Mời bạn đăng nhập.', 'Account created! Please sign in.');
  String get confirmEmailSent => _t(
      'Đã gửi email xác nhận. Hãy mở email, bấm link xác nhận rồi đăng nhập.',
      'Confirmation email sent. Open it, tap the link, then sign in.');
  String get errInvalidCredentials => _t('Email hoặc mật khẩu không đúng', 'Wrong email or password');
  String get errEmailNotConfirmed =>
      _t('Email chưa được xác nhận. Hãy kiểm tra hộp thư.', 'Email not confirmed yet. Check your inbox.');
  String get errUserExists => _t('Email này đã được đăng ký', 'This email is already registered');
  String get errWeakPassword => _t('Mật khẩu quá yếu', 'Password is too weak');
  String get errNetwork =>
      _t('Không kết nối được máy chủ. Hãy kiểm tra mạng.', 'Cannot reach the server. Check your connection.');
  String errGeneric(String msg) => _t('Có lỗi xảy ra: $msg', 'Something went wrong: $msg');
  String get localAccountNote => _t(
      'Tài khoản được lưu trên máy này. Kết nối máy chủ (Supabase) để đồng bộ nhiều thiết bị và đăng nhập Google.',
      'Your account is stored on this device. Connect a server (Supabase) to sync devices and use Google sign-in.');
  String get continueAsGuest => _t('Dùng thử không cần tài khoản', 'Try without an account');
  String get socialNeedsServer => _t('Cần kết nối máy chủ', 'Needs a server connection');

  // ---------- Điều hướng ----------
  String get navDaily => _t('Hằng ngày', 'Daily');
  String get navTravel => _t('Du lịch', 'Travel');
  String get navHabits => _t('Thói quen', 'Habits');
  String get navSettings => _t('Cài đặt', 'Settings');

  // ---------- Cài đặt ----------
  String get account => _t('Tài khoản', 'Account');
  String get guestMode => _t('Khách (chưa có tài khoản)', 'Guest (no account)');
  String get guestModeSub => _t('Dữ liệu chỉ lưu trên máy này', 'Data is only stored on this device');
  String get signedInAs => _t('Đã đăng nhập', 'Signed in');
  String get signOut => _t('Đăng xuất', 'Sign out');
  String get createAccountCta => _t('Tạo tài khoản / đăng nhập', 'Create account / sign in');
  String get signOutConfirm => _t('Đăng xuất khỏi tài khoản này?', 'Sign out of this account?');
  String get appearance => _t('Giao diện', 'Appearance');
  String get themeSystem => _t('Hệ thống', 'System');
  String get themeLight => _t('Sáng', 'Light');
  String get themeDark => _t('Tối', 'Dark');
  String get language => _t('Ngôn ngữ', 'Language');
  String get editRoutine => _t('Nhịp sinh hoạt', 'Daily routine');
  String get replayIntro => _t('Xem lại phần giới thiệu', 'Replay introduction');
  String get about => _t('Thông tin', 'About');
  String get version => _t('Phiên bản', 'Version');
  String get general => _t('Chung', 'General');

  // ---------- Nhịp sinh hoạt ----------
  String get routineTitle => _t('Nhịp sinh hoạt', 'Daily routine');
  String get routineTitleOnboarding => _t('Nhịp sinh hoạt của bạn', 'Your daily routine');
  String get routineIntro => _t(
      'Giờ dậy, giờ ngủ và giờ ăn giúp app gợi ý giờ hợp lý cho thói quen mới và xếp lịch du lịch đúng nếp sinh hoạt của bạn.',
      'Wake, sleep and meal times help the app suggest good times for new habits and plan trips around your routine.');
  String get wake => _t('Thức dậy', 'Wake up');
  String get sleep => _t('Đi ngủ', 'Bedtime');
  String get breakfast => _t('Ăn sáng', 'Breakfast');
  String get lunch => _t('Ăn trưa', 'Lunch');
  String get dinner => _t('Ăn tối', 'Dinner');

  // ---------- Tuỳ chọn chuyến đi ----------
  String get sectionInterests => _t('Bạn thích loại địa điểm nào?', 'What do you enjoy?');
  String get sectionPace => _t('Nhịp đi chơi', 'Travel pace');
  String budgetLabel(String money) => _t('Ngân sách vui chơi mỗi ngày: $money', 'Daily activity budget: $money');
  String get tripDaysLabel => _t('Số ngày đi', 'Number of days');
  String get totalBudgetLabel => _t('Tổng ngân sách cả chuyến', 'Total trip budget');
  String perDayBudget(String money) => _t('Chia đều: ~$money mỗi ngày', 'Split evenly: ~$money per day');
  String get dayBudgetLabel => _t('Ngân sách ngày này', 'Budget for this day');
  String knownCost(String money) => _t('Đã biết giá: $money', 'Known prices: $money');
  String unknownPriceCount(int n) => _t('$n điểm chưa rõ giá', '$n stops without a price');
  String pace(Pace p) => switch (p) {
        Pace.relaxed => _t('Thong thả', 'Relaxed'),
        Pace.balanced => _t('Vừa phải', 'Balanced'),
        Pace.packed => _t('Dày đặc', 'Packed'),
      };
  String paceHint(Pace p) => switch (p) {
        Pace.relaxed => _t('~3 điểm/ngày, nghỉ nhiều', '~3 stops a day, plenty of rest'),
        Pace.balanced => _t('~5 điểm/ngày', '~5 stops a day'),
        Pace.packed => _t('~7 điểm/ngày, đi liên tục', '~7 stops a day, non-stop'),
      };

  // ---------- Dashboard thói quen ----------
  String get todayHabits => _t('Thói quen hôm nay', "Today's habits");
  String get otherHabits => _t('Không có lịch hôm nay', 'Not scheduled today');
  String get newHabit => _t('Thói quen mới', 'New habit');
  String get createHabit => _t('Tạo thói quen mới', 'Create a new habit');
  String get noHabitsTitle => _t('Bắt đầu một thói quen', 'Start a habit');
  String get noHabitsBody => _t(
      'Tạo thói quen đầu tiên, đặt giờ nhắc, rồi check-in mỗi ngày để giữ chuỗi và lên cấp.',
      'Create your first habit, set a reminder, then check in every day to keep your streak and level up.');
  String get nothingToday => _t('Hôm nay không có thói quen nào cần làm.', 'Nothing scheduled for today.');
  String doneCount(int done, int total) => _t('$done/$total đã xong', '$done/$total done');
  String get allDoneToday => _t('Xong hết hôm nay! 🎉', 'All done for today! 🎉');
  String level(int n) => _t('Cấp $n', 'Level $n');
  String xpProgress(int a, int b) => '$a / $b XP';
  String streakDays(int n) => _t('$n ngày', '$n ${n == 1 ? 'day' : 'days'}');
  String get bestStreakLabel => _t('Chuỗi dài nhất', 'Best streak');
  String get freezeLabel => _t('Đóng băng chuỗi', 'Streak freeze');
  String freezeCount(int n) => _t('$n lượt', '$n left');
  String get freezeHelp => _t(
      'Nếu lỡ một ngày, lần check-in sau sẽ tự dùng 1 lượt để giữ chuỗi. Nhận thêm mỗi 7 ngày liên tiếp hoặc khi lên cấp (tối đa 3).',
      'Miss a day and your next check-in uses one to keep the streak. Earn one every 7-day streak or level-up (max 3).');
  String get checkIn => 'Check-in';
  String get checkedIn => _t('Đã check-in', 'Checked in');
  String get skipToday => _t('Bỏ qua hôm nay', 'Skip today');
  String get streakAtRisk => _t('Lỡ hôm qua – check-in để dùng Đóng băng', 'Missed – check in to use a freeze');
  String get streakBroken => _t('Chuỗi đã ngắt', 'Streak broken');
  String get noReminder => _t('Chưa đặt giờ', 'No time set');
  String timeRange(String a, String b) => '$a – $b';
  String restAfter(int n) => _t('nghỉ $n phút', '$n min rest');
  String keepStreak(int n) => _t('🔥 $n ngày – giữ chuỗi nhé!', '🔥 $n days – keep it going!');
  String completion7(int pct) => _t('7 ngày qua: $pct%', 'Last 7 days: $pct%');
  String usuallyAt(String t) => _t('Bạn hay check-in lúc ~$t', 'You usually check in around $t');

  // Kết quả check-in
  String xpGained(int n) => '+$n XP';
  String streakNow(int n) => _t('🔥 Chuỗi $n ngày', '🔥 $n-day streak');
  String get usedFreezeMsg => _t('Đã dùng 1 lượt Đóng băng để giữ chuỗi ❄️', 'Used 1 streak freeze ❄️');
  String get streakResetMsg => _t('Chuỗi bắt đầu lại từ 1 – cố lên!', 'Streak restarted at 1 – keep going!');
  String get earnedFreezeMsg => _t('Nhận thêm 1 lượt Đóng băng ❄️', 'Earned a streak freeze ❄️');
  String get levelUpTitle => _t('Lên cấp!', 'Level up!');
  String levelUpBody(int n) => _t('Chúc mừng, bạn đã đạt Cấp $n. Tiếp tục giữ thói quen nhé!',
      'Congratulations, you reached Level $n. Keep it up!');
  String get awesome => _t('Tuyệt vời', 'Awesome');
  String get alreadyCheckedIn => _t('Hôm nay đã check-in rồi', 'Already checked in today');
  String get notScheduledToday => _t('Hôm nay không phải ngày của thói quen này', 'Not scheduled for today');

  // ---------- Tạo / sửa thói quen ----------
  String get editHabit => _t('Sửa thói quen', 'Edit habit');
  String get habitName => _t('Tên thói quen', 'Habit name');
  String get habitType => _t('Loại', 'Type');
  String get frequency => _t('Tần suất', 'Frequency');
  String get everyDay => _t('Mỗi ngày', 'Every day');
  String get weekdaysOnly => _t('Ngày thường', 'Weekdays');
  String get weekendsOnly => _t('Cuối tuần', 'Weekends');
  String get customDays => _t('Tuỳ chọn', 'Custom');
  String weekdayShort(int d) => vi
      ? const ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'][d - 1]
      : const ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'][d - 1];
  String get reminderTime => _t('Giờ nhắc', 'Reminder time');
  String get pickTime => _t('Chọn giờ', 'Pick a time');
  String get hourUnit => _t('giờ', 'h');
  String get minuteUnit => _t('phút', 'min');
  String suggestedTime(String t) => _t('Gợi ý: $t', 'Suggested: $t');
  String suggestReason(String key) => switch (key) {
        'learned' => _t('theo giờ bạn hay check-in', 'based on when you usually check in'),
        'typical' => _t('khung giờ hợp với loại này, không trùng giờ ăn & thói quen khác',
            'a good time for this type, clear of meals & other habits'),
        _ => _t('khoảng trống đầu tiên trong ngày', 'first free slot of the day'),
      };
  String get howLong => _t('Làm trong bao lâu?', 'How long does it take?');
  String get restAfterLabel => _t('Nghỉ sau đó', 'Rest afterwards');
  String get noRest => _t('Không nghỉ', 'No rest');
  String get custom => _t('Khác…', 'Other…');
  String minutesShort(int n) => _t('$n phút', '$n min');
  String get deleteHabit => _t('Xoá thói quen', 'Delete habit');
  String get deleteHabitQ => _t('Xoá thói quen này? Chuỗi và lịch sử check-in sẽ mất.',
      'Delete this habit? Its streak and history will be lost.');
  String get pickAtLeastOneDay => _t('Chọn ít nhất một ngày', 'Pick at least one day');
  String get learned => _t('App đã học được', 'What the app has learned');
  String insightTime(String label, String time) =>
      _t('Bạn thường làm "$label" vào khoảng $time.', 'You usually do "$label" around $time.');
  String insightLike(String label) => _t('Bạn rất thích "$label", app sẽ gợi ý loại này nhiều hơn.',
      'You really enjoy "$label", so it will be suggested more.');
  String insightDislike(String label) => _t('Bạn hay bỏ qua "$label", app sẽ gợi ý loại này ít đi.',
      'You often skip "$label", so it will be suggested less.');
  String get today => _t('Hôm nay', 'Today');

  // ---------- Du lịch ----------
  String get tripsTitle => _t('Chuyến đi', 'Trips');
  String get tripsEmpty => _t(
      'Chưa có chuyến đi nào.\nChọn điểm đến, app sẽ xếp lịch theo sở thích, giờ ăn, nhịp đi chơi và ngân sách của bạn.',
      'No trips yet.\nPick a destination and the app plans around your interests, meal times, pace and budget.');
  String tripSubtitle(String city, String date, int days, int stops, String cost) => _t(
      '$city · $date · $days ngày\n$stops điểm đến · ước tính $cost',
      '$city · $date · $days ${days == 1 ? 'day' : 'days'}\n$stops stops · est. $cost');
  String get newTrip => _t('Tạo chuyến đi', 'New trip');
  String get newTripTitle => _t('Chuyến đi mới', 'New trip');
  String get destination => _t('Điểm đến', 'Destination');
  String get startDate => _t('Ngày khởi hành', 'Start date');
  String daysLabel(int n) => _t('Số ngày: $n', 'Days: $n');
  String nDays(int n) => _t('$n ngày', '$n ${n == 1 ? 'day' : 'days'}');
  String get createTripHint => _t(
      'App sẽ dùng hồ sơ thói quen (giờ thức dậy, giờ ăn, sở thích, nhịp đi, ngân sách) và những gì đã học từ phản hồi của bạn.',
      'The app uses your habit profile (wake time, meals, interests, pace, budget) and what it has learned from your feedback.');
  String get suggestItinerary => _t('Gợi ý lịch trình', 'Suggest itinerary');
  String tripTitle(String city) => _t('Khám phá $city', 'Explore $city');

  // ---------- Trang chủ kiểu app du lịch ----------
  String get navHome => _t('Trang chủ', 'Home');
  String get navTrips => _t('Chuyến đi', 'Trips');
  String get navSaved => _t('Đã lưu', 'Saved');
  String get navAccount => _t('Tài khoản', 'Account');
  String get searchPlacesHint => _t('Tìm địa điểm, món ăn, quán cà phê…', 'Search places, food, cafés…');
  String get svcPlanTrip => _t('Lên lịch trình', 'Plan a trip');
  String get svcFree => _t('Miễn phí', 'Free');
  String get svcTopRated => _t('Đánh giá cao', 'Top rated');
  String get svcMyTrips => _t('Chuyến của tôi', 'My trips');
  String get svcHabits => _t('Thói quen', 'Habits');
  String get exploreNow => _t('Khám phá ngay', 'Explore now');
  String get forYou => _t('Gợi ý cho bạn', 'Picked for you');
  String get topSights => _t('Điểm vui chơi nổi bật', 'Top sights');
  String whatToEat(String city) => _t('Ăn gì ở $city?', 'What to eat in $city?');
  String get whyUs => _t('Vì sao chọn Lịch trình thông minh?', 'Why Smart Planner?');
  String get whySmart => _t('Gợi ý theo thói quen', 'Fits your habits');
  String get whySmartSub => _t('Xếp lịch theo giờ dậy, giờ ăn của bạn', 'Planned around your wake & meal times');
  String get whyMaps => _t('Chỉ đường tận nơi', 'Turn-by-turn directions');
  String get whyMapsSub => _t('Mở Google Maps chỉ một chạm', 'Open Google Maps in one tap');
  String get whyPhotos => _t('Ảnh thật, ghi nguồn rõ ràng', 'Real photos, credited');
  String get whyPhotosSub => _t('Ảnh từ Wikimedia Commons', 'Photos from Wikimedia Commons');
  String statPlaces(int n) => _t('$n+ địa điểm', '$n+ places');
  String statCities(int n) => _t('$n thành phố', '$n cities');
  String statPhotos(int n) => _t('$n ảnh thật', '$n real photos');
  String todayHabitsStrip(int done, int total) =>
      _t('Thói quen hôm nay: $done/$total đã xong', "Today's habits: $done/$total done");
  String get noHabitsStrip => _t('Tạo thói quen đầu tiên để giữ chuỗi mỗi ngày', 'Create your first habit and keep a daily streak');
  String levelPill(int level, int xp) => _t('Cấp $level · $xp XP', 'Level $level · $xp XP');
  String get guestPill => _t('Khách', 'Guest');
  String resultsFor(String q) => _t('Kết quả cho "$q"', 'Results for "$q"');
  String get noResults => _t('Không tìm thấy địa điểm phù hợp', 'No matching places');
  String get savedTitle => _t('Địa điểm đã lưu', 'Saved places');
  String get savedEmpty => _t(
      'Chưa lưu địa điểm nào. Bấm ♥ trên ảnh địa điểm để lưu lại xem sau.',
      'Nothing saved yet. Tap ♥ on a place photo to save it for later.');
  String get saveTooltip => _t('Lưu', 'Save');
  String get unsaveTooltip => _t('Bỏ lưu', 'Remove from saved');
  String get seeAll => _t('Xem tất cả', 'See all');

  // ---------- Vùng miền & dữ liệu cả nước ----------
  String get allDestinations => _t('Tất cả điểm đến', 'All destinations');
  String get destinationsTitle => _t('Điểm đến khắp Việt Nam', 'Destinations across Vietnam');
  String region(String r) => switch (r) {
        'north' => _t('Miền Bắc', 'North'),
        'south' => _t('Miền Nam', 'South'),
        _ => _t('Miền Trung', 'Central'),
      };
  String get beachIslands => _t('Biển đảo', 'Beaches');
  String get popular => _t('Nổi tiếng', 'Popular');
  String get noInfoYet => _t('Chưa có thông tin', 'No information yet');
  String get checkOnMapsShort => _t('xem trên Google Maps', 'check Google Maps');
  String get dataFromWikidata => _t('Thông tin địa danh: Wikidata', 'Place data: Wikidata');
  String get openWikidata => _t('Xem nguồn trên Wikidata', 'View source on Wikidata');
  String get noFoodDataNote => _t(
      'Chưa có dữ liệu quán ăn ở đây: bữa ăn trong lịch trình sẽ là "quán gần đó".',
      'No restaurant data here yet: meals in itineraries are "a place nearby".');

  // ---------- Quán ăn, cà phê, chợ, công viên (OpenStreetMap) ----------
  String cafesIn(String city) => _t('Cà phê ở $city', 'Cafés in $city');
  String parksMarketsIn(String city) => _t('Công viên & chợ ở $city', 'Parks & markets in $city');
  String get cuisineLabel => _t('Món', 'Cuisine');
  String get phoneLabel => _t('Điện thoại', 'Phone');
  String get websiteLabel => _t('Trang web / fanpage', 'Website');
  String get fromOsmNote => _t('theo OpenStreetMap', 'per OpenStreetMap');
  String get osmSource => _t('Thông tin địa điểm: OpenStreetMap', 'Place data: OpenStreetMap');
  String get osmAttribution => '© OpenStreetMap contributors (ODbL)';
  String get osmCreditsNote => _t(
      'Quán ăn, cà phê, chợ và công viên lấy từ OpenStreetMap - bản đồ mở do cộng đồng đóng góp. OpenStreetMap không có điểm đánh giá; ảnh của các nơi này là ảnh minh hoạ.',
      'Restaurants, cafés, markets and parks come from OpenStreetMap, a community-made open map. It has no ratings; photos of these places are illustrative.');
  String cuisine(String raw) => raw
      .split(RegExp(r'[;,]'))
      .map((c) => c.trim().toLowerCase())
      .where((c) => c.isNotEmpty)
      .map((c) => switch (c) {
            'vietnamese' => _t('Món Việt', 'Vietnamese'),
            'noodle' || 'noodles' || 'pho' => _t('Phở, bún, mì', 'Noodles'),
            'seafood' => _t('Hải sản', 'Seafood'),
            'vegetarian' || 'vegan' => _t('Chay', 'Vegetarian'),
            'coffee_shop' || 'coffee' => _t('Cà phê', 'Coffee'),
            'bubble_tea' => _t('Trà sữa', 'Bubble tea'),
            'tea' => _t('Trà', 'Tea'),
            'juice' => _t('Nước ép', 'Juice'),
            'cake' || 'dessert' || 'ice_cream' => _t('Bánh ngọt, tráng miệng', 'Desserts'),
            'breakfast' => _t('Ăn sáng', 'Breakfast'),
            'bbq' || 'barbecue' || 'grill' => _t('Nướng', 'BBQ'),
            'hot_pot' || 'hotpot' => _t('Lẩu', 'Hot pot'),
            'chicken' => _t('Gà', 'Chicken'),
            'regional' || 'local' => _t('Đặc sản địa phương', 'Local specialties'),
            'asian' => _t('Món Á', 'Asian'),
            'chinese' => _t('Món Hoa', 'Chinese'),
            'japanese' || 'sushi' => _t('Món Nhật', 'Japanese'),
            'korean' => _t('Món Hàn', 'Korean'),
            'thai' => _t('Món Thái', 'Thai'),
            'indian' => _t('Món Ấn', 'Indian'),
            'french' => _t('Món Pháp', 'French'),
            'italian' => _t('Món Ý', 'Italian'),
            'pizza' => 'Pizza',
            'burger' => 'Burger',
            'international' => _t('Món Âu - Á', 'International'),
            _ => c.replaceAll('_', ' '),
          })
      .toSet()
      .take(3) // quán ghi quá nhiều loại món: chỉ hiện 3 loại đầu
      .join(', ');

  // ---------- Trang du lịch ----------
  String get whereToGo => _t('Bạn muốn đi đâu?', 'Where do you want to go?');
  String get travelHeroSub =>
      _t('Lịch trình gợi ý theo nhịp sinh hoạt của bạn', 'Itineraries that fit your daily rhythm');
  String get searchTrip => _t('Tìm lịch trình', 'Find itinerary');
  String get featuredDestinations => _t('Điểm đến nổi bật', 'Featured destinations');
  String exploreCity(String c) => _t('Khám phá $c', 'Explore $c');
  String get allCategories => _t('Tất cả', 'All');
  String placesCount(int n) => _t('$n điểm vui chơi & ăn uống', '$n places to visit & eat');
  String fromPrice(String p) => _t('Từ $p', 'From $p');
  String openHours(String a, String b) => _t('Mở cửa $a – $b', 'Open $a – $b');
  String visitTime(String d) => _t('Nên dành ~$d', 'Allow ~$d');
  String get aboutPlace => _t('Giới thiệu', 'About');
  String get addressLabel => _t('Địa chỉ', 'Address');
  String get openingHoursLabel => _t('Giờ mở cửa', 'Opening hours');
  String get priceLabel => _t('Giá tham khảo', 'Reference price');
  String get ratingNote => _t('đánh giá tham khảo', 'reference rating');
  String get estimatedInfoNote => _t(
      'Giá, giờ mở cửa và điểm đánh giá là số liệu tham khảo. Bấm "Xem trên Maps" để xem thông tin mới nhất.',
      'Prices, hours and ratings are for reference. Tap "View on Maps" for the latest details.');
  String planTripIn(String c) => _t('Lên lịch trình ở $c', 'Plan a trip to $c');
  String get photoCredits => _t('Nguồn ảnh', 'Photo credits');
  String get photoCreditsNote => _t(
      'Ảnh địa điểm lấy từ Wikimedia Commons theo giấy phép tự do (CC BY / CC BY-SA / CC0). Bấm vào từng ảnh để xem trang gốc.',
      'Place photos come from Wikimedia Commons under free licenses (CC BY / CC BY-SA / CC0). Tap one to open its source page.');
  String get illustrativePhoto => _t('Ảnh minh hoạ, không chụp tại đúng địa điểm này', 'Illustrative photo, not taken at this exact place');
  String cityTagline(String city) => switch (city) {
        'Đà Lạt' => _t('Thành phố ngàn hoa trên cao nguyên', 'The highland city of flowers'),
        'Hội An' => _t('Phố cổ đèn lồng bên sông Hoài', 'Lantern-lit old town on the Hoai River'),
        'Hà Nội' => _t('Thủ đô nghìn năm văn hiến', 'The thousand-year-old capital'),
        'Huế' => _t('Cố đô bên dòng sông Hương', 'The old imperial capital on the Perfume River'),
        'TP. Hồ Chí Minh' => _t('Đô thị lớn nhất Việt Nam', "Vietnam's largest city"),
        'Đà Nẵng' => _t('Thành phố biển của những cây cầu', 'Seaside city of bridges'),
        'Hạ Long' => _t('Di sản thiên nhiên thế giới UNESCO', 'A UNESCO World Natural Heritage site'),
        'Sa Pa' => _t('Thị trấn trong sương dưới chân Fansipan', 'Misty town below Fansipan'),
        'Ninh Bình' => _t('Tràng An - di sản thế giới kép', 'Trang An - a mixed World Heritage site'),
        'Phong Nha' => _t('Vương quốc hang động', 'The kingdom of caves'),
        'Nha Trang' => _t('Thành phố biển miền Trung', 'Beach city of central Vietnam'),
        'Phú Quốc' => _t('Đảo ngọc phía Nam', 'The pearl island of the south'),
        _ => '',
      };

  // ---------- Chi tiết lịch ----------
  String get planDeleted => _t('Lịch trình đã bị xoá.', 'This plan was deleted.');
  String get deletePlanQ => _t('Xoá lịch trình này?', 'Delete this plan?');
  String dayTab(int n, String date) => _t('Ngày $n · $date', 'Day $n · $date');
  String get notEnoughTime => _t('Không đủ thời gian cho:', 'Not enough time for:');
  String get dayCostLabel => _t('Chi phí trong ngày', 'Cost for the day');
  String dayCost(String c) => _t('Chi phí ước tính trong ngày: $c', 'Estimated cost for the day: $c');
  String get noActivities =>
      _t('Không có hoạt động nào phù hợp trong ngày này.', 'No suitable activities for this day.');
  String get feedbackTip => _t(
      'Mẹo: đánh dấu "Đã làm", "Bỏ qua" hoặc chấm sao cho từng mục. App sẽ học từ đó để gợi ý lần sau sát hơn.',
      'Tip: mark each item "Done", "Skip" or rate it. The app learns from this to suggest better next time.');
  String get markDone => _t('Đã làm', 'Done');
  String get markSkip => _t('Bỏ qua', 'Skip');
  String get rate => _t('Chấm điểm…', 'Rate…');
  String get resetStatus => _t('Đặt lại', 'Reset');

  // ---------- Lý do gợi ý (lưu cùng lịch, theo ngôn ngữ lúc tạo) ----------
  String get mealUsual => _t('Theo giờ ăn quen thuộc của bạn', 'At your usual meal time');
  String mealNearby(String meal) => _t('$meal (quán gần đó)', '$meal (nearby spot)');
  String get nearPrev => _t('Gần điểm trước', 'Near your last stop');

  // ---------- Bản đồ & độ chính xác ----------
  String get directions => _t('Chỉ đường', 'Directions');
  String get viewOnMaps => _t('Xem trên Maps', 'View on Maps');
  String get dayRoute => _t('Lộ trình cả ngày', 'Full-day route');
  String get open24h => _t('Mở cả ngày', 'Open 24 hours');
  String get testReminder => _t('Thử nhắc ngay', 'Test a reminder');
  String get testReminderSub => _t('Sau 10 giây sẽ có một lần nhắc thử. Bạn có thể thoát app để kiểm tra.', 'A test reminder fires in 10 seconds. You can leave the app to check.');
  String get testReminderTitle => _t('Nhắc thử', 'Test reminder');
  String get testReminderBody => _t('Chuông và rung đang hoạt động. Bấm để tắt.', 'Sound and vibration work. Tap to dismiss.');
  String get testReminderScheduled => _t('Đã đặt nhắc thử sau 10 giây.', 'Test reminder set for 10 seconds from now.');
  String get estimated => _t('ước tính', 'est.');
  String get free => _t('Miễn phí', 'Free');
  String get unverifiedNotice => _t(
      'Giá vé và giờ mở cửa hiện là số liệu tham khảo, chưa được xác minh. '
          'Bấm "Xem trên Maps" ở từng điểm để xem giờ mở cửa, địa chỉ và đánh giá mới nhất từ Google.',
      'Ticket prices and opening hours are reference figures and have not been verified. '
          'Tap "View on Maps" on each stop for the latest hours, address and reviews from Google.');
  String get mapsOpenFailed => _t('Không mở được Google Maps', 'Could not open Google Maps');

  // ---------- Gợi ý việc ----------
  String get searchTaskHint =>
      _t('Gõ tên việc hoặc tìm: bóng đá, xem phim, cầu lông…', 'Type or search: football, movie, badminton…');
  String get quickPicks => _t('Gợi ý nhanh', 'Quick picks');
  String get taskType => _t('Loại việc', 'Task type');

  // ---------- Nhắc nhở ----------
  String get reminders => _t('Nhắc nhở', 'Reminders');
  String get remindersOn => _t('Nhắc trước mỗi việc trong lịch', 'Remind me before each planned item');
  String leadTime(int n) => _t('Nhắc trước $n phút', '$n min before');
  String get remindersWebNote => _t(
      'Trên trình duyệt, nhắc nhở hiện khi app đang mở. Cài bản Android để nhận thông báo cả khi đã tắt app.',
      'In the browser, reminders show while the app is open. Install the Android app to get them even when it is closed.');
  String get notifPermissionDenied =>
      _t('Bạn chưa cho phép thông báo. Hãy bật trong cài đặt của máy.', 'Notifications are not allowed. Enable them in system settings.');
  String get itsTime => _t('Đến giờ rồi', "It's time");
  String get upNext => _t('Sắp tới', 'Up next');
  String startsIn(int n) => _t('Bắt đầu sau $n phút', 'Starts in $n min');
  String nextAfter(String time, String title) => _t('Tiếp theo: $time $title', 'Next: $time $title');
  String get remindTomorrow => _t('Nhắc lại ngày mai', 'Remind me tomorrow');
  String get snooze10 => _t('Nhắc lại sau 10 phút', 'Snooze 10 min');
  String get movedToTomorrow => _t('Đã dời sang ngày mai', 'Moved to tomorrow');
  String get postponedLabel => _t('Dời sang mai', 'Moved to tomorrow');
  String get remindersChannel => _t('Nhắc lịch trình', 'Plan reminders');
  String get alarmChannel => _t('Báo thức lịch trình', 'Plan alarms');
  String get alarmStyleTitle => _t('Nhắc kiểu báo thức', 'Alarm-style reminders');
  String get alarmStyleSub => _t(
      'Chuông báo thức kêu và rung liên tục tới khi bạn bấm, hiện cả khi đang khoá máy.',
      'Alarm tone and vibration repeat until you respond, even on the lock screen.');
  String get permsTitle => _t('Cho phép nhắc nhở và vị trí', 'Allow reminders and location');
  String get permsBody => _t(
      'Để nhắc bạn đúng giờ như báo thức (có chuông, rung) kể cả khi đã thoát app, và gợi ý địa điểm '
          'gần bạn chính xác hơn, app cần:\n\n• Thông báo\n• Báo thức & lời nhắc\n• Vị trí chính xác\n\n'
          'Bạn có thể đổi lại trong Cài đặt của điện thoại bất cứ lúc nào.',
      'To remind you on time like an alarm (sound and vibration) even after you leave the app, and to '
          'suggest places near you more accurately, the app needs:\n\n• Notifications\n• Alarms & reminders\n'
          '• Precise location\n\nYou can change this in your phone settings at any time.');
  String get permsAllow => _t('Cho phép', 'Allow');
  String get permsLater => _t('Để sau', 'Not now');
  String get locationTitle => _t('Dùng vị trí của tôi', 'Use my location');
  String get locationSub => _t('Gợi ý thành phố và địa điểm gần bạn', 'Suggest the city and places near you');
  String get locationDenied => _t('Chưa được cấp quyền vị trí. Bật lại trong Cài đặt của điện thoại.',
      'Location permission denied. Enable it in your phone settings.');
  String get nearYou => _t('Gần bạn', 'Near you');
  String get homeHeadline => _t('Ngày của bạn,\ntheo cách của bạn', 'Your day,\nyour way');
  String get partMorning => _t('Buổi sáng', 'Morning');
  String get partAfternoon => _t('Buổi chiều', 'Afternoon');
  String get partEvening => _t('Buổi tối', 'Evening');
  String get partAnytime => _t('Bất kỳ lúc nào', 'Any time');
  String timeToDo(String name) => _t('Đến giờ: $name', 'Time for: $name');
  String get yourArea => _t('Khu vực của bạn', 'Your area');
  String get exploringCity => _t('Đang xem', 'Exploring');
  String distanceKm(String km) => _t('Cách $km km', '$km km away');
  String updateTitle(String v) => _t('Có bản mới $v', 'Version $v is available');
  String get updateBody => _t('Tải bản mới và cài đè lên bản cũ. Dữ liệu của bạn vẫn giữ nguyên.',
      'Download the new version and install it over this one. Your data is kept.');
  String get updateNow => _t('Cập nhật', 'Update');
  String get updateLater => _t('Để sau', 'Later');
  String versionLabel(String v) => _t('Phiên bản $v', 'Version $v');
  String get checkUpdates => _t('Kiểm tra bản mới', 'Check for updates');
  String get upToDate => _t('Bạn đang dùng bản mới nhất.', 'You are on the latest version.');

  // ---------- Chi phí tuỳ chọn ----------
  String get trackBudgetTitle =>
      _t('Tôi muốn tiết kiệm / theo dõi chi phí', 'I want to save money / track spending');
  String get trackBudgetSub => _t(
      'Bật để đặt ngân sách mỗi ngày và xem chi phí ước tính. Tắt nếu bạn không quan tâm.',
      'Turn on to set a daily budget and see estimated costs. Leave off if you do not care.');

  // ---------- Đăng nhập mạng xã hội ----------
  String get continueWithGoogle => _t('Tiếp tục với Google', 'Continue with Google');
  String get orUseEmail => _t('hoặc dùng email', 'or use email');
  String get oauthNeedsSetup => _t(
      'Đăng nhập Google cần cấu hình Supabase và bật nhà cung cấp tương ứng (xem README).',
      'Google sign-in needs Supabase configured with that provider enabled (see README).');

  // ---------- Lời chào ----------
  String greeting(int hour) => hour < 11
      ? _t('Chào buổi sáng', 'Good morning')
      : hour < 14
          ? _t('Chào buổi trưa', 'Good afternoon')
          : hour < 18
              ? _t('Chào buổi chiều', 'Good afternoon')
              : _t('Chào buổi tối', 'Good evening');
  String weekday(DateTime d) => vi
      ? const ['Thứ Hai', 'Thứ Ba', 'Thứ Tư', 'Thứ Năm', 'Thứ Sáu', 'Thứ Bảy', 'Chủ Nhật'][d.weekday - 1]
      : const ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'][d.weekday - 1];
  String dayProgress(int done, int total) =>
      _t('Đã xong $done/$total việc trong lịch', '$done of $total planned items done');
  String get noPlanYet => _t('Chưa xếp lịch cho ngày này', 'No plan for this day yet');
  String tasksWaiting(int n) => _t('$n việc đang chờ xếp lịch', '$n tasks waiting to be planned');
  String get yourTrips => _t('Chuyến đi của bạn', 'Your trips');
  String get whereNext => _t('Đi đâu tiếp theo?', 'Where to next?');
  String stopsCount(int n) => _t('$n điểm đến', '$n stops');
  String matchesInterest(String label) =>
      _t('Hợp sở thích ${label.toLowerCase()}', 'Matches your interest: ${label.toLowerCase()}');
  String get youLikeThis => _t('Bạn hay thích loại này', 'You usually enjoy this');
  String travelMin(int n) => _t('đi ~$n phút', '~$n min away');
  String get peakReason => _t('Giờ tập trung tốt nhất của bạn', 'Your best focus time');
  String usualTime(String t) => _t('Bạn hay làm việc này lúc ~$t', 'You usually do this around $t');
  String get highPriority => _t('Ưu tiên cao', 'High priority');
  String breakAfter(int n) => _t('nghỉ $n phút sau đó', '$n min break after');
  String get fixedTime => _t('Giờ cố định', 'Fixed time');
  String sessionsLeft(String title, int left, int total) =>
      _t('$title ($left/$total phiên còn lại)', '$title ($left/$total sessions left)');

  // ---------- Loại hoạt động ----------
  String category(String c) => switch (c) {
        'nature' => _t('Thiên nhiên', 'Nature'),
        'culture' => _t('Văn hoá - lịch sử', 'Culture & history'),
        'food' => _t('Ẩm thực', 'Food'),
        'cafe' => _t('Cà phê', 'Cafés'),
        'shopping' => _t('Chợ & mua sắm', 'Markets & shopping'),
        'park' => _t('Công viên', 'Parks'),
        'nightlife' => _t('Về đêm', 'Nightlife'),
        'adventure' => _t('Khám phá - mạo hiểm', 'Adventure'),
        'relax' => _t('Thư giãn - biển', 'Relax & beach'),
        'study' => _t('Học tập', 'Study'),
        'work' => _t('Công việc', 'Work'),
        'exercise' => _t('Thể thao', 'Sports & exercise'),
        'entertainment' => _t('Giải trí', 'Entertainment'),
        'health' => _t('Sức khoẻ', 'Health'),
        'family' => _t('Gia đình', 'Family'),
        'chore' => _t('Việc nhà', 'Chores'),
        'personal' => _t('Cá nhân', 'Personal'),
        'social' => _t('Gặp gỡ', 'Social'),
        'meal' => _t('Bữa ăn', 'Meal'),
        _ => c,
      };
}

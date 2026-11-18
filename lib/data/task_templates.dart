import '../utils/text.dart';

/// Thư viện việc thường gặp để người dùng chọn nhanh khi thêm việc.
/// Người dùng vẫn có thể gõ tên bất kỳ (vd. "Xem trận MU - Arsenal").
class TaskTemplate {
  const TaskTemplate(
    this.vi,
    this.en,
    this.category, {
    this.minutes = 60,
    this.focus = false,
    this.fixedMinute,
    this.daily = false,
  });

  final String vi;
  final String en;
  final String category;
  final int minutes;
  final bool focus;

  /// Giờ cố định gợi ý (vd. Thời sự VTV1 19:00). Người dùng có thể đổi.
  final int? fixedMinute;

  /// Thường là thói quen lặp lại mỗi ngày.
  final bool daily;

  String title(bool vi) => vi ? this.vi : en;
}

const taskTemplates = <TaskTemplate>[
  // ---- Thể thao ----
  TaskTemplate('Chạy bộ', 'Running', 'exercise', minutes: 30, daily: true),
  TaskTemplate('Đi bộ', 'Walking', 'exercise', minutes: 30, daily: true),
  TaskTemplate('Tập gym', 'Gym workout', 'exercise', minutes: 60),
  TaskTemplate('Yoga', 'Yoga', 'exercise', minutes: 45),
  TaskTemplate('Bơi lội', 'Swimming', 'exercise', minutes: 60),
  TaskTemplate('Đá bóng', 'Football', 'exercise', minutes: 90),
  TaskTemplate('Đá futsal', 'Futsal', 'exercise', minutes: 60),
  TaskTemplate('Cầu lông', 'Badminton', 'exercise', minutes: 60),
  TaskTemplate('Pickleball', 'Pickleball', 'exercise', minutes: 60),
  TaskTemplate('Tennis', 'Tennis', 'exercise', minutes: 90),
  TaskTemplate('Bóng rổ', 'Basketball', 'exercise', minutes: 60),
  TaskTemplate('Bóng chuyền', 'Volleyball', 'exercise', minutes: 60),
  TaskTemplate('Bóng bàn', 'Table tennis', 'exercise', minutes: 60),
  TaskTemplate('Đạp xe', 'Cycling', 'exercise', minutes: 60),
  TaskTemplate('Võ thuật', 'Martial arts', 'exercise', minutes: 60),
  TaskTemplate('Nhảy / Zumba', 'Dance / Zumba', 'exercise', minutes: 45),
  TaskTemplate('Leo núi / trekking', 'Hiking', 'exercise', minutes: 180),
  TaskTemplate('Giãn cơ', 'Stretching', 'exercise', minutes: 15, daily: true),

  // ---- Giải trí ----
  TaskTemplate('Xem thời sự', 'Watch the news', 'entertainment', minutes: 45, fixedMinute: 19 * 60, daily: true),
  TaskTemplate('Xem TV', 'Watch TV', 'entertainment', minutes: 60),
  TaskTemplate('Xem phim', 'Watch a movie', 'entertainment', minutes: 120),
  TaskTemplate('Xem phim bộ', 'Watch a series', 'entertainment', minutes: 60),
  TaskTemplate('Xem bóng đá', 'Watch football', 'entertainment', minutes: 120),
  TaskTemplate('Xem YouTube', 'Watch YouTube', 'entertainment', minutes: 30),
  TaskTemplate('Chơi game', 'Play games', 'entertainment', minutes: 60),
  TaskTemplate('Nghe nhạc / podcast', 'Music / podcast', 'entertainment', minutes: 30),
  TaskTemplate('Đọc truyện', 'Read comics / novels', 'entertainment', minutes: 30),
  TaskTemplate('Lướt mạng xã hội', 'Social media', 'entertainment', minutes: 20),
  TaskTemplate('Đi xem phim rạp', 'Cinema', 'entertainment', minutes: 150),
  TaskTemplate('Hát karaoke', 'Karaoke', 'entertainment', minutes: 120),
  TaskTemplate('Chơi nhạc cụ', 'Play an instrument', 'entertainment', minutes: 45),
  TaskTemplate('Vẽ / làm đồ thủ công', 'Drawing / crafts', 'entertainment', minutes: 60),

  // ---- Học tập ----
  TaskTemplate('Học tiếng Anh', 'Study English', 'study', minutes: 60, focus: true, daily: true),
  TaskTemplate('Ôn thi', 'Exam revision', 'study', minutes: 120, focus: true),
  TaskTemplate('Làm bài tập', 'Homework', 'study', minutes: 90, focus: true),
  TaskTemplate('Học online', 'Online course', 'study', minutes: 60, focus: true),
  TaskTemplate('Học lập trình', 'Learn programming', 'study', minutes: 90, focus: true),
  TaskTemplate('Học Toán', 'Study maths', 'study', minutes: 60, focus: true),
  TaskTemplate('Đọc sách', 'Read a book', 'study', minutes: 45, daily: true),
  TaskTemplate('Học từ vựng', 'Vocabulary practice', 'study', minutes: 20, daily: true),
  TaskTemplate('Đi học thêm', 'Tutoring class', 'study', minutes: 90),

  // ---- Công việc ----
  TaskTemplate('Làm việc tập trung', 'Deep work', 'work', minutes: 120, focus: true),
  TaskTemplate('Họp', 'Meeting', 'work', minutes: 60),
  TaskTemplate('Trả lời email', 'Answer emails', 'work', minutes: 30),
  TaskTemplate('Viết báo cáo', 'Write a report', 'work', minutes: 90, focus: true),
  TaskTemplate('Gọi khách hàng', 'Client calls', 'work', minutes: 30),
  TaskTemplate('Lên kế hoạch tuần', 'Weekly planning', 'work', minutes: 30, focus: true),
  TaskTemplate('Làm thêm / freelance', 'Side job / freelance', 'work', minutes: 120, focus: true),

  // ---- Việc nhà ----
  TaskTemplate('Nấu ăn', 'Cooking', 'chore', minutes: 60, daily: true),
  TaskTemplate('Rửa bát', 'Wash the dishes', 'chore', minutes: 20, daily: true),
  TaskTemplate('Giặt đồ', 'Laundry', 'chore', minutes: 30),
  TaskTemplate('Phơi / gấp quần áo', 'Fold clothes', 'chore', minutes: 20),
  TaskTemplate('Dọn nhà', 'Clean the house', 'chore', minutes: 45),
  TaskTemplate('Lau nhà', 'Mop the floor', 'chore', minutes: 20),
  TaskTemplate('Tưới cây', 'Water the plants', 'chore', minutes: 15, daily: true),
  TaskTemplate('Đổ rác', 'Take out the trash', 'chore', minutes: 10),
  TaskTemplate('Chăm thú cưng', 'Pet care', 'chore', minutes: 30, daily: true),
  TaskTemplate('Sửa đồ trong nhà', 'Home repairs', 'chore', minutes: 60),

  // ---- Sức khoẻ ----
  TaskTemplate('Uống thuốc', 'Take medicine', 'health', minutes: 5, daily: true),
  TaskTemplate('Ngủ trưa', 'Nap', 'health', minutes: 30, daily: true),
  TaskTemplate('Thiền', 'Meditation', 'health', minutes: 15, daily: true),
  TaskTemplate('Khám bệnh', 'Doctor appointment', 'health', minutes: 90),
  TaskTemplate('Đi nha sĩ', 'Dentist', 'health', minutes: 60),
  TaskTemplate('Chăm sóc da', 'Skincare', 'health', minutes: 15, daily: true),
  TaskTemplate('Massage / xông hơi', 'Massage / sauna', 'health', minutes: 60),

  // ---- Gia đình ----
  TaskTemplate('Đưa đón con', 'School run', 'family', minutes: 30),
  TaskTemplate('Ăn cơm cùng gia đình', 'Family dinner', 'family', minutes: 60),
  TaskTemplate('Gọi điện cho bố mẹ', 'Call your parents', 'family', minutes: 20),
  TaskTemplate('Chơi với con', 'Play with the kids', 'family', minutes: 60),
  TaskTemplate('Kèm con học', 'Help kids with homework', 'family', minutes: 60, focus: true),
  TaskTemplate('Về thăm ông bà', 'Visit grandparents', 'family', minutes: 180),

  // ---- Gặp gỡ ----
  TaskTemplate('Cà phê với bạn', 'Coffee with friends', 'social', minutes: 90),
  TaskTemplate('Hẹn hò', 'Date', 'social', minutes: 120),
  TaskTemplate('Ăn tối với bạn bè', 'Dinner with friends', 'social', minutes: 120),
  TaskTemplate('Dự tiệc / sinh nhật', 'Party / birthday', 'social', minutes: 180),
  TaskTemplate('Đám cưới', 'Wedding', 'social', minutes: 180),
  TaskTemplate('Hoạt động tình nguyện', 'Volunteering', 'social', minutes: 120),

  // ---- Mua sắm ----
  TaskTemplate('Đi chợ', 'Grocery shopping', 'shopping', minutes: 45),
  TaskTemplate('Đi siêu thị', 'Supermarket', 'shopping', minutes: 60),
  TaskTemplate('Mua sắm quần áo', 'Clothes shopping', 'shopping', minutes: 90),
  TaskTemplate('Thanh toán hoá đơn', 'Pay bills', 'shopping', minutes: 15),

  // ---- Cá nhân ----
  TaskTemplate('Viết nhật ký', 'Journaling', 'personal', minutes: 15, daily: true),
  TaskTemplate('Cắt tóc', 'Haircut', 'personal', minutes: 45),
  TaskTemplate('Đi lễ chùa / nhà thờ', 'Temple / church', 'personal', minutes: 90),
  TaskTemplate('Sắp xếp đồ đạc', 'Tidy up belongings', 'personal', minutes: 30),
  TaskTemplate('Rửa xe', 'Wash the car / bike', 'personal', minutes: 30),
  TaskTemplate('Làm giấy tờ', 'Paperwork', 'personal', minutes: 60, focus: true),
];

/// Tìm thói quen mẫu theo tên (không phân biệt dấu, cả tiếng Việt và tiếng Anh).
/// Mọi từ gõ vào đều phải có trong tên, không cần đúng thứ tự ("bong da" -> "Đá bóng").
List<TaskTemplate> searchTemplates(String query, {int limit = 8}) {
  final q = foldVietnamese(query.trim());
  if (q.isEmpty) return const [];
  final words = q.split(RegExp(r'\s+'));
  final starts = <TaskTemplate>[];
  final contains = <TaskTemplate>[];
  for (final t in taskTemplates) {
    final names = [foldVietnamese(t.vi), foldVietnamese(t.en)];
    if (names.any((n) => n.startsWith(q))) {
      starts.add(t);
    } else if (names.any((n) => words.every(n.contains))) {
      contains.add(t);
    }
  }
  return [...starts, ...contains].take(limit).toList();
}

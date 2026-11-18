import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/models/trip_prefs.dart';
import 'package:travel_planner/utils/format.dart';
import 'package:travel_planner/utils/text.dart';

void main() {
  group('Tìm kiếm theo cụm từ', () {
    test('"phú quốc" chỉ khớp Phú Quốc, không khớp các tên có chữ "quốc" lẻ', () {
      expect(phraseMatch('Phú Quốc', 'phu quoc'), isTrue);
      expect(phraseMatch('Chợ đêm Phú Quốc', 'Phú Quốc'), isTrue);
      expect(phraseMatch('Vườn quốc gia Phước Bình', 'phu quoc'), isFalse);
      expect(phraseMatch('Văn Miếu – Quốc Tử Giám', 'phú quốc'), isFalse);
      expect(phraseMatch('Hội An', 'phu quoc'), isFalse);
    });

    test('từ cuối đang gõ dở vẫn khớp phần đầu', () {
      expect(phraseMatch('Phú Quốc', 'phu qu'), isTrue);
      expect(phraseMatch('Đà Lạt', 'da'), isTrue);
      expect(phraseMatch('Đà Lạt', 'a lat'), isFalse);
    });
  });

  group('Ngân sách chuyến đi', () {
    test('tổng ngân sách chia đều theo số ngày', () {
      const p = TripPrefs(totalBudget: 3000000, days: 3);
      expect(p.dailyBudget, 1000000);
      expect(p.copyWith(days: 4).dailyBudget, 750000);
    });

    test('dữ liệu cũ (ngân sách theo ngày) đổi sang tổng cả chuyến', () {
      final p = TripPrefs.fromJson({'daily_budget': 500000, 'days': 2});
      expect(p.totalBudget, 1000000);
    });

    test('định dạng hàng nghìn', () {
      expect(groupThousands(3000000), '3.000.000');
      expect(groupThousands(0), '0');
    });
  });
}

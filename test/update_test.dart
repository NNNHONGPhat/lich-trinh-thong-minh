import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/services/update_checker.dart';

void main() {
  test('So sánh phiên bản', () {
    expect(compareVersions('1.3.0', '1.2.0'), greaterThan(0));
    expect(compareVersions('1.10.0', '1.9.9'), greaterThan(0));
    expect(compareVersions('1.2.0', '1.2.0'), 0);
    expect(compareVersions('1.2.0', '1.3.0'), lessThan(0));
    expect(compareVersions('2.0', '1.9.9+50'), greaterThan(0));
  });

  test('Không tự kiểm tra cập nhật khi chạy test', () {
    expect(UpdateChecker.supported, isFalse);
  });
}

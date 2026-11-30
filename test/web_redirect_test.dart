import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/services/supabase_repository.dart';

void main() {
  test('Web: quay về đúng trang app, bỏ mã đăng nhập và fragment', () {
    const page = 'https://nnnhongphat.github.io/lich-trinh-thong-minh-app/';
    expect(webRedirect(Uri.parse(page)), page);
    expect(webRedirect(Uri.parse('$page?code=abc#/')), page);
  });
}

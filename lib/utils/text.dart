const _groups = {
  'a': 'àáạảãâầấậẩẫăằắặẳẵ',
  'e': 'èéẹẻẽêềếệểễ',
  'i': 'ìíịỉĩ',
  'o': 'òóọỏõôồốộổỗơờớợởỡ',
  'u': 'ùúụủũưừứựửữ',
  'y': 'ỳýỵỷỹ',
  'd': 'đ',
};

final Map<String, String> _map = {
  for (final e in _groups.entries)
    for (final ch in e.value.split('')) ch: e.key,
};

/// Bỏ dấu tiếng Việt và chữ hoa để tìm kiếm ("Đá bóng" -> "da bong").
String foldVietnamese(String input) {
  final lower = input.toLowerCase();
  final buf = StringBuffer();
  for (final ch in lower.split('')) {
    buf.write(_map[ch] ?? ch);
  }
  return buf.toString();
}

final _nonWord = RegExp(r'[^a-z0-9]+');

/// Tách chuỗi đã bỏ dấu thành các từ.
List<String> foldedWords(String input) =>
    foldVietnamese(input).split(_nonWord).where((w) => w.isNotEmpty).toList();

/// Tìm theo cụm từ: các từ của [query] phải đứng liền nhau trong [text], đúng nguyên từ,
/// riêng từ cuối chỉ cần khớp phần đầu (đang gõ dở). Vì vậy "phu quoc" khớp "Phú Quốc"
/// nhưng không khớp "Vườn quốc gia Phước Bình" hay "Quốc Tử Giám".
bool phraseMatch(String text, String query) {
  final q = foldedWords(query);
  if (q.isEmpty) return true;
  final t = foldedWords(text);
  for (var i = 0; i + q.length <= t.length; i++) {
    var ok = true;
    for (var j = 0; j < q.length && ok; j++) {
      final last = j == q.length - 1;
      ok = last ? t[i + j].startsWith(q[j]) : t[i + j] == q[j];
    }
    if (ok) return true;
  }
  return false;
}

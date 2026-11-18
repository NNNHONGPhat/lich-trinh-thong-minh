// Server tĩnh nhỏ để mở bản web của app từ điện thoại trong cùng mạng Wi-Fi.
// Dùng: dart tool/serve.dart build/web 8080   (hoặc bấm đúp chay_app.bat)
import 'dart:io';

const _types = {
  'html': 'text/html; charset=utf-8',
  'js': 'text/javascript',
  'mjs': 'text/javascript',
  'json': 'application/json',
  'css': 'text/css',
  'wasm': 'application/wasm',
  'png': 'image/png',
  'jpg': 'image/jpeg',
  'jpeg': 'image/jpeg',
  'webp': 'image/webp',
  'gif': 'image/gif',
  'ico': 'image/x-icon',
  'svg': 'image/svg+xml',
  'ttf': 'font/ttf',
  'otf': 'font/otf',
  'bin': 'application/octet-stream',
};

Future<void> main(List<String> args) async {
  final root = Directory(args[0]).absolute.path;
  final port = int.parse(args[1]);
  final server = await HttpServer.bind(InternetAddress.anyIPv4, port);
  stdout.writeln('READY http://0.0.0.0:$port serving $root');
  // Mỗi yêu cầu xử lý riêng: một kết nối bị ngắt giữa chừng (vd. điện thoại tải
  // lại trang) không được làm dừng cả server.
  server.listen((req) async {
    try {
      var path = Uri.decodeComponent(req.uri.path);
      if (path == '/' || path.isEmpty) path = '/index.html';
      var file = File('$root$path');
      if (path.contains('..') || !file.existsSync()) file = File('$root/index.html');
      final ext = file.path.split('.').last.toLowerCase();
      req.response.headers
        ..contentType = ContentType.parse(_types[ext] ?? 'application/octet-stream')
        ..set('Cache-Control', 'no-cache');
      await req.response.addStream(file.openRead());
      await req.response.close();
    } catch (e) {
      stderr.writeln('request failed: ${req.uri.path}: $e');
      try {
        await req.response.close();
      } catch (_) {}
    }
  });
}

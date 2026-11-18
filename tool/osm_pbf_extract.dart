// Trích quán ăn, cà phê, chợ, công viên quanh các điểm đến từ file OpenStreetMap
// .osm.pbf (vd. bản Việt Nam của Geofabrik) — không cần máy chủ Overpass.
//
//   dart run tool/osm_pbf_extract.dart <vietnam.osm.pbf> <thư mục ra>
//
// Ghi mỗi điểm đến + loại địa điểm một file "<tên>__<food|cafe|market|park>.json"
// cùng định dạng với Overpass ({"elements": [...]}) để tool/build_osm.ps1 xử lý tiếp.
// Dữ liệu © OpenStreetMap contributors (ODbL).
import 'dart:collection';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

/// Bộ đọc protobuf tối giản.
class Pb {
  Pb(this.b, [this.p = 0, int? end]) : end = end ?? b.length;
  final Uint8List b;
  int p;
  final int end;

  bool get more => p < end;

  int varint() {
    var r = 0, s = 0;
    while (true) {
      final x = b[p++];
      r |= (x & 0x7f) << s;
      if (x < 0x80) return r;
      s += 7;
    }
  }

  static int zz(int n) => (n >>> 1) ^ -(n & 1);

  (int, int) key() {
    final k = varint();
    return (k >> 3, k & 7);
  }

  Uint8List bytes() {
    final l = varint();
    final r = Uint8List.sublistView(b, p, p + l);
    p += l;
    return r;
  }

  Pb sub() {
    final l = varint();
    final r = Pb(b, p, p + l);
    p += l;
    return r;
  }

  void skip(int wire) {
    switch (wire) {
      case 0:
        varint();
      case 1:
        p += 8;
      case 2:
        // Đọc độ dài TRƯỚC: "p += varint()" sẽ cộng vào giá trị p cũ, bỏ sót các byte độ dài.
        final len = varint();
        p += len;
      case 5:
        p += 4;
      default:
        throw FormatException('wire type $wire');
    }
  }

  List<int> packed({bool signed = false}) {
    final s = sub();
    final out = <int>[];
    while (s.more) {
      final v = s.varint();
      out.add(signed ? zz(v) : v);
    }
    return out;
  }
}

class Hub {
  Hub(this.name, this.lat, this.lng, this.radius);
  final String name;
  final double lat, lng, radius;
}

double dist(double a1, double o1, double a2, double o2) {
  const d = pi / 180;
  final x = sin((a2 - a1) * d / 2), y = sin((o2 - o1) * d / 2);
  final h = x * x + cos(a1 * d) * cos(a2 * d) * y * y;
  return 2 * 6371000 * asin(sqrt(h));
}

const radii = {
  'TP. Hồ Chí Minh': 3000.0, 'Hà Nội': 3000.0, 'Đà Nẵng': 4000.0, 'Hải Phòng': 4000.0, 'Cần Thơ': 4000.0,
  'Sa Pa': 8000.0, 'Phong Nha': 12000.0, 'Hà Giang': 8000.0, 'Cát Bà': 8000.0, 'Côn Đảo': 10000.0,
  'Phú Quốc': 12000.0, 'Mộc Châu': 8000.0,
};

late List<Hub> hubs;

/// Điểm đến gần nhất trong bán kính, hoặc null.
Hub? hubFor(double lat, double lng) {
  Hub? best;
  var bestD = double.infinity;
  for (final h in hubs) {
    final d = dist(lat, lng, h.lat, h.lng);
    if (d <= h.radius && d < bestD) {
      bestD = d;
      best = h;
    }
  }
  return best;
}

String? kindOf(Map<String, String> t) => switch ((t['amenity'], t['leisure'])) {
      ('restaurant', _) => 'food',
      ('cafe', _) => 'cafe',
      ('marketplace', _) => 'market',
      (_, 'park') => 'park',
      _ => null,
    };

/// Đọc lần lượt các khối dữ liệu (PrimitiveBlock) trong file .pbf.
Iterable<Uint8List> blocks(String path) sync* {
  final f = File(path).openSync();
  try {
    final zlib = ZLibCodec();
    while (true) {
      final lenBytes = f.readSync(4);
      if (lenBytes.length < 4) break;
      final len = ByteData.sublistView(lenBytes).getInt32(0);
      final header = Pb(f.readSync(len));
      var type = '', size = 0;
      while (header.more) {
        final (fld, w) = header.key();
        if (fld == 1) {
          type = utf8.decode(header.bytes());
        } else if (fld == 3) {
          size = header.varint();
        } else {
          header.skip(w);
        }
      }
      final blob = Pb(f.readSync(size));
      Uint8List? data;
      while (blob.more) {
        final (fld, w) = blob.key();
        if (fld == 1) {
          data = blob.bytes();
        } else if (fld == 3) {
          data = Uint8List.fromList(zlib.decode(blob.bytes()));
        } else {
          blob.skip(w);
        }
      }
      if (type == 'OSMData' && data != null) yield data;
    }
  } finally {
    f.closeSync();
  }
}

class Block {
  Block(Uint8List data) {
    final pb = Pb(data);
    while (pb.more) {
      final (fld, w) = pb.key();
      switch (fld) {
        case 1:
          final st = pb.sub();
          while (st.more) {
            final (f2, w2) = st.key();
            if (f2 == 1) {
              strings.add(utf8.decode(st.bytes(), allowMalformed: true));
            } else {
              st.skip(w2);
            }
          }
        case 2:
          groups.add(pb.sub());
        case 17:
          granularity = pb.varint();
        case 19:
          latOffset = pb.varint();
        case 20:
          lonOffset = pb.varint();
        default:
          pb.skip(w);
      }
    }
  }

  final strings = <String>[];
  final groups = <Pb>[];
  int granularity = 100, latOffset = 0, lonOffset = 0;

  double lat(int v) => 1e-9 * (latOffset + granularity * v);
  double lon(int v) => 1e-9 * (lonOffset + granularity * v);
}

void main(List<String> args) {
  if (args.length < 2) {
    stderr.writeln('usage: dart run tool/osm_pbf_extract.dart <file.osm.pbf> <outDir>');
    exit(64);
  }
  final pbf = args[0];
  final outDir = Directory(args[1])..createSync(recursive: true);
  final vn = jsonDecode(File('assets/data/places_vn.json').readAsStringSync()) as Map<String, dynamic>;
  hubs = [
    for (final h in (vn['hubs'] as List).cast<Map<String, dynamic>>())
      Hub(h['name'] as String, (h['lat'] as num).toDouble(), (h['lng'] as num).toDouble(),
          radii[h['name']] ?? 6000),
  ];

  // hub -> kind -> elements
  final out = <String, Map<String, List<Map<String, dynamic>>>>{};
  void add(Hub h, String kind, Map<String, dynamic> e) =>
      ((out[h.name] ??= {})[kind] ??= []).add(e);

  // Lượt 1: node đúng loại (đa số quán ăn/cà phê là node) + way ứng viên (công viên, chợ).
  final candidateWays = <int, (Map<String, String>, List<int>)>{};
  final neededNodes = HashSet<int>();
  var nBlocks = 0;
  final sw = Stopwatch()..start();
  for (final data in blocks(pbf)) {
    nBlocks++;
    final blk = Block(data);
    for (final g in blk.groups) {
      while (g.more) {
        final (fld, w) = g.key();
        if (fld == 2) {
          final dn = g.sub();
          var ids = <int>[], lats = <int>[], lons = <int>[], kv = <int>[];
          while (dn.more) {
            final (f2, w2) = dn.key();
            switch (f2) {
              case 1:
                ids = dn.packed(signed: true);
              case 8:
                lats = dn.packed(signed: true);
              case 9:
                lons = dn.packed(signed: true);
              case 10:
                kv = dn.packed();
              default:
                dn.skip(w2);
            }
          }
          var id = 0, la = 0, lo = 0, k = 0;
          for (var i = 0; i < ids.length; i++) {
            id += ids[i];
            la += lats[i];
            lo += lons[i];
            if (kv.isEmpty) continue;
            Map<String, String>? tags;
            final start = k;
            var interesting = false;
            while (kv[k] != 0) {
              final key = blk.strings[kv[k]], val = blk.strings[kv[k + 1]];
              if ((key == 'amenity' && (val == 'restaurant' || val == 'cafe' || val == 'marketplace')) ||
                  (key == 'leisure' && val == 'park')) {
                interesting = true;
              }
              k += 2;
            }
            k++; // bỏ số 0 kết thúc
            if (!interesting) continue;
            tags = {};
            for (var j = start; kv[j] != 0; j += 2) {
              tags[blk.strings[kv[j]]] = blk.strings[kv[j + 1]];
            }
            if (tags['name'] == null) continue;
            final kind = kindOf(tags);
            final lat = blk.lat(la), lng = blk.lon(lo);
            final h = hubFor(lat, lng);
            if (kind == null || h == null) continue;
            add(h, kind, {'type': 'node', 'id': id, 'lat': lat, 'lon': lng, 'tags': tags});
          }
        } else if (fld == 3) {
          final way = g.sub();
          var id = 0;
          var keys = <int>[], vals = <int>[], refs = <int>[];
          while (way.more) {
            final (f2, w2) = way.key();
            switch (f2) {
              case 1:
                id = way.varint();
              case 2:
                keys = way.packed();
              case 3:
                vals = way.packed();
              case 8:
                refs = way.packed(signed: true);
              default:
                way.skip(w2);
            }
          }
          var interesting = false;
          for (var j = 0; j < keys.length; j++) {
            final key = blk.strings[keys[j]], val = blk.strings[vals[j]];
            if ((key == 'leisure' && val == 'park') || (key == 'amenity' && (val == 'marketplace' || val == 'restaurant' || val == 'cafe'))) {
              interesting = true;
            }
          }
          if (!interesting) continue;
          final tags = {for (var j = 0; j < keys.length; j++) blk.strings[keys[j]]: blk.strings[vals[j]]};
          if (tags['name'] == null) continue;
          var r = 0;
          final abs = [for (final d in refs) r += d];
          candidateWays[id] = (tags, abs);
          neededNodes.addAll(abs);
        } else {
          g.skip(w);
        }
      }
    }
    if (nBlocks % 500 == 0) stdout.writeln('pass 1: $nBlocks blocks, ${sw.elapsed.inSeconds}s');
  }
  stdout.writeln('pass 1 done: ${candidateWays.length} candidate ways, ${neededNodes.length} nodes needed');

  // Lượt 2: lấy toạ độ các node của way ứng viên để tính tâm.
  final coords = <int, (double, double)>{};
  for (final data in blocks(pbf)) {
    final blk = Block(data);
    var sawWays = false;
    for (final g in blk.groups) {
      while (g.more) {
        final (fld, w) = g.key();
        if (fld == 2) {
          final dn = g.sub();
          var ids = <int>[], lats = <int>[], lons = <int>[];
          while (dn.more) {
            final (f2, w2) = dn.key();
            switch (f2) {
              case 1:
                ids = dn.packed(signed: true);
              case 8:
                lats = dn.packed(signed: true);
              case 9:
                lons = dn.packed(signed: true);
              default:
                dn.skip(w2);
            }
          }
          var id = 0, la = 0, lo = 0;
          for (var i = 0; i < ids.length; i++) {
            id += ids[i];
            la += lats[i];
            lo += lons[i];
            if (neededNodes.contains(id)) coords[id] = (blk.lat(la), blk.lon(lo));
          }
        } else {
          if (fld == 3) sawWays = true;
          g.skip(w);
        }
      }
    }
    if (sawWays) break; // node luôn đứng trước way trong file đã sắp xếp
  }
  for (final MapEntry(key: id, value: (tags, refs)) in candidateWays.entries) {
    final pts = [for (final r in refs) ?coords[r]];
    if (pts.isEmpty) continue;
    final lat = pts.map((p) => p.$1).reduce((a, b) => a + b) / pts.length;
    final lng = pts.map((p) => p.$2).reduce((a, b) => a + b) / pts.length;
    final kind = kindOf(tags);
    final h = hubFor(lat, lng);
    if (kind == null || h == null) continue;
    add(h, kind, {'type': 'way', 'id': id, 'center': {'lat': lat, 'lon': lng}, 'tags': tags});
  }

  var total = 0;
  for (final h in hubs) {
    final safe = h.name.replaceAll(RegExp(r'[^\p{L}\p{N}]+', unicode: true), '_');
    final kinds = out[h.name] ?? {};
    for (final kind in ['food', 'cafe', 'market', 'park']) {
      final els = kinds[kind] ?? const [];
      total += els.length;
      File('${outDir.path}/${safe}__$kind.json').writeAsStringSync(jsonEncode({'elements': els}));
    }
    stdout.writeln('${h.name.padRight(16)} ${[for (final k in ['food', 'cafe', 'market', 'park']) '$k=${(kinds[k] ?? const []).length}'].join(' ')}');
  }
  stdout.writeln('wrote $total elements in ${sw.elapsed.inSeconds}s');
}

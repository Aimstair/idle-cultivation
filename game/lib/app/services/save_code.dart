// Export save code (Settings, M1-PLAN §2.4): base64(gzip(save json)). Phones compress with dart:io's
// GZipCodec; the web build (dev screenshots) has no zlib, so it writes a valid gzip stream made of
// stored (uncompressed) deflate blocks. Either decodes with any gunzip.

import 'dart:convert';
import 'dart:typed_data';
import 'save_code_io.dart' if (dart.library.js_interop) 'save_code_web.dart' as impl;

String exportSaveCode(String json) => base64.encode(impl.gzip(utf8.encode(json)));

/// A gzip member with stored deflate blocks (RFC 1951 §3.2.4, RFC 1952).
Uint8List gzipStored(List<int> data) {
  final out = BytesBuilder();
  out.add(const [0x1f, 0x8b, 8, 0, 0, 0, 0, 0, 0, 255]);
  var i = 0;
  do {
    final n = (data.length - i).clamp(0, 65535);
    final last = i + n >= data.length;
    out.addByte(last ? 1 : 0);
    out.add([n & 255, n >> 8, ~n & 255, (~n >> 8) & 255]);
    out.add(data.sublist(i, i + n));
    i += n;
  } while (i < data.length);
  void u32(int v) => out.add([v & 255, (v >> 8) & 255, (v >> 16) & 255, (v >> 24) & 255]);
  u32(_crc32(data));
  u32(data.length);
  return out.toBytes();
}

final _table = List<int>.generate(256, (n) {
  var c = n;
  for (var k = 0; k < 8; k++) {
    c = (c & 1) != 0 ? 0xEDB88320 ^ (c >>> 1) : c >>> 1;
  }
  return c;
});

int _crc32(List<int> data) {
  var c = 0xFFFFFFFF;
  for (final b in data) {
    c = _table[(c ^ b) & 255] ^ (c >>> 8);
  }
  return (c ^ 0xFFFFFFFF) & 0xFFFFFFFF;
}

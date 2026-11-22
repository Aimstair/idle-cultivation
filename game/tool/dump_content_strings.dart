// Prints every content def's English line as JSON (key -> English): the ContentText keys of
// lib/core/content/strings.dart. tool/l10n.py runs it (`dart run tool/dump_content_strings.dart`).
import 'dart:convert';
import 'dart:io';
import 'package:idle_cultivation/core/data.dart';

void main() {
  final m = contentStringsEn();
  stdout.write(jsonEncode({for (final k in m.keys.toList()..sort()) k: m[k]}));
}

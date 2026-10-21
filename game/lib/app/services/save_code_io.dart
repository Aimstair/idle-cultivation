import 'dart:io';

List<int> gzip(List<int> data) => GZipCodec(level: 9).encode(data);

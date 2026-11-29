// ui_core 1.0.0 (core_r7 entry 4): RawCapCenter.capHeightFactorOf reads
// the cap height factor a font file declares.
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

// A font file of two tables, head and OS/2, as much of each as is read.
ByteData sfnt({
  int version = 0x00010000,
  int unitsPerEm = 2048,
  int os2Version = 4,
  int capHeight = 1456,
  bool collection = false,
}) {
  final base = collection ? 16 : 0;
  const directory = 12 + 2 * 16;
  final head = base + directory;
  final os2 = head + 54;
  final bytes = ByteData(os2 + 96);
  if (collection) {
    bytes
      ..setUint32(0, 0x74746366) // ttcf
      ..setUint32(4, 0x00010000)
      ..setUint32(8, 1)
      ..setUint32(12, base);
  }
  bytes
    ..setUint32(base, version)
    ..setUint16(base + 4, 2)
    ..setUint32(base + 12, 0x68656164) // head
    ..setUint32(base + 20, head)
    ..setUint32(base + 24, 54)
    ..setUint32(base + 28, 0x4F532F32) // OS/2
    ..setUint32(base + 36, os2)
    ..setUint32(base + 40, 96)
    ..setUint16(head + 18, unitsPerEm)
    ..setUint16(os2, os2Version)
    ..setInt16(os2 + 88, capHeight);
  return bytes;
}

void main() {
  test('reads sCapHeight over unitsPerEm', () {
    expect(RawCapCenter.capHeightFactorOf(sfnt()), 1456 / 2048);
    expect(
      RawCapCenter.capHeightFactorOf(
        sfnt(version: 0x4F54544F, unitsPerEm: 1000, capHeight: 700),
      ),
      0.7,
    );
    expect(RawCapCenter.capHeightFactorOf(sfnt(collection: true)), 1456 / 2048);
  });

  test('null where the file declares no cap height or is no font file', () {
    expect(RawCapCenter.capHeightFactorOf(sfnt(os2Version: 1)), isNull);
    expect(RawCapCenter.capHeightFactorOf(sfnt(capHeight: 0)), isNull);
    expect(RawCapCenter.capHeightFactorOf(sfnt(unitsPerEm: 0)), isNull);
    expect(
      RawCapCenter.capHeightFactorOf(sfnt(version: 0x774F4632)), // wOF2
      isNull,
    );
    expect(RawCapCenter.capHeightFactorOf(ByteData(6)), isNull);
    final cut = sfnt();
    expect(
      RawCapCenter.capHeightFactorOf(cut.buffer.asByteData(0, 60)),
      isNull,
    );
  });

  test("Flutter's Roboto reads 0.711, as the doc's table says", () {
    final root = Platform.environment['FLUTTER_ROOT'];
    final file = File(
      '$root/bin/cache/artifacts/material_fonts/Roboto-Regular.ttf',
    );
    if (root == null || !file.existsSync()) {
      markTestSkipped('no Roboto beside this Flutter');
      return;
    }
    final bytes = file.readAsBytesSync();
    expect(
      RawCapCenter.capHeightFactorOf(ByteData.sublistView(bytes)),
      closeTo(0.711, 0.0005),
    );
  });
}

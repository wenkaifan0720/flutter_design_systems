// loadFontManifest: the fonts a check that reads pixels needs, from the
// package's FontManifest.json.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/ui_core_test.dart';

final _materialFonts =
    '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts';

// Assets from a map, counting what is read.
class _Bundle extends CachingAssetBundle {
  _Bundle(this.files);

  final Map<String, List<int>> files;
  final reads = <String>[];

  @override
  Future<ByteData> load(String key) async {
    final bytes = files[key];
    if (bytes == null) throw FlutterError('no asset $key');
    reads.add(key);
    return ByteData.sublistView(Uint8List.fromList(bytes));
  }
}

double _width(String text, String family) {
  final painter = TextPainter(
    text: TextSpan(
      text: text,
      style: TextStyle(fontFamily: family, fontSize: 20),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  final width = painter.width;
  painter.dispose();
  return width;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('loads each family the manifest lists, from its assets', () async {
    final bundle = _Bundle({
      'FontManifest.json': utf8.encode(
        json.encode([
          {
            'family': 'Probe Sans',
            'fonts': [
              {'asset': 'fonts/Probe-Regular.ttf'},
              {'asset': 'fonts/Probe-Bold.ttf', 'weight': 700},
            ],
          },
        ]),
      ),
      'fonts/Probe-Regular.ttf': File('$_materialFonts/Roboto-Regular.ttf')
          .readAsBytesSync(),
      'fonts/Probe-Bold.ttf': File('$_materialFonts/Roboto-Bold.ttf')
          .readAsBytesSync(),
    });
    // The test's own font draws every letter one em wide.
    expect(_width('i', 'Probe Sans'), _width('W', 'Probe Sans'));
    await loadFontManifest(bundle: bundle);
    expect(bundle.reads, [
      'FontManifest.json',
      'fonts/Probe-Regular.ttf',
      'fonts/Probe-Bold.ttf',
    ]);
    expect(_width('i', 'Probe Sans'), lessThan(_width('W', 'Probe Sans') / 2));
  });

  test('an empty manifest loads nothing', () async {
    final bundle = _Bundle({'FontManifest.json': utf8.encode('[]')});
    await loadFontManifest(bundle: bundle);
    expect(bundle.reads, ['FontManifest.json']);
  });

  test("reads the package's own manifest by default", () async {
    await loadFontManifest();
  });
}

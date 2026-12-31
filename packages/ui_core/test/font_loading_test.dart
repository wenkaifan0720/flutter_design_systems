// rawLoadFonts: every file for itself, so one that can't be fetched is
// reported by name and the rest are registered; the future always completes,
// or an app that waits for it before runApp never starts.
@Tags(['alone'])
library;

import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

// Roboto, from the Flutter that runs the test.
final ByteData _roboto = ByteData.sublistView(
  File(
    '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/'
    'material_fonts/Roboto-Regular.ttf',
  ).readAsBytesSync(),
);

// Roboto under every name but the files that fail.
class _Bundle extends CachingAssetBundle {
  // How often each file was asked for.
  final Map<String, int> asked = {};

  // A file that fails this many times before it arrives.
  final Map<String, int> late = {'fonts/Late.ttf': 2};

  @override
  Future<ByteData> load(String key) async {
    final n = asked[key] = (asked[key] ?? 0) + 1;
    if (key.endsWith('Missing.ttf') || n <= (late[key] ?? 0)) {
      throw FlutterError('Unable to load asset: "$key".');
    }
    return _roboto;
  }
}

// Whether [family] is registered: the test font's glyphs are all an em wide.
bool _registered(String family) {
  final painter = TextPainter(
    text: TextSpan(
      text: 'iiii',
      style: TextStyle(fontFamily: family, fontSize: 20),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  final width = painter.width;
  painter.dispose();
  return width < 40;
}

void main() {
  testWidgets('a file that fails is reported by name and stops no other', (
    tester,
  ) async {
    final bundle = _Bundle();
    final errors = <FlutterErrorDetails>[];
    final onError = FlutterError.onError;
    FlutterError.onError = errors.add;
    await tester.runAsync(
      () => rawLoadFonts({
        'Half': ['fonts/Missing.ttf', 'fonts/Half-Regular.ttf'],
        'None': ['fonts/None-Missing.ttf'],
        'Late': ['fonts/Late.ttf'],
        'Whole': ['fonts/Whole-Regular.ttf'],
      }, bundle: bundle),
    );
    FlutterError.onError = onError;

    expect(_registered('Half'), isTrue);
    expect(_registered('None'), isFalse);
    expect(_registered('Late'), isTrue);
    expect(_registered('Whole'), isTrue);
    expect(errors, hasLength(2));
    expect(
      [for (final e in errors) '${e.context}'].join('\n'),
      allOf(contains('fonts/Missing.ttf'), contains('fonts/None-Missing.ttf')),
    );
    expect(errors.first.library, 'ui_core');
    // Three tries, and one for a file that arrives.
    expect(bundle.asked['fonts/Missing.ttf'], 3);
    expect(bundle.asked['fonts/Late.ttf'], 3);
    expect(bundle.asked['fonts/Whole-Regular.ttf'], 1);
  });

  testWidgets('a file that has been loaded is not loaded again, and one that '
      'failed is tried again', (tester) async {
    final bundle = _Bundle();
    final onError = FlutterError.onError;
    FlutterError.onError = (_) {};
    for (var i = 0; i < 2; i++) {
      await tester.runAsync(
        () => rawLoadFonts({
          'Once': ['fonts/Once.ttf', 'fonts/Once-Missing.ttf'],
        }, bundle: bundle),
      );
    }
    FlutterError.onError = onError;
    expect(_registered('Once'), isTrue);
    expect(bundle.asked['fonts/Once.ttf'], 1);
    expect(bundle.asked['fonts/Once-Missing.ttf'], 6);
  });

  testWidgets('with no bundle given, the app\'s own assets', (tester) async {
    final errors = <FlutterErrorDetails>[];
    final onError = FlutterError.onError;
    FlutterError.onError = errors.add;
    await tester.runAsync(
      () => rawLoadFonts(const {
        'Absent': ['fonts/Absent.ttf'],
      }),
    );
    FlutterError.onError = onError;
    expect('${errors.single.context}', contains('fonts/Absent.ttf'));
    expect('${errors.single.exception}', contains('fonts/Absent.ttf'));
  });
}

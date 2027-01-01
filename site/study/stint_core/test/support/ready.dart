import 'dart:io';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'screen.dart';

final _loaded = <Future<void> Function()>{};

/// Readies what every page of a test file needs, before it is opened: the
/// look's own faces, loaded with [loadFonts] once, and a device that answers.
///
/// A text field asks the device what else can be done with a chosen text. In a
/// test nobody answers, and a question that waits keeps its field, and with that
/// the whole page it is on, to the end of the file.
Future<void> makeReady(
  WidgetTester tester,
  Future<void> Function()? loadFonts,
) async {
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.processText,
    (_) async => const <String, String>{},
  );
  if (loadFonts != null && _loaded.add(loadFonts)) {
    await tester.runAsync(loadFonts);
  }
}

final _stoodIn = <String>{};

/// Gives each face that the page names and no file is there for, a system's own,
/// Roboto to stand in for it: the test's own letters are all an em wide, and words
/// break that would have room. Says whether there was one; the page is opened again
/// then.
Future<bool> standIn(WidgetTester tester) async {
  final missing = <String>{};
  void read(RenderObject part) {
    // What isn't drawn may not be laid out either.
    if (part is RenderParagraph && !part.debugNeedsLayout) {
      final text = part.text.toPlainText(includeSemanticsLabels: false);
      final at = text.indexOf(RegExp('[il]'));
      if (at >= 0) {
        final letter = part.getBoxesForSelection(
          TextSelection(baseOffset: at, extentOffset: at + 1),
        );
        final style = part.text
            .getSpanForPosition(TextPosition(offset: at))
            ?.style;
        final face = style?.fontFamily ?? part.text.style?.fontFamily;
        if (face != null &&
            letter.isNotEmpty &&
            letter.first.right - letter.first.left >
                .9 * (letter.first.bottom - letter.first.top)) {
          missing.add(face);
        }
      }
    }
    visitDrawn(part, read);
  }

  tester.binding.renderViews.forEach(read);
  missing.removeAll(_stoodIn);
  if (missing.isEmpty) return false;
  _stoodIn.addAll(missing);
  await tester.runAsync(() => loadRobotoAs(missing));
  return true;
}

/// Loads Roboto under the names of [faces], fonts that come with a phone and that
/// a test hasn't got.
Future<void> loadRobotoAs(Iterable<String> faces) async {
  final fonts =
      '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts';
  for (final face in faces) {
    final loader = FontLoader(face);
    for (final weight in ['Regular', 'Medium', 'Bold']) {
      final bytes = File('$fonts/Roboto-$weight.ttf').readAsBytesSync();
      loader.addFont(Future.value(ByteData.sublistView(bytes)));
    }
    await loader.load();
  }
}

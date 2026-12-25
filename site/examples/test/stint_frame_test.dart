// Stint in the docs page's own frame: the five places of every edition, in the
// four languages, at the sizes the frame gives the app in a window of 1280,
// 1440 and 1920 and on a phone. Nothing overflows, and no text runs past the
// card, the pane or the window it stands in. It runs as on a computer, where
// most readers open the page and Liquid Glass lays itself out as a Mac's app.
import 'dart:convert';
import 'dart:io';

import 'package:design_system_examples/generated/studies.dart' as studies;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';
import 'package:ui_core/ui_core.dart' show RawRulerPicker;

final looks = (jsonDecode(File('../looks.json').readAsStringSync()) as Map).keys
    .cast<String>()
    .toList();

/// The app's size in the frame: at 1280 it is laid out 1024 wide and shown
/// smaller.
const frames = [
  Size(402, 721),
  Size(1024, 655),
  Size(1062, 758),
  Size(1542, 938),
];

/// The faces an app draws in where a look brings none of its own.
Future<void> _loadRoboto() async {
  final root = Platform.environment['FLUTTER_ROOT'];
  for (final family in const [
    'Roboto',
    'CupertinoSystemText',
    'CupertinoSystemDisplay',
    '.AppleSystemUIFont',
  ]) {
    final loader = FontLoader(family);
    for (final face in const ['Regular', 'Medium', 'Bold']) {
      final bytes = File(
        '$root/bin/cache/artifacts/material_fonts/Roboto-$face.ttf',
      ).readAsBytesSync();
      loader.addFont(Future.value(bytes.buffer.asByteData()));
    }
    await loader.load();
  }
}

/// A letter or a digit: an icon is a glyph of its own.
final _words = RegExp(r'[\p{L}\p{N}]', unicode: true);

/// The room [o] leaves across for what stands in it: a clip's, a card's, a
/// page's; null for a box that only lays out.
Rect? _room(RenderObject o) => switch (o) {
  RenderClipRect() ||
  RenderClipRRect() ||
  RenderClipPath() ||
  RenderDecoratedBox() ||
  RenderPhysicalModel() ||
  RenderPhysicalShape() ||
  RenderAbstractViewport() => MatrixUtils.transformRect(
    o.getTransformTo(null),
    Offset.zero & (o as RenderBox).size,
  ),
  _ => null,
};

/// The texts that run past the room they stand in.
Set<String> _runsOff(WidgetTester tester, double width) {
  final found = <String>{};
  // A ruler's scale runs on past both its ends.
  final rulers = tester.renderObjectList(find.byType(RawRulerPicker)).toSet();
  void read(RenderObject o, Rect room) {
    if (o is RenderOffstage && o.offstage) return;
    if (o is RenderOpacity && o.opacity == 0) return;
    if (o is RenderAnimatedOpacity && o.opacity.value == 0) return;
    if (o is RenderBox && (!o.hasSize || o.size.isEmpty)) return;
    if (o is RenderIndexedStack) {
      var shown = o.firstChild;
      for (var i = 0; i < (o.index ?? -1) && shown != null; i++) {
        shown = o.childAfter(shown);
      }
      if (shown != null) read(shown, room);
      return;
    }
    if (rulers.contains(o)) return;
    // What scrolls sideways may run on.
    if (o is RenderViewportBase && o.axis == Axis.horizontal) return;
    if (_room(o) case final own?) room = own;
    if (o is RenderParagraph) {
      final text = o.text.toPlainText(includeSemanticsLabels: false);
      // Word by word: the space a line ends with takes no room.
      final lines = [
        for (final word in RegExp(r'\S+').allMatches(text))
          ...o.getBoxesForSelection(
            TextSelection(baseOffset: word.start, extentOffset: word.end),
          ),
      ];
      if (lines.isNotEmpty && _words.hasMatch(text)) {
        final ink = MatrixUtils.transformRect(
          o.getTransformTo(null),
          lines.map((l) => l.toRect()).reduce((a, b) => a.expandToInclude(b)),
        );
        String at(Rect r) => '${r.left.round()} to ${r.right.round()}';
        if ((ink.left < room.left - 1 || ink.right > room.right + 1) &&
            ink.right > 0 &&
            ink.left < width) {
          found.add('"$text" stands at ${at(ink)}, its room at ${at(room)}');
        }
      }
    }
    o.visitChildren((child) => read(child, room));
  }

  for (final view in tester.binding.renderViews) {
    read(view, Rect.fromLTWH(0, 0, width, double.infinity));
  }
  return found;
}

void main() {
  setUpAll(_loadRoboto);
  for (final look in looks) {
    testWidgets(
      '$look: every page fits the docs frame',
      (tester) async {
        addTearDown(tester.view.reset);
        tester.view.devicePixelRatio = 1;
        final problems = <String>[];
        for (final language in StintLanguage.values) {
          for (final place in Place.values) {
            tester.view.physicalSize = frames.first;
            // Opening loads the look's fonts, real I/O the test's fake clock
            // would never finish.
            final app = await tester.runAsync(
              () => studies.openStudy(
                look,
                StintLaunch(place: place, language: language),
              ),
            );
            if (app == null) return;
            var where = '';
            final report = FlutterError.onError;
            FlutterError.onError = (details) => problems.add(
              '$where: ${details.exceptionAsString().split('\n').first}',
            );
            for (final frame in frames) {
              where =
                  '${language.name}, ${place.name} at ${frame.width.round()}';
              tester.view.physicalSize = frame;
              if (frame == frames.first) await tester.pumpWidget(app);
              for (var i = 0; i < 4; i++) {
                await tester.pump(const Duration(milliseconds: 400));
              }
              problems.addAll(
                _runsOff(tester, frame.width).map((text) => '$where: $text'),
              );
            }
            FlutterError.onError = report;
            await tester.pumpWidget(const SizedBox.shrink());
            await tester.pump(const Duration(seconds: 1));
          }
        }
        expect(problems, isEmpty, reason: problems.join('\n'));
      },
      timeout: const Timeout(Duration(minutes: 10)),
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    );
  }
}

// No line in Stint ends inside a word: at the end of every line, on every
// page, in every edition, stands a space, a hyphen, a slash or another sign.
// English, Spanish and Arabic, on two phones, a tablet and a desktop, at the
// text's own size and half as large again.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:design_system_examples/generated/studies.dart' as studies;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';

final looks = (jsonDecode(File('../looks.json').readAsStringSync()) as Map).keys
    .cast<String>()
    .toList();

const pages = [
  'today',
  'tasks',
  'tasks&layout=table',
  'detail',
  'comments',
  'time',
  'report',
  'settings',
  'projects',
  'project',
  'team',
];

const windows = [
  Size(375, 812),
  Size(402, 874),
  Size(834, 1112),
  Size(1440, 960),
];

/// What a line may not end inside: letters with their marks and digits, an
/// apostrophe between two letters, a point, comma or colon between two
/// digits. (Chinese ends a line between any two characters.)
final _whole = RegExp(
  r"(?:(?!\p{Script=Han})[\p{L}\p{M}\p{N}])+(?:(?:(?<=\p{L})['’](?=\p{L})|(?<=\p{N})[.,:٫٬](?=\p{N}))(?:(?!\p{Script=Han})[\p{L}\p{M}\p{N}])+)*",
  unicode: true,
);
final _arabic = RegExp(r'\p{Script=Arabic}', unicode: true);

/// The faces an app draws in where a look brings none of its own.
Future<void> _loadRoboto() async {
  final root = Platform.environment['FLUTTER_ROOT'];
  for (final family in const [
    'Roboto',
    'CupertinoSystemText',
    'CupertinoSystemDisplay',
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

/// The words [box] breaks over two lines.
Iterable<String> _broken(RenderBox box) sync* {
  final (text, boxesOf) = switch (box) {
    RenderParagraph() => (
      box.text.toPlainText(includeSemanticsLabels: false),
      (TextSelection s) =>
          box.getBoxesForSelection(s, boxHeightStyle: ui.BoxHeightStyle.max),
    ),
    RenderEditable() => (box.plainText, box.getBoxesForSelection),
    _ => ('', (TextSelection _) => const <ui.TextBox>[]),
  };
  for (final word in _whole.allMatches(text)) {
    final boxes = boxesOf(
      TextSelection(baseOffset: word.start, extentOffset: word.end),
    );
    if (boxes.length < 2) continue;
    final tops = boxes.map((b) => b.top).toList()..sort();
    if (tops.last - tops.first < (boxes.first.bottom - boxes.first.top) / 2) {
      continue;
    }
    if (_arabic.hasMatch(word[0]!) && _standIn(word, boxesOf)) continue;
    yield word[0]!;
  }
}

/// Whether the test's own face stands in for the Arabic a browser fetches,
/// each letter a square: the word is far wider than anywhere else.
bool _standIn(Match word, List<ui.TextBox> Function(TextSelection) boxesOf) {
  final widths = {
    for (var i = word.start; i < word.end; i++)
      for (final b in boxesOf(
        TextSelection(baseOffset: i, extentOffset: i + 1),
      ))
        (b.right - b.left).round(),
  };
  return widths.length == 1;
}

/// The words shown broken, each with the text it stands in.
Set<String> _brokenWords(WidgetTester tester) {
  final found = <String>{};
  void read(RenderObject o) {
    if (o is RenderOffstage && o.offstage) return;
    if (o is RenderOpacity && o.opacity == 0) return;
    if (o is RenderAnimatedOpacity && o.opacity.value == 0) return;
    if (o is RenderBox && (!o.hasSize || o.size.isEmpty)) return;
    if (o is RenderIndexedStack) {
      var shown = o.firstChild;
      for (var i = 0; i < (o.index ?? -1) && shown != null; i++) {
        shown = o.childAfter(shown);
      }
      if (shown != null) read(shown);
      return;
    }
    if (o is RenderBox) {
      for (final word in _broken(o)) {
        final text = o is RenderParagraph
            ? o.text.toPlainText(includeSemanticsLabels: false)
            : (o as RenderEditable).plainText;
        found.add(word == text ? '"$word"' : '"$word" in "$text"');
      }
    }
    o.visitChildren(read);
  }

  tester.binding.renderViews.forEach(read);
  return found;
}

void main() {
  setUpAll(_loadRoboto);
  for (final look in looks) {
    testWidgets('$look: no line ends inside a word', (tester) async {
      addTearDown(tester.view.reset);
      tester.view.devicePixelRatio = 1;
      final problems = <String>[];
      for (final language in const ['en', 'es', 'ar']) {
        for (final page in pages) {
          tester.view.physicalSize = windows.first;
          final launch = StintLaunch.fromUri(
            Uri.parse('https://stint.test/?page=$page&lang=$language'),
          );
          final settings = StintSettings(launch);
          // Opening loads the look's fonts, real I/O the test's fake clock
          // would never finish.
          final app = await tester.runAsync(
            () => studies.openStudy(look, launch.sharing(settings)),
          );
          if (app == null) return;
          await tester.pumpWidget(app);
          for (var i = 0; i < 3; i++) {
            await tester.pump(const Duration(milliseconds: 400));
          }
          for (final window in windows) {
            tester.view.physicalSize = window;
            for (final scale in const [1.0, 1.5]) {
              settings.update(() => settings.scale = scale);
              await tester.pump();
              await tester.pump(const Duration(milliseconds: 600));
              problems.addAll(
                _brokenWords(tester).map(
                  (word) =>
                      '$language, $page at ${window.width.round()}, text at '
                      '${(scale * 100).round()} %: $word',
                ),
              );
              tester.takeException();
            }
          }
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pump(const Duration(seconds: 1));
        }
      }
      expect(problems, isEmpty, reason: problems.join('\n'));
    }, timeout: const Timeout(Duration(minutes: 10)));
  }
}

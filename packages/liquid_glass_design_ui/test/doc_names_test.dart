import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// Where the measured numbers come from is listed in doc/provenance.md. The comments under lib/ keep a number and say whose it is, but not
// which recording it was read from or how, as nobody else has those.
void main() {
  test('no comment under lib/ names a recording or says how it was made', () {
    // Words that look like the name of a recording but are a package's, a font style's or a cell style's.
    const words = {
      'ui_core',
      'ui_core_test',
      'liquid_glass_design_ui',
      'material_symbols_icons',
      'cupertino_icons',
      'flutter_test',
      'x1',
      'title3',
      'value1',
    };
    final name = RegExp(
      r'\b(?:[a-z]{1,8}\d+[a-z0-9]*(?:_[A-Za-z0-9_*/]+)?|[a-z][A-Za-z0-9]*_[A-Za-z0-9_*/]+|\w+\.(?:mov|json))',
    );
    // Said over several lines or on one, in any comment.
    final made = RegExp(
      r'\b(?:our (?:\w+ ){0,2}(?:probe|captures?|films?)|films? of ours|simulator|runtime \d)',
      caseSensitive: false,
    );
    final found = <String>{};
    for (final f
        in Directory('lib')
            .listSync(recursive: true)
            .whereType<File>()
            .where((f) => f.path.endsWith('.dart'))) {
      final file = f.uri.pathSegments.last;
      var code = false;
      final comments = [
        for (final line in f.readAsLinesSync())
          if (_comment(line) case final at when at >= 0)
            line.substring(at).replaceFirst(RegExp('^//+ *'), ''),
      ].join(' ');
      for (final m in made.allMatches(comments)) {
        found.add('$file: ${m[0]}');
      }
      for (final line in f.readAsLinesSync()) {
        final at = _comment(line);
        if (at < 0) continue;
        final doc = line.startsWith('///', at),
            text = line.substring(at + (doc ? 3 : 2)).trimLeft();
        if (doc && text.startsWith('```')) {
          code = !code;
          continue;
        }
        if (doc && code) continue;
        // What is in [brackets] or `backticks` is code, and icons' names are Flutter's.
        final said = text
            .replaceAll(RegExp(r'`[^`]*`|\[[^\]]*\]'), '')
            .replaceAll(RegExp(r'(Symbols|CupertinoIcons)\.\w+'), '');
        for (final m in name.allMatches(said)) {
          if (!words.contains(m[0])) found.add('$file: ${m[0]}');
        }
      }
    }
    expect(found, isEmpty);
  });
}

// Where a line's comment starts, or -1: a line that is a comment, or one whose code ends in a comment outside quotes.
int _comment(String line) {
  final start = line.trimLeft();
  if (start.startsWith('//')) return line.length - start.length;
  var quote = '';
  for (var i = 0; i < line.length - 1; i++) {
    final c = line[i];
    if (quote.isNotEmpty) {
      if (c == '\\') {
        i++;
      } else if (c == quote) {
        quote = '';
      }
    } else if (c == "'" || c == '"') {
      quote = c;
    } else if (c == '/' && line[i + 1] == '/') {
      return i;
    }
  }
  return -1;
}

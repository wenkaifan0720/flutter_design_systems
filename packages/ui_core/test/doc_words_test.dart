// The words the docs use are Flutter's, never ones coined for this package.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// A coined word in prose: "look" for a design system, "face" for a visible
/// box, "floor" for a minimum tap target, "ground" for a background, "ink"
/// for a foreground colour, "wash" for an overlay, "lit" for highlighted and
/// "the keys" for the keyboard.
final _coined = RegExp(
  r'\b(?:a|an|the|each|every|any|its|this|that|one|another|whose|your|other'
  r'|all|some|no|own)\s+looks?\b'
  r"|\blooks?'s?(?=\s|$)|\blook's\b|\bfaces?\b|\bfloors?\b|\bground\b"
  r'|\bink\b|\bwash(?:es)?\b|\bunlit\b|\blit\b|\bthe keys\b',
  caseSensitive: false,
);

/// Uses that mean what they say, by file: real light on a bevel, and a floor
/// plan.
const _meant = {
  'lib/src/paint.dart': ['lit from', 'lit rim'],
  'lib/src/keyline_region.dart': ['floor plan'],
};

final _codeSpan = RegExp(r'`[^`]*`');
final _reference = RegExp(r'\[[^\]]*\]');
final _linkTarget = RegExp(r'\]\([^)]*\)');

/// The lines of [path]'s prose that use a coined word: its `///` comments
/// for a Dart file, its text for Markdown. Code spans (one that runs on to
/// the next line too), references, link targets and fenced samples aside.
List<String> coinedIn(String path) {
  final dart = path.endsWith('.dart');
  final meant = _meant[path] ?? const <String>[];
  final hits = <String>[];
  var fenced = false;
  var inSpan = false;
  final lines = File(path).readAsLinesSync();
  for (var i = 0; i < lines.length; i++) {
    final line = lines[i].trimLeft();
    if (dart && !line.startsWith('///')) {
      inSpan = false;
      continue;
    }
    final text = dart ? line.substring(3).trimLeft() : line;
    if (text.startsWith('```')) {
      fenced = !fenced;
      inSpan = false;
      continue;
    }
    if (fenced) continue;
    if (text.isEmpty) inSpan = false;
    final opened = inSpan;
    inSpan = opened != '`'.allMatches(text).length.isOdd;
    var prose = '${opened ? '`' : ''}$text${inSpan ? '`' : ''}'.replaceAll(
      _codeSpan,
      '',
    );
    prose = dart
        ? prose.replaceAll(_reference, '')
        : prose.replaceAll(_linkTarget, ']');
    if (!_coined.hasMatch(prose)) continue;
    if (meant.any(prose.contains)) continue;
    hits.add('$path:${i + 1}: ${line.trim()}');
  }
  return hits;
}

Iterable<String> _files(String dir, String suffix) =>
    Directory(dir)
        .listSync(recursive: true)
        .whereType<File>()
        .map((file) => file.path)
        .where((path) => path.endsWith(suffix));

void main() {
  test("the API docs use Flutter's words", () {
    final hits = [for (final path in _files('lib', '.dart')) ...coinedIn(path)];
    expect(hits, isEmpty, reason: hits.join('\n'));
  });

  test("the README, the changelog and the guides use Flutter's words", () {
    final hits = [
      for (final path in ['README.md', 'CHANGELOG.md', ..._files('doc', '.md')])
        ...coinedIn(path),
    ];
    expect(hits, isEmpty, reason: hits.join('\n'));
  });
}

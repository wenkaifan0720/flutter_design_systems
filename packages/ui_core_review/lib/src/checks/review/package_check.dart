part of '../../review.dart';

/// Whether a package's public docs speak to the people who use it: no word
/// of the design its look was drawn from, and each public class, enum,
/// mixin and extension opening with a plain sentence.
///
/// - **The design's words**: a doc line that names a style sheet's class (a
///   dot before a hyphened name, in code or not), or says "DERIVED", "the
///   source's" or "decision" and a number outside code, or matches one of
///   [vocabulary]: `lib/src/metrics.dart:173: the docs say
///   "DERIVED", a design source's word`.
/// - **A plain first sentence**: each public type's doc opens with a
///   sentence that starts with a capital letter (or a reference in square
///   brackets) and ends with a full stop in its first paragraph, or a first
///   paragraph that ends with a colon before a list:
///   `lib/src/rows.dart:12: MyRow opens with "(the row) 52 tall", not a
///   plain sentence`; one with no doc is named too.
///
/// A test reads the package's libraries and checks them:
///
/// ```dart
/// test('the docs speak to the people who use the package', () {
///   const DesignDocsCheck(look: 'Mine').check({
///     for (final f in Directory('lib').listSync(recursive: true))
///       if (f is File && f.path.endsWith('.dart')) f.path: f.readAsStringSync(),
///   }).verify();
/// });
/// ```
@immutable
class DesignDocsCheck {
  /// A check for [look].
  const DesignDocsCheck({required this.look, this.vocabulary = const []});

  /// The look's name, for messages.
  final String look;

  /// More of the design's words, beside the ones every check reads.
  final List<RegExp> vocabulary;

  // A style sheet's class: a dot before a hyphened name (.set-row,
  // .rows--mark), which no Dart name is.
  static final RegExp _selector = RegExp(
    r'(?<![\w/.\-])\.[a-z][a-z0-9]*(?:--?[a-z0-9]+)+',
  );

  // The design's words, read outside code.
  static final List<RegExp> _words = [
    RegExp(r'\bDERIVED\b'),
    RegExp(r"\bthe source's\b", caseSensitive: false),
    RegExp(r'\bdecision \d+\b', caseSensitive: false),
  ];

  static final RegExp _type = RegExp(
    r'^(?:(?:abstract|sealed|final|base|interface|mixin)\s+)*'
    r'(?:class|enum|mixin|extension(?:\s+type)?)\s+([A-Z]\w*)',
  );

  /// Checks [libraries], each a library's source by its path.
  DesignAlignmentReport check(Map<String, String> libraries) {
    final found = <String>[];
    for (final MapEntry(key: path, value: source) in libraries.entries) {
      final lines = source.split('\n');
      var i = 0;
      while (i < lines.length) {
        if (!_isDoc(lines[i])) {
          i++;
          continue;
        }
        final start = i;
        final block = <String>[];
        while (i < lines.length && _isDoc(lines[i])) {
          block.add(_docText(lines[i]));
          i++;
        }
        _readWords(path, start, block, found);
      }
      for (var i = 0; i < lines.length; i++) {
        final name = _type.firstMatch(lines[i])?[1];
        if (name == null) continue;
        final doc = _docAbove(lines, i);
        if (doc.isEmpty) {
          found.add('$path:${i + 1}: $name has no doc');
          continue;
        }
        final paragraph = doc.takeWhile((l) => l.trim().isNotEmpty).join(' ');
        final end =
            RegExp(r'\.(?=\s|$)').firstMatch(paragraph) ??
            RegExp(r':\s*$').firstMatch(paragraph);
        final first = paragraph
            .substring(0, end == null ? paragraph.length : end.end)
            .trim();
        if (end == null || !RegExp(r'^[A-Z\[]').hasMatch(first)) {
          final shown = first.length > 48
              ? '${first.substring(0, 47)}…'
              : first;
          found.add(
            '$path:${i + 1}: $name opens with "$shown", not a plain sentence',
          );
        }
      }
    }
    return DesignAlignmentReport(look, found);
  }

  static bool _isDoc(String line) => line.trimLeft().startsWith('///');

  static String _docText(String line) {
    final text = line.trimLeft().substring(3);
    return text.startsWith(' ') ? text.substring(1) : text;
  }

  // Notes the design's words in one doc comment, [block], whose first line
  // is line [start] of [path].
  void _readWords(
    String path,
    int start,
    List<String> block,
    List<String> found,
  ) {
    // A fenced block is code, its lines left out.
    final lines = List<String>.of(block);
    var fenced = false;
    for (var j = 0; j < lines.length; j++) {
      final fence = lines[j].trimLeft().startsWith('```');
      if (fence || fenced) lines[j] = '';
      if (fence) fenced = !fenced;
    }
    // The words outside inline code, which may run over a line's end.
    final prose = lines
        .join('\n')
        .replaceAllMapped(
          RegExp('`[^`]*`'),
          (m) => m[0]!.replaceAll(RegExp(r'[^\n]'), ' '),
        )
        .split('\n');
    for (var j = 0; j < lines.length; j++) {
      final word =
          _selector.firstMatch(lines[j]) ??
          [
            ..._words,
            ...vocabulary,
          ].map((w) => w.firstMatch(prose[j])).nonNulls.firstOrNull;
      if (word == null) continue;
      found.add(
        '$path:${start + j + 1}: the docs say "${word[0]!.trim()}", a design '
        "source's word",
      );
    }
  }

  // The doc comment over the declaration on line [i], its annotations and
  // plain comments skipped, a line of its words each.
  static List<String> _docAbove(List<String> lines, int i) {
    var j = i - 1;
    while (j >= 0) {
      final line = lines[j].trimLeft();
      if (line.startsWith('@') ||
          (line.startsWith('//') && !line.startsWith('///'))) {
        j--;
      } else if (line == ')' || line == '),') {
        // The end of an annotation over several lines: back to its start.
        while (j >= 0 && !lines[j].trimLeft().startsWith('@')) {
          j--;
        }
        j--;
      } else {
        break;
      }
    }
    final doc = <String>[];
    while (j >= 0 && _isDoc(lines[j])) {
      doc.insert(0, _docText(lines[j]));
      j--;
    }
    return doc;
  }
}

/// Whether a package's README works as an adopter follows it: its install
/// line adds the package at the version it is, its Dart blocks import what
/// the install lines add (and the libraries latest stable keeps), and each
/// Dart block compiles as written once those are added.
///
/// - **The install line**: a `flutter pub add` line or a yaml block naming
///   the package, with no range or one that takes the package's version:
///   `the README's install line asks for my_ui ^1.0.0, not 2.0.0`; `the
///   README has no install line for my_ui`.
/// - **What the blocks import**: a package no install line adds (a new app
///   has Flutter's own, material_ui and cupertino_ui): `a Dart block (the
///   3rd) imports package:lucide_icons_flutter, which no install line
///   adds`; Flutter's Material or Cupertino library, which latest stable
///   deprecates for material_ui and cupertino_ui: `a Dart block (the 1st)
///   imports flutter/material.dart, which Flutter deprecates for
///   package:material_ui`.
/// - **Each block compiles**: [libraries] gives each Dart block as a
///   library for the test to write and analyse; [analysis] reads the
///   analyser's errors and deprecations: `a Dart block (the 2nd) does not
///   compile: Undefined name 'LucideIcons'`. Each block takes what a
///   reader following the README has: Flutter's widgets, every library the
///   README's blocks import (a package's library is never guessed from its
///   name) and the declarations of the blocks before it; its code after its
///   imports, when it declares nothing, is the body of a function given a
///   `BuildContext context` (an expression, its value).
///
/// ```dart
/// test('the README works as an adopter follows it', () async {
///   const check = DesignReadmeCheck(look: 'Mine');
///   final readme = File('README.md').readAsStringSync();
///   final pubspec = File('pubspec.yaml').readAsStringSync();
///   check.check(readme, pubspec: pubspec).verify();
///   final dir = Directory('test/readme_blocks')..createSync();
///   addTearDown(() => dir.deleteSync(recursive: true));
///   for (final MapEntry(:key, :value) in check.libraries(readme).entries) {
///     File('${dir.path}/$key').writeAsStringSync(value);
///   }
///   final analysis = await Process.run('dart', ['analyze', dir.path]);
///   check.analysis('${analysis.stdout}').verify();
/// });
/// ```
@immutable
class DesignReadmeCheck {
  /// A check for [look].
  const DesignReadmeCheck({required this.look});

  /// The look's name, for messages.
  final String look;

  static final RegExp _fence = RegExp(r'```(\w*)\n([\s\S]*?)```');

  static final RegExp _declaration = RegExp(
    r'^(?:(?:abstract|sealed|final|base|interface|mixin)\s+)*'
    r'(?:class|enum|mixin|extension|typedef)\b|^@|'
    r'^[A-Za-z_][\w<>?, ]*\s+[a-zA-Z_]\w*\s*\([^;]*\)\s*(?:async\s*)?(?:\{|=>)',
    multiLine: true,
  );

  // The packages a new app has: Flutter's, and the libraries latest stable
  // moved out of it.
  static const Set<String> _given = {
    'flutter',
    'flutter_test',
    'flutter_localizations',
    'material_ui',
    'cupertino_ui',
  };

  /// The packages the README's install lines add, each with its version
  /// range: a yaml block's `dependencies` and `dev_dependencies`, and a
  /// shell block's `flutter pub add` (`any` for a package added without a
  /// range; empty for one from the SDK, a path or git).
  static Map<String, String> installs(String readme) {
    final added = <String, String>{};
    for (final m in _fence.allMatches(readme)) {
      if (m[1] == 'yaml') {
        String? block;
        for (final line in m[2]!.split('\n')) {
          if (RegExp(r'^(\w+):').firstMatch(line) case final top?) {
            block = top[1];
            continue;
          }
          if (block != 'dependencies' && block != 'dev_dependencies') continue;
          final d = RegExp(r'^  ([a-z_][a-z0-9_]*):[ \t]*(.*)$')
              .firstMatch(line);
          if (d != null) added[d[1]!] = d[2]!.trim();
        }
        continue;
      }
      for (final add in RegExp(
        r'^\$?\s*(?:flutter|dart) pub add ([^\n]+)$',
        multiLine: true,
      ).allMatches(m[2]!)) {
        final words = add[1]!.trim().split(RegExp(r'\s+'));
        final fromSdk = words.any((w) => w.startsWith('--sdk'));
        for (final word in words) {
          if (word.startsWith('-')) continue;
          final spec = word.replaceFirst(RegExp(r'^(?:dev|override):'), '');
          final colon = spec.indexOf(':');
          final name = colon < 0 ? spec : spec.substring(0, colon);
          final range = colon < 0
              ? 'any'
              : spec.substring(colon + 1).replaceAll(RegExp(r'''["']'''), '');
          added[name] = fromSdk ? '' : range;
        }
      }
    }
    return added;
  }

  static List<String> _dartBlocks(String readme) => [
    for (final m in _fence.allMatches(readme))
      if (m[1] == 'dart') m[2]!,
  ];

  static String _nth(int i) => switch (i + 1) {
    1 => '1st',
    2 => '2nd',
    3 => '3rd',
    final n => '${n}th',
  };

  /// Checks [readme]'s install line against [pubspec] (the package's own)
  /// and what its Dart blocks import.
  DesignAlignmentReport check(String readme, {required String pubspec}) {
    final name = RegExp(
      r'^name:\s*(\S+)',
      multiLine: true,
    ).firstMatch(pubspec)?[1];
    final version = RegExp(
      r'^version:\s*(\S+)',
      multiLine: true,
    ).firstMatch(pubspec)?[1];
    final found = <String>[];
    final added = installs(readme);
    if (name != null && version != null) {
      final asked = added[name];
      if (asked == null) {
        found.add('the README has no install line for $name');
      } else if (!_takes(asked, version)) {
        found.add(
          "the README's install line asks for $name $asked, not $version",
        );
      }
    }
    final known = {...added.keys, ?name, ..._given};
    for (final (i, block) in _dartBlocks(readme).indexed) {
      for (final m in RegExp(
        r'''^import\s+['"]package:([a-z_][a-z0-9_]*)/([\w/]+\.dart)''',
        multiLine: true,
      ).allMatches(block)) {
        final package = m[1]!;
        final library = m[2]!;
        if (package == 'flutter' &&
            (library == 'material.dart' || library == 'cupertino.dart')) {
          final moved = library == 'material.dart'
              ? 'material_ui'
              : 'cupertino_ui';
          found.add(
            'a Dart block (the ${_nth(i)}) imports flutter/$library, '
            'which Flutter deprecates for package:$moved',
          );
        } else if (!known.contains(package)) {
          found.add(
            'a Dart block (the ${_nth(i)}) imports package:$package, which '
            'no install line adds',
          );
        }
      }
    }
    return DesignAlignmentReport(look, found);
  }

  // Whether the range [asked] ("^0.8.0", "0.8.0", ">=0.8.0 <0.9.0", "any")
  // takes [version].
  static bool _takes(String asked, String version) {
    List<int> parts(String v) => [
      for (final p in v.split('-').first.split('+').first.split('.'))
        int.tryParse(p) ?? 0,
    ];
    int compare(List<int> a, List<int> b) {
      for (var i = 0; i < 3; i++) {
        final d = (i < a.length ? a[i] : 0) - (i < b.length ? b[i] : 0);
        if (d != 0) return d;
      }
      return 0;
    }

    final v = parts(version);
    final range = asked.replaceAll(RegExp(r'''["']'''), '').trim();
    if (range == 'any') return true;
    if (range.startsWith('^')) {
      final low = parts(range.substring(1));
      final high = low[0] > 0
          ? [low[0] + 1, 0, 0]
          : low.length > 1 && low[1] > 0
          ? [0, low[1] + 1, 0]
          : [0, 0, (low.length > 2 ? low[2] : 0) + 1];
      return compare(v, low) >= 0 && compare(v, high) < 0;
    }
    final bounds = RegExp(r'(>=|<=|>|<)?\s*(\d[\w.+-]*)').allMatches(range);
    if (bounds.isEmpty) return false;
    return bounds.every((m) {
      final c = compare(v, parts(m[2]!));
      return switch (m[1]) {
        '>=' => c >= 0,
        '>' => c > 0,
        '<=' => c <= 0,
        '<' => c < 0,
        _ => c == 0,
      };
    });
  }

  /// [readme]'s Dart blocks, each a library to analyse, by a file name
  /// (`readme_block_1.dart` and on).
  Map<String, String> libraries(String readme) {
    final blocks = [for (final block in _dartBlocks(readme)) _split(block)];
    // What a reader following the README has imported: Flutter's widgets and
    // each library a block imports. A package's library is never guessed
    // from its name: lucide_icons_flutter's is lucide_icons.dart.
    final stated = [
      "import 'package:flutter/widgets.dart';",
      for (final (own, _) in blocks)
        for (final directive in own)
          if (RegExp(r'''^import\s+['"](?:package|dart):''')
              .hasMatch(directive))
            directive,
    ];
    // A block sees the declarations of the blocks before it, as the reader
    // has them.
    final libraries = <String, String>{};
    final declared = <String>[];
    for (final (i, (own, code)) in blocks.indexed) {
      final name = 'readme_block_${i + 1}.dart';
      final head = [
        '// ignore_for_file: unused_import, unused_element, '
            'unused_local_variable',
        ...{...stated, ...own, ...declared},
        '',
        '',
      ].join('\n');
      final declares = _declaration.hasMatch(code);
      libraries[name] = code.isEmpty || declares
          ? '$head$code\n'
          : code.endsWith(';') || code.endsWith('}')
          ? '${head}Future<void> readmeBlock(BuildContext context) async {\n'
                '$code\n}\n'
          : '${head}Object? readmeBlock(BuildContext context) =>\n$code;\n';
      if (declares) declared.add("import '$name';");
    }
    return libraries;
  }

  // A block's leading directives, each on one line, and its code after them.
  static (List<String>, String) _split(String block) {
    final lines = block.split('\n');
    final own = <String>[];
    var i = 0;
    while (i < lines.length) {
      final line = lines[i].trim();
      if (line.isEmpty) {
        i++;
      } else if (RegExp(r'^(?:import|export)\s').hasMatch(line)) {
        var directive = line;
        while (!directive.endsWith(';') && ++i < lines.length) {
          directive = '$directive ${lines[i].trim()}';
        }
        own.add(directive);
        i++;
      } else {
        break;
      }
    }
    return (own, lines.skip(i).join('\n').trimRight());
  }

  /// The errors and deprecations in the analyser's [output] (`dart analyze`
  /// over [libraries]), as problems; a warning such as an unused import
  /// still compiles. With [warnings], each warning is a problem too, as the
  /// README round's template asks of a look's first app.
  DesignAlignmentReport analysis(
    String output, {
    bool warnings = false,
  }) => DesignAlignmentReport(look, [
    for (final m in RegExp(
      r'^\s*(error|warning|info) - [^\n]*?readme_block_(\d+)\.dart:\d+:\d+ - '
      r'([^\n]*?)(?: - ([\w_]+))?$',
      multiLine: true,
    ).allMatches(output))
      if (m[1] == 'error' ||
          (warnings && m[1] == 'warning') ||
          (m[4] ?? '').startsWith('deprecated'))
        'a Dart block (the ${_nth(int.parse(m[2]!) - 1)}) '
            '${m[1] == 'warning' && !(m[4] ?? '').startsWith('deprecated') ? 'has a warning' : 'does not compile'}: '
            '${m[3]!.split(RegExp(r'\.\s')).first.replaceAll(RegExp(r'\.$'), '')}',
  ]);

  /// The H2s of a look's README, in the README round's template's order.
  static const List<String> templateHeadings = [
    'Install',
    'A first app',
    "What's inside",
    'Palettes',
    'Make it yours',
    'Good to know',
    'Platforms and requirements',
    'Licence and notices',
  ];

  /// The groups of the template's What's inside table, in its order.
  static const List<String> templateGroups = [
    'Shell and navigation',
    'Forms',
    'Lists and data',
    'Overlays',
    'Feedback',
    'Charts',
  ];

  // The template's four pictures, in their order, each with its width.
  static const List<(String, String)> _shots = [
    ('desktop_light', '72.7%'),
    ('phone_light', '25.2%'),
    ('desktop_dark', '72.7%'),
    ('phone_dark', '25.2%'),
  ];

  /// Checks a look's [readme] against the README round's template, rule by
  /// rule: the rules a reader can count. Its plain words, its pictures'
  /// source and what it says of forms are read by a person.
  ///
  /// - **Title**: line 1 is `# <package>` and the paragraph after it is one
  ///   sentence: `line 1 is not "# my_ui"`.
  /// - **Pictures**: two `<p>` blocks of two `<img>` each: desktop_light at
  ///   72.7%, phone_light at 25.2%, desktop_dark, phone_dark, from the
  ///   package's screenshots folder on its repository's main line, each with
  ///   an `alt` of 160 characters or fewer; and [pubspec]'s `screenshots`
  ///   the same four, in order, with the alts' words: `the 2nd picture is
  ///   .../phone_dark.webp, not .../phone_light.webp`.
  /// - **Links**: one line of Docs and demo, Try it in Stint and API
  ///   reference, joined by " · ".
  /// - **Headings**: [templateHeadings], word for word and in order, and
  ///   nothing below H2.
  /// - **Code**: two blocks: under Install one `sh` line of `flutter pub
  ///   add` naming the package; under A first app a `dart` block of 12
  ///   lines or fewer that imports the package's library and material_ui,
  ///   calls `runApp` and mounts the look's host (a `...Host(`). Whether it
  ///   analyses with no error and no warning is [analysis]'s, with
  ///   `warnings: true`.
  /// - **What's inside**: a `| Group | Parts |` table of [templateGroups],
  ///   in order, each row naming parts in backticks.
  /// - **Palettes**: a bullet per palette that opens with its label in
  ///   bold and its id in backticks, one of them marked `, the default`; in
  ///   [paletteIds]' order when it is given.
  /// - **Prose**: Make it yours and Good to know are bullets with a bold
  ///   lead.
  /// - **Requirements**: Platforms and requirements names [pubspec]'s Flutter
  ///   and Dart floors and its ui_core constraint.
  /// - **Notices**: Licence and notices points to `THIRD_PARTY_NOTICES/`.
  ///
  /// ```dart
  /// test('the README follows the template', () {
  ///   const DesignReadmeCheck(look: 'Mine')
  ///       .template(
  ///         File('README.md').readAsStringSync(),
  ///         pubspec: File('pubspec.yaml').readAsStringSync(),
  ///         paletteIds: ['ink', 'sea', 'moss', 'rust', 'plum', 'sand'],
  ///       )
  ///       .verify();
  /// });
  /// ```
  DesignAlignmentReport template(
    String readme, {
    required String pubspec,
    List<String>? paletteIds,
  }) {
    final found = <String>[];
    final name =
        RegExp(r'^name:\s*(\S+)', multiLine: true).firstMatch(pubspec)?[1] ??
        '';
    final lines = readme.split('\n');

    // The lines before the first H2, each section's lines (both outside the
    // code blocks), the H2s in order and the code blocks with their section.
    final top = <String>[];
    final sections = <String, List<String>>{};
    final heads = <String>[];
    final blocks = <({String lang, String code, String? section})>[];
    String? section;
    String? lang;
    final code = <String>[];
    for (final (i, line) in lines.indexed) {
      if (lang != null) {
        if (line.startsWith('```')) {
          blocks.add((lang: lang, code: code.join('\n'), section: section));
          lang = null;
          code.clear();
        } else {
          code.add(line);
        }
        continue;
      }
      if (RegExp(r'^```(\w*)').firstMatch(line) case final fence?) {
        lang = fence[1]!;
        continue;
      }
      if (RegExp(r'^(#+)\s+(.*?)\s*$').firstMatch(line) case final h?) {
        if (h[1]!.length == 2) {
          heads.add(h[2]!);
          section = h[2];
          sections[h[2]!] = [];
        } else if (i > 0) {
          found.add('"${h[0]}" is a heading the template has no place for');
        }
        continue;
      }
      (section == null ? top : sections[section]!).add(line);
    }
    bool same(List<String> a, List<String> b) =>
        a.length == b.length && a.indexed.every((e) => e.$2 == b[e.$1]);

    // Title.
    if (lines.first.trim() != '# $name') found.add('line 1 is not "# $name"');
    final paragraphs = _paragraphs(top);
    final intro = paragraphs.firstOrNull ?? '';
    final sentences = RegExp(r'[.!?](?=\s+[A-Z(]|$)').allMatches(intro).length;
    if (intro.startsWith('<') || intro.startsWith('[') || sentences != 1) {
      found.add('the paragraph under the title is not one sentence');
    }

    // Pictures, and the pubspec's screenshots.
    final topText = top.join('\n');
    final rows = [
      for (final p in RegExp(r'<p>([\s\S]*?)</p>').allMatches(topText))
        [for (final img in RegExp(r'<img\s[^>]*>').allMatches(p[1]!)) img[0]!],
    ];
    if (rows.length != 2 || rows.any((row) => row.length != 2)) {
      found.add('the pictures are not two <p> blocks of two <img> each');
    }
    final images = rows.expand((row) => row).toList();
    String? attribute(String tag, String key) =>
        RegExp('\\b$key="([^"]*)"').firstMatch(tag)?[1];
    final repository = RegExp(
      r'^repository:\s*https://github\.com/([^/\s]+/[^/\s]+)/tree/([^/\s]+)/(\S+?)/?\s*$',
      multiLine: true,
    ).firstMatch(pubspec);
    final at = repository == null
        ? null
        : 'https://raw.githubusercontent.com/${repository[1]}/'
              '${repository[2]}/${repository[3]}/screenshots/';
    final alts = <String>[];
    for (final (i, (shot, width)) in _shots.indexed) {
      if (i >= images.length) {
        found.add('the ${_nth(i)} picture, $shot, is missing');
        continue;
      }
      final tag = images[i];
      final src = attribute(tag, 'src') ?? '';
      final want = at == null ? 'screenshots/$shot.webp' : '$at$shot.webp';
      if (at == null ? !src.endsWith('/$want') : src != want) {
        found.add('the ${_nth(i)} picture is $src, not $want');
      }
      final wide = attribute(tag, 'width');
      if (wide != width) {
        found.add(
          'the ${_nth(i)} picture is ${wide ?? 'of no'} width, not $width',
        );
      }
      final alt = attribute(tag, 'alt') ?? '';
      if (alt.isEmpty) {
        found.add('the ${_nth(i)} picture has no alt');
      } else if (alt.length > 160) {
        found.add(
          "the ${_nth(i)} picture's alt is ${alt.length} characters, over 160",
        );
      }
      alts.add(alt);
    }
    final listed = RegExp(
      r'^screenshots:[ \t]*\n((?:[ \t]+\S.*\n?|[ \t]*\n)*)',
      multiLine: true,
    ).firstMatch(pubspec)?[1];
    final shots = [
      for (final item
          in (listed ?? '').split(RegExp(r'^\s*- ', multiLine: true)).skip(1))
        (description: _field(item, 'description'), path: _field(item, 'path')),
    ];
    if (shots.length != _shots.length) {
      found.add(
        'the pubspec lists ${shots.length} screenshots, not ${_shots.length}',
      );
    }
    for (final (i, shot) in shots.take(_shots.length).indexed) {
      final want = 'screenshots/${_shots[i].$1}.webp';
      if (shot.path != want) {
        found.add(
          "the pubspec's ${_nth(i)} screenshot is ${shot.path}, not $want",
        );
      } else if (i < alts.length && shot.description != alts[i]) {
        found.add(
          "the pubspec's ${_nth(i)} screenshot is not described in its "
          "picture's alt",
        );
      }
    }

    // Links.
    final links = RegExp(
      r'^\[Docs and demo\]\(\S+?\) · \[Try it in Stint\]\(\S+?\) · '
      r'\[API reference\]\(\S+?\)$',
    );
    if (!paragraphs.any(links.hasMatch)) {
      found.add(
        'no line of Docs and demo · Try it in Stint · API reference links',
      );
    }

    // Headings.
    if (!same(heads, templateHeadings)) {
      found.add(
        'the H2s are "${heads.join(', ')}", not '
        '"${templateHeadings.join(', ')}"',
      );
    }

    // Code.
    if (blocks.length != 2) {
      found.add('the README has ${blocks.length} code blocks, not 2');
    }
    final install = [
      for (final b in blocks)
        if (b.section == 'Install') b,
    ];
    final adds = install.length == 1 && install.single.lang == 'sh'
        ? install.single.code.trim().split('\n')
        : const <String>[];
    if (adds.length != 1 ||
        !RegExp(
          '^\\\$?\\s*flutter pub add\\s(?:.*\\s)?${RegExp.escape(name)}(?:[:\\s]|\$)',
        ).hasMatch(adds.single.trim())) {
      found.add('Install is not one sh line of flutter pub add naming $name');
    }
    final apps = [
      for (final b in blocks)
        if (b.section == 'A first app') b,
    ];
    if (apps.length != 1 || apps.single.lang != 'dart') {
      found.add('A first app holds no one dart block');
    } else {
      final app = apps.single.code.trimRight();
      final count = app.split('\n').length;
      if (count > 12) found.add('the first app is $count lines, over 12');
      for (final library in [
        'package:$name/$name.dart',
        'package:material_ui/material_ui.dart',
      ]) {
        if (!RegExp(
          '^\\s*import\\s+[\'"]${RegExp.escape(library)}[\'"]',
          multiLine: true,
        ).hasMatch(app)) {
          found.add('the first app does not import $library');
        }
      }
      if (!app.contains('runApp(')) found.add('the first app calls no runApp');
      if (!RegExp(r'\b[A-Z]\w*Host\(').hasMatch(app)) {
        found.add('the first app mounts no host');
      }
    }

    // What's inside.
    final table = [
      for (final line in sections["What's inside"] ?? const <String>[])
        if (line.trimLeft().startsWith('|'))
          [for (final cell in line.trim().split('|')) cell.trim()],
    ];
    if (table.isEmpty || table.first.join('|') != '|Group|Parts|') {
      found.add("What's inside has no | Group | Parts | table");
    } else {
      final groups = [
        for (final row in table.skip(2))
          if (row.length > 2) row[1],
      ];
      if (!same(groups, templateGroups)) {
        found.add(
          "What's inside's groups are \"${groups.join(', ')}\", not "
          '"${templateGroups.join(', ')}"',
        );
      }
      for (final row in table.skip(2)) {
        if (row.length > 2 && !row[2].contains('`')) {
          found.add("What's inside's ${row[1]} row names no part in backticks");
        }
      }
    }

    // Palettes.
    final ids = <String>[];
    var defaults = 0;
    for (final line in sections['Palettes'] ?? const <String>[]) {
      if (!line.startsWith('- ')) continue;
      final m = RegExp(r'^- \*\*[^*]+\*\* \(`([^`]+)`(, the default)?\)')
          .firstMatch(line);
      if (m == null) {
        found.add(
          'the palette "${_lead(line)}" does not open with **Label** (`id`)',
        );
        continue;
      }
      ids.add(m[1]!);
      if (m[2] != null) defaults++;
    }
    if (ids.isEmpty) {
      found.add('Palettes has no bullet per palette');
    } else if (defaults != 1) {
      found.add('$defaults palettes are marked the default, not one');
    }
    if (paletteIds != null && !same(ids, paletteIds)) {
      found.add(
        'the palettes are "${ids.join(', ')}", not "${paletteIds.join(', ')}"',
      );
    }

    // Prose below.
    for (final heading in const ['Make it yours', 'Good to know']) {
      for (final line in sections[heading] ?? const <String>[]) {
        if (line.trim().isEmpty || line.startsWith(' ')) continue;
        if (!RegExp(r'^- \*\*[^*]+\*\*').hasMatch(line)) {
          found.add(
            '$heading holds "${_lead(line)}", not a bullet with a bold lead',
          );
          break;
        }
      }
    }

    // Requirements.
    final needs = _paragraphs(
      sections['Platforms and requirements'] ?? const <String>[],
    ).join(' ');
    final flutter = RegExp(
      r'''^\s+flutter:\s*["']?>=\s*([\d.]+)''',
      multiLine: true,
    ).firstMatch(pubspec)?[1];
    final dart = RegExp(
      r'''^\s+sdk:\s*["']?>=\s*(\d+\.\d+)''',
      multiLine: true,
    ).firstMatch(pubspec)?[1];
    final core = RegExp(
      r'''^  ui_core:\s*["']?([^"'\s]+)''',
      multiLine: true,
    ).firstMatch(pubspec)?[1];
    for (final (what, want) in [
      if (flutter != null) ('Flutter', 'Flutter $flutter'),
      if (dart != null) ('Dart', 'Dart $dart'),
      if (core != null) ('ui_core', 'ui_core $core'),
    ]) {
      if (!RegExp('${RegExp.escape(want)}(?!\\w|\\.\\d)').hasMatch(needs) &&
          !(what == 'Dart' && needs.contains('$want.0'))) {
        found.add('Platforms and requirements does not name $want');
      }
    }

    // Notices.
    final notices = (sections['Licence and notices'] ?? const <String>[]).join(
      ' ',
    );
    if (!notices.contains('THIRD_PARTY_NOTICES/')) {
      found.add('Licence and notices does not point to THIRD_PARTY_NOTICES/');
    }
    return DesignAlignmentReport(look, found);
  }

  // [lines]' paragraphs, each on one line with its spaces collapsed.
  static List<String> _paragraphs(List<String> lines) => [
    for (final p in lines.join('\n').split(RegExp(r'\n[ \t]*\n')))
      if (p.trim().isNotEmpty) p.trim().replaceAll(RegExp(r'\s+'), ' '),
  ];

  // A yaml list item's [key], unquoted.
  static String _field(String item, String key) {
    final value =
        RegExp('(?:^|\\n)\\s*$key:[ \\t]*(.*)').firstMatch(item)?[1]?.trim() ??
        '';
    if (value.length > 1 &&
        (value.startsWith('"') && value.endsWith('"') ||
            value.startsWith("'") && value.endsWith("'"))) {
      return value.substring(1, value.length - 1).replaceAll(r'\"', '"');
    }
    return value;
  }

  // The start of [line], for a message.
  static String _lead(String line) =>
      line.length > 40 ? '${line.substring(0, 40)}...' : line;
}

/// Whether a package's example resolves from pub.dev alone, as an adopter
/// who opens it gets it: every dependency of its pubspec is Flutter's, the
/// package itself, or one pub.dev serves.
///
/// - **No path or git**: a dependency by path (the package's own aside) or
///   by git: `the example depends on ui_core_review by path, which an
///   adopter does not have`.
/// - **Nothing unpublished**: a package of [check]'s `unpublished` (one
///   whose own pubspec says `publish_to: none`, which a test reads from its
///   workspace): `the example depends on ui_core_review, which pub.dev does
///   not serve`.
/// - **No overrides**: `the example overrides ui_core, which an adopter's
///   pub get does not`.
///
/// ```dart
/// test('the example resolves from pub.dev alone', () {
///   const DesignExampleDepsCheck(look: 'Mine').check(
///     File('example/pubspec.yaml').readAsStringSync(),
///     package: 'my_ui',
///     unpublished: {'ui_core_review'},
///   ).verify();
/// });
/// ```
@immutable
class DesignExampleDepsCheck {
  /// A check for [look].
  const DesignExampleDepsCheck({required this.look});

  /// The look's name, for messages.
  final String look;

  /// Checks the example's [pubspec] for [package]'s example, [unpublished]
  /// naming the packages pub.dev does not serve.
  DesignAlignmentReport check(
    String pubspec, {
    required String package,
    Set<String> unpublished = const {},
  }) {
    final found = <String>[];
    final lines = pubspec.split('\n');
    String? block;
    for (var i = 0; i < lines.length; i++) {
      if (RegExp(r'^(\w+):').firstMatch(lines[i]) case final top?) {
        block = top[1];
        continue;
      }
      final name = RegExp(r'^  ([a-z_][a-z0-9_]*):').firstMatch(lines[i])?[1];
      if (name == null) continue;
      if (block == 'dependency_overrides') {
        found.add(
          "the example overrides $name, which an adopter's pub get does not",
        );
        continue;
      }
      if (block != 'dependencies' && block != 'dev_dependencies') continue;
      final source = [
        for (
          var j = i + 1;
          j < lines.length &&
              (lines[j].startsWith('    ') || lines[j].trim().startsWith('#'));
          j++
        )
          ?RegExp(r'^\s+(path|git|sdk):').firstMatch(lines[j])?[1],
      ].firstOrNull;
      switch (source) {
        case 'sdk':
          continue;
        case 'path' when name == package:
          continue;
        case 'path':
          found.add(
            'the example depends on $name by path, which an adopter does not '
            'have',
          );
        case 'git':
          found.add(
            "the example depends on $name by git, which an adopter's pub get "
            'does not take from pub.dev',
          );
        default:
          if (unpublished.contains(name)) {
            found.add(
              'the example depends on $name, which pub.dev does not serve',
            );
          }
      }
    }
    return DesignAlignmentReport(look, found);
  }
}

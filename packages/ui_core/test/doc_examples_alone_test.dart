// Every doc example of ui_core compiled on its own, as an app that copies
// it would hold it: each fenced dart block of a doc comment (and each
// `/// Example:` line, which the docs show as one) is a library of its own
// when it declares a class, imports or has a main, else the body of a
// function given a BuildContext (statements), else an expression; each sees
// Flutter's widgets and services, Material and ui_core's libraries, and a name
// no example declares (what an app would have: a callback, a screen) as a
// free one, a widget when capitalised. An example that leans on a declaration
// the docs leave out (a state's field) does not compile. doc_examples_test.dart
// compiles the same examples in the contexts it gives them.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The fenced dart blocks of [source]'s doc comments, each as its lines
/// without the `///`.
List<String> docSnippets(String source) {
  final snippets = <String>[];
  List<String>? open;
  for (final raw in source.split('\n')) {
    final m = RegExp(r'^\s*/// ?(.*)$').firstMatch(raw);
    if (m == null) {
      open = null;
      continue;
    }
    final line = m[1]!;
    if (open == null && line.trim() == '```dart') {
      open = [];
    } else if (open != null && line.trim() == '```') {
      snippets.add(open.join('\n'));
      open = null;
    } else {
      open?.add(line);
    }
  }
  return snippets;
}

/// [source] with each `/// Example: <call>` line (one call that
/// shows a part) as a fenced dart block.
String exampleSnippets(String source) => source.replaceAllMapped(
  RegExp(r'^([ \t]*)/// Example: (.+)$', multiLine: true),
  (m) => '${m[1]}///\n${m[1]}/// ```dart\n${m[1]}/// ${m[2]}\n${m[1]}/// ```',
);

/// [snippet] as an app would hold it: a library of its own, else a
/// function's body or an expression, the [i]th.
({String? library, String? member}) snippetDeclaration(String snippet, int i) {
  if (RegExp(
    r'^(?:class|import|(?:void|Future(?:<void>)?)\s+main)\b',
    multiLine: true,
  ).hasMatch(snippet)) {
    return (library: snippet, member: null);
  }
  final code = snippet.trim();
  final statements =
      RegExp(r';\s*$').hasMatch(code) ||
      RegExp(
        r'^(?:final|var|late|await|if|for|return)\b',
        multiLine: true,
      ).hasMatch(code);
  return (
    library: null,
    member: statements
        ? 'Future<void> snippet$i(BuildContext context) async {\n$snippet\n}'
        : 'Object? snippet$i(BuildContext context) => '
              '${code.replaceFirst(RegExp(r';$'), '')};',
  );
}

/// The names the analyser's machine [output] calls undefined, as this
/// test frees them.
Set<String> undefinedNames(String output) => {
  for (final line in output.split('\n'))
    if (line.split('|') case final p when p.length >= 8)
      if (RegExp(
        r'^UNDEFINED_(IDENTIFIER|FUNCTION|CLASS|METHOD)$|'
        // From Dart 3.15.
        r'^UNDEFINED_UNQUALIFIED_NAME_READ$|'
        r'^CREATION_WITH_NON_TYPE$|^CONST_WITH_NON_TYPE$',
      ).hasMatch(p[2]))
        if (RegExp(r"'([A-Za-z_]\w*)'").firstMatch(p.skip(7).join('|'))
            case final m?)
          m[1]!,
};

void main() {
  test("each example compiles on its own, as an app would hold it", () async {
    final lib = Directory('lib');
    final name = RegExp(
      r'^name:\s*(\S+)',
      multiLine: true,
    ).firstMatch(File('pubspec.yaml').readAsStringSync())![1]!;
    String relative(File f) =>
        f.path.substring(lib.path.length + 1).replaceAll(r'\', '/');
    final files = [
      for (final f in lib.listSync(recursive: true))
        if (f is File && f.path.endsWith('.dart')) f,
    ]..sort((a, b) => a.path.compareTo(b.path));
    final imports = [
      "import 'package:flutter/semantics.dart';",
      "import 'package:flutter/services.dart';",
      "import 'package:flutter/widgets.dart';",
      // Material, as an app on Flutter 3.50 has it.
      "import 'package:material_ui/material_ui.dart';",
      for (final f in files)
        if (!relative(f).contains('/') &&
            !RegExp(
              r'^part of\b',
              multiLine: true,
            ).hasMatch(f.readAsStringSync()))
          "import 'package:$name/${relative(f)}';",
      "import 'free.dart';",
    ];
    final examples = [
      for (final f in files)
        for (final snippet in docSnippets(
          exampleSnippets(f.readAsStringSync()),
        ))
          (file: relative(f), snippet: snippet),
    ];
    expect(examples, isNotEmpty);

    final dir = Directory('test').createTempSync('doc_examples_alone_');
    addTearDown(() => dir.deleteSync(recursive: true));
    // As an app with no analysis options of its own reads them: Dart's defaults.
    File('${dir.path}/analysis_options.yaml').writeAsStringSync('\n');
    for (final (i, e) in examples.indexed) {
      final d = snippetDeclaration(e.snippet, i);
      final library = d.library;
      File('${dir.path}/example_$i.dart').writeAsStringSync(
        library == null
            ? '${imports.join('\n')}\n\n${d.member}\n'
            : RegExp(r'^import ', multiLine: true).hasMatch(library)
            ? '$library\n'
            : '${imports.join('\n')}\n\n$library\n',
      );
    }
    Future<String> analyse(Set<String> free) async {
      File('${dir.path}/free.dart').writeAsStringSync(
        [
          "import 'package:flutter/widgets.dart';",
          for (final n in free)
            RegExp('^[A-Z]').hasMatch(n)
                ? 'class $n extends StatelessWidget {\n'
                      '  const $n({super.key});\n'
                      '  @override\n'
                      '  Widget build(BuildContext context) => '
                      'const SizedBox();\n'
                      '}'
                : 'dynamic $n;',
        ].join('\n'),
      );
      final run = await Process.run('dart', [
        'analyze',
        '--format=machine',
        dir.path,
      ]);
      return '${run.stdout}\n${run.stderr}';
    }

    final free = undefinedNames(await analyse(const {}));
    final output = await analyse(free);
    expect(
      [
        for (final line in output.split('\n'))
          if (line.split('|') case final p
              when p.length >= 8 && p[0] == 'ERROR')
            if (RegExp(r'example_(\d+)\.dart$').firstMatch(p[3]) case final m?)
              '${examples[int.parse(m[1]!)].file}: '
                  '${p.skip(7).join('|').trim()} (${p[2]})',
      ],
      isEmpty,
      reason: 'free names: ${(free.toList()..sort()).join(', ')}',
    );
  }, timeout: const Timeout(Duration(minutes: 5)));
}

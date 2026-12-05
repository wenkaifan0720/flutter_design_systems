/// Compiled doc examples, for any package: each `/// Example:` line and each
/// fenced dart block in its lib is written out in a test file as the body of
/// an entry, so an example that stops compiling fails analysis, and
/// [testDocExamples] checks that none is missing and runs each one.
///
/// A look copies this file into its own `test/` beside a
/// `doc_examples_test.dart` of its own:
///
/// ```dart
/// void main() {
///   testDocExamples(
///     self: 'test/doc_examples_test.dart',
///     examples: {
///       'ComicButton': (context) =>
///           ComicButton(onPressed: () {}, child: const Text('Save')),
///     },
///     wrap: (child) => ComicApp(home: child),
///   );
/// }
/// ```
library;

import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// One doc example, as its entry writes it: a widget to show, a route to
/// push, or a call to run.
typedef DocExample = Object? Function(BuildContext context);

/// Tests [examples], the doc examples of the package's [lib] written out in
/// [self]: one test that every example in [lib] (files named in [skip]
/// aside) is written out in [self], layout aside, and one per entry that
/// builds it in [wrap] at [size] (pushing it when it is a route) without an
/// exception.
void testDocExamples({
  required String self,
  required Map<String, DocExample> examples,
  required Widget Function(Widget child) wrap,
  Set<String> skip = const {},
  String lib = 'lib',
  Size size = const Size(480, 480),
}) {
  test('every example in $lib is compiled here', () {
    final here = bareCode(File(self).readAsStringSync());
    final found = libExamples(lib, skip: skip);
    expect(found, isNotEmpty);
    expect(
      [
        for (final example in found)
          if (!here.contains(bareCode(example))) example,
      ],
      isEmpty,
      reason: 'each example in $lib is written out in $self',
    );
  });

  test('every example in $lib is laid out as dart format lays it out', () {
    expect(
      unformattedExamples(libExampleBlocks(lib, skip: skip)),
      isEmpty,
      reason:
          'each fenced example in $lib is dart format-clean at the width its '
          'doc comment leaves, its lines within 80 columns',
    );
  });

  for (final MapEntry(key: name, value: example) in examples.entries) {
    testWidgets('$name\'s example runs', (tester) async {
      await tester.pumpWidget(
        wrap(
          Center(
            child: SizedBox.fromSize(size: size, child: _Once(example)),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }
}

/// [code] with its layout gone: no whitespace, no trailing comma, and no
/// `const`, which `prefer_const_constructors` moves outward in the test file
/// (`const A(child: B())` there for `A(child: const B())` in the doc).
String bareCode(String code) => code
    .replaceAll(RegExp(r'\bconst\s+'), '')
    .replaceAll(RegExp(r'\s+'), '')
    .replaceAll(RegExp(r',(?=[)\]}])'), '');

/// Each example in [lib]: a `/// Example:` line, or a fenced dart block; files
/// named in [skip] aside.
List<String> libExamples(String lib, {Set<String> skip = const {}}) {
  final out = <String>[];
  final files = Directory(lib).listSync(recursive: true).whereType<File>();
  for (final file in files) {
    if (!file.path.endsWith('.dart')) continue;
    if (skip.contains(file.uri.pathSegments.last)) continue;
    final lines = file.readAsLinesSync().map((l) => l.trim()).toList();
    for (var i = 0; i < lines.length; i++) {
      if (lines[i].startsWith('/// Example: ')) {
        out.add(lines[i].substring('/// Example: '.length));
      } else if (lines[i] == '/// ```dart') {
        final code = <String>[];
        while (lines[++i] != '/// ```') {
          code.add(lines[i].replaceFirst(RegExp(r'^///'), ''));
        }
        out.add(code.join('\n'));
      }
    }
  }
  return out;
}

/// A fenced dart block in a doc comment: its `file` and the `line` of its
/// opening fence (0-based), the column its `///` starts at, and its code.
typedef DocExampleBlock = ({
  String file,
  int line,
  int indent,
  List<String> code,
});

/// Each fenced dart block in [lib]'s doc comments; files named in [skip]
/// aside.
List<DocExampleBlock> libExampleBlocks(
  String lib, {
  Set<String> skip = const {},
}) {
  final out = <DocExampleBlock>[];
  final files = Directory(lib).listSync(recursive: true).whereType<File>();
  for (final file in files) {
    if (!file.path.endsWith('.dart')) continue;
    if (skip.contains(file.uri.pathSegments.last)) continue;
    final lines = file.readAsLinesSync();
    for (var i = 0; i < lines.length; i++) {
      final fence = RegExp(r'^( *)/// ```dart$').firstMatch(lines[i]);
      if (fence == null) continue;
      final start = i;
      final code = <String>[];
      while (!RegExp(r'^ */// ```$').hasMatch(lines[++i])) {
        code.add(lines[i].replaceFirst(RegExp(r'^ *///( |$)'), ''));
      }
      out.add((
        file: file.path,
        line: start,
        indent: fence.group(1)!.length,
        code: code,
      ));
    }
  }
  return out;
}

/// The blocks among [blocks] that `dart format` lays out otherwise at the
/// width their doc comment leaves (80 less the indent and `/// `), or with
/// a line past 80 columns, each as `file:line`. An expression or statements
/// are formatted as a function's body, declarations as they stand.
List<String> unformattedExamples(List<DocExampleBlock> blocks) {
  final misfits = <String>{};
  final dir = Directory.systemTemp.createTempSync('doc_examples_');
  try {
    final widths = <int, Directory>{};
    for (final (i, block) in blocks.indexed) {
      final width = 80 - block.indent - 4;
      if (block.code.any((line) => line.length > width)) {
        misfits.add('${block.file}:${block.line + 1}');
      }
      final code = block.code.join('\n').trim();
      final declarations = RegExp(
        r'^(class|enum|extension|mixin|typedef|abstract|sealed|base|final class)\b',
        multiLine: true,
      ).hasMatch(code);
      final expression = !declarations && !RegExp(r'[;}]$').hasMatch(code);
      final source = declarations
          ? '${block.code.join('\n')}\n'
          : 'void f() {\n${[for (final line in block.code) line.isEmpty ? line : '  $line'].join('\n')}'
                '${expression ? ';' : ''}\n}\n';
      final pageWidth = declarations ? width : width + 2;
      final into = widths[pageWidth] ??= Directory('${dir.path}/$pageWidth')
        ..createSync();
      File('${into.path}/e$i.dart').writeAsStringSync(source);
    }
    for (final MapEntry(key: pageWidth, value: into) in widths.entries) {
      final run = Process.runSync('dart', [
        'format',
        '--page-width=$pageWidth',
        '--output=none',
        '--set-exit-if-changed',
        into.path,
      ]);
      for (final match in RegExp(
        r'Changed .*?e(\d+)\.dart',
      ).allMatches('${run.stdout}')) {
        final block = blocks[int.parse(match.group(1)!)];
        misfits.add('${block.file}:${block.line + 1}');
      }
      if (run.exitCode != 0 && run.exitCode != 1) {
        misfits.add('dart format failed: ${run.stderr}');
      }
    }
  } finally {
    dir.deleteSync(recursive: true);
  }
  return misfits.toList()..sort();
}

/// Runs [example] once, in the tree, and shows it when it is a widget.
class _Once extends StatefulWidget {
  const _Once(this.example);

  final DocExample example;

  @override
  State<_Once> createState() => _OnceState();
}

class _OnceState extends State<_Once> {
  Object? _made;
  bool _ran = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_ran) return;
    _ran = true;
    _made = widget.example(context);
    final made = _made;
    if (made is Route<void>) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.of(context).push(made).ignore();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final made = _made;
    return made is Widget ? made : const SizedBox();
  }
}

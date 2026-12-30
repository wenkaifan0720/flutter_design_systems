// The README's Dart. Its first block is a whole app of 21 lines or fewer
// (the production bar's line 5): it imports civic_ui, calls runApp and runs
// CivicApp, no Material in it. Every block compiles: a block with imports as
// a file of its own, a declaration as a statement and any other one as an
// expression in a file that imports Civic and Material, where `context` and
// `child` are in scope. Copied into
// files of this package and analysed, they give no error and no warning.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _prelude = '''
// ignore_for_file: unused_import, unused_element, unused_local_variable
import 'package:civic_ui/civic_ui.dart';
import 'package:flutter/material.dart' show MaterialApp;
import 'package:lucide_icons_flutter/lucide_icons.dart';
''';

List<String> _blocks() => [
  for (final match in RegExp(
    r'```dart\n([\s\S]*?)```',
  ).allMatches(File('README.md').readAsStringSync()))
    match.group(1)!,
];

ProcessResult _analyze(String path) {
  final root = Platform.environment['FLUTTER_ROOT'];
  final dart = root == null ? 'dart' : '$root/bin/dart';
  return Process.runSync(dart, ['analyze', '--fatal-warnings', path]);
}

void main() {
  test('the README opens with a minimal app', () {
    final block = _blocks().first;
    expect(block.trimRight().split('\n'), hasLength(lessThanOrEqualTo(21)));
    expect(block, contains("import 'package:civic_ui/civic_ui.dart';"));
    expect(block, contains('runApp('));
    expect(block, contains('CivicApp('));
    expect(block, isNot(contains('material')));
  });

  test('every Dart block in the README compiles', () {
    final blocks = _blocks();
    expect(blocks, isNotEmpty);
    final dir = Directory('test/zz_readme_blocks')..createSync(recursive: true);
    addTearDown(() => dir.deleteSync(recursive: true));
    for (final (i, block) in blocks.indexed) {
      final source = block.contains("import '")
          ? block
          : RegExp(r'^(?:final|var|const) ').hasMatch(block.trim())
          ? '$_prelude\n'
                'void readmeBlock$i(BuildContext context, Widget child) {\n'
                '${block.trim()}\n'
                '}\n'
          : '$_prelude\n'
                'Object? readmeBlock$i(BuildContext context, Widget child) =>\n'
                '    ${block.trim().replaceFirst(RegExp(r';$'), '')};\n';
      File('${dir.path}/block_$i.dart').writeAsStringSync(source);
    }
    final result = _analyze(dir.path);
    expect(result.exitCode, 0, reason: '${result.stdout}${result.stderr}');
  }, timeout: const Timeout(Duration(minutes: 4)));
}

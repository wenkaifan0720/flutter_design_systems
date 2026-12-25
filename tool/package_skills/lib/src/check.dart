import 'library.dart';
import 'look_page.dart';

/// What is wrong in a skill's [files]: names the package does not have, code
/// that does not compile, links that lead nowhere, a head the format forbids.
Future<List<String>> checkSkill(
  LookPage page,
  PackageLibrary library,
  Map<String, String> files,
) async {
  final faults = <String>[..._format(page, files), ..._links(files)];
  for (final MapEntry(key: path, value: text) in files.entries) {
    if (path.endsWith('.dart')) {
      for (final error in await library.errors(text)) {
        if (error.isError) faults.add('$path: $error');
      }
      continue;
    }
    final blocks = [
      for (final match in _dart.allMatches(text)) match[1]!.trim(),
    ];
    // The code of SKILL.md is one app told in pieces; elsewhere each block is
    // a file of its own.
    final units = path == 'SKILL.md' && blocks.isNotEmpty
        ? [_join(blocks)]
        : blocks;
    for (final code in units) {
      for (final error in await library.errors(code)) {
        if (error.isError) faults.add('$path, code: $error');
      }
    }
  }
  for (final path in ['SKILL.md', 'references/parts.md']) {
    faults.addAll(await _words(page, library, path, files[path] ?? ''));
  }
  return faults;
}

final _dart = RegExp(r'```dart\n(.*?)\n```', dotAll: true);
final _fence = RegExp(r'^```.*?^```$', dotAll: true, multiLine: true);
final _span = RegExp(r'`([^`\n]+)`');

String _join(List<String> blocks) {
  final imports = <String>{};
  final rest = <String>[];
  for (final block in blocks) {
    for (final line in block.split('\n')) {
      line.startsWith('import ') ? imports.add(line) : rest.add(line);
    }
  }
  return [...imports, ...rest].join('\n');
}

/// Checks the names written inside the text of [text].
Future<List<String>> _words(
  LookPage page,
  PackageLibrary library,
  String path,
  String text,
) async {
  final faults = <String>[];
  final own = RegExp(
    '^(${page.prefix}[A-Z]|show${page.prefix}|Raw[A-Z]|theme\\.|context\\.)',
  );
  final parameter = RegExp(r'^([a-z]\w*):(?: |$)');
  final lines = <String>[];
  final spans = <String>[];
  // A paragraph, a row of a table or a point of a list, read as one.
  final passages = text
      .replaceAll(_fence, '')
      .replaceFirst(RegExp(r'^---\n.*?\n---\n', dotAll: true), '')
      .split(RegExp(r'\n\s*\n|\n(?=\s*(?:- |\||\d+\. ))'));
  for (final passage in passages) {
    final said = [
      for (final match in _span.allMatches(passage.replaceAll('\n', ' ')))
        match[1]!,
    ];
    for (final span in said) {
      if (own.hasMatch(span)) {
        spans.add(span);
        lines.add(
          span.replaceAll('(…)', '()').replaceAll('…', '(null as dynamic)'),
        );
      }
      if (parameter.firstMatch(span)?[1] case final name?) {
        final owners = {
          for (final other in said)
            ?RegExp(r'^(?:const )?([A-Za-z]\w*)').firstMatch(other)?[1],
        };
        if (!owners.any((owner) => library.takes(owner, name))) {
          faults.add(
            '$path: no part named beside "$span" has a parameter "$name"',
          );
        }
      }
    }
  }
  final code = [
    "import 'package:${page.package}/${page.package}.dart';",
    for (final import in page.imports) 'import $import;',
    'void names<T>(BuildContext context, ${page.theme} theme, int i) {',
    for (final line in lines) '$line;',
    '}',
  ].join('\n');
  for (final error in await library.errors(code)) {
    final at = error.line - page.imports.length - 3;
    if (error.isUnknownName && at >= 0 && at < spans.length) {
      faults.add('$path, "${spans[at]}": ${error.message}');
    }
  }
  return faults;
}

List<String> _format(LookPage page, Map<String, String> files) {
  final skill = files['SKILL.md'] ?? '';
  final name = page.skill;
  return [
    if (!RegExp(r'^[a-z0-9]+(-[a-z0-9]+)*$').hasMatch(name) || name.length > 64)
      'The name "$name" is not one the skill format allows',
    if (page.description.length > 1024)
      'The description is over 1024 characters long',
    if (skill.split('\n').length > 500) 'SKILL.md is over 500 lines long',
  ];
}

List<String> _links(Map<String, String> files) => [
  for (final MapEntry(key: path, value: text) in files.entries)
    if (path.endsWith('.md'))
      for (final match in RegExp(
        r'\]\(([^)#\s]+)\)',
      ).allMatches(text.replaceAll(_fence, '')))
        if (!match[1]!.contains('://') &&
            !files.containsKey(Uri.parse(path).resolve(match[1]!).toString()))
          '$path: the link to ${match[1]} leads nowhere',
];

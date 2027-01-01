import 'library.dart';
import 'look_page.dart';
import 'skill.dart' show namesWhatToUse;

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
      for (final error in await library.errors(text, prefix: page.prefix)) {
        if (error.isError) faults.add('$path: $error');
      }
      continue;
    }
    final blocks = [
      for (final match in _dart.allMatches(text)) match[1]!.trim(),
    ];
    // The code of SKILL.md is one app told in pieces, and that of the pages on
    // drawing, a component and a form one file; elsewhere each block is a file of
    // its own.
    final units =
        const {'SKILL.md', _drawing, _component, _form}.contains(path) &&
            blocks.isNotEmpty
        ? [_join(blocks)]
        : blocks;
    for (final code in units) {
      for (final error in await library.errors(code, prefix: page.prefix)) {
        if (error.isError) faults.add('$path, code: $error');
      }
    }
  }
  for (final MapEntry(key: path, value: text) in files.entries) {
    if (_mark.firstMatch(text)?[0] case final mark?) {
      faults.add('$path: "$mark" is a mark for dartdoc, not text');
    }
  }
  for (final path in [
    'SKILL.md',
    'references/parts.md',
    _drawing,
    _component,
    _form,
  ]) {
    faults.addAll(await _words(page, library, path, files[path] ?? ''));
  }
  faults.addAll(_choices(files['SKILL.md'] ?? ''));
  return faults;
}

const _drawing = 'references/drawing.md';
const _component = 'references/components.md';
const _form = 'references/form.md';

final _mark = RegExp(r'\{@\w+[^}\n]*\}');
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
  final prefix = page.prefix;
  final function = prefix[0].toLowerCase() + prefix.substring(1);
  final own = RegExp(
    '^($prefix[A-Z]|$function[A-Z]|show$prefix[A-Z]|Raw[A-Z]|theme\\.|context\\.|'
    r'Color\.lerp\()',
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
  // The names are those the page's own code can use: a drawing builds on more
  // than the library an app imports.
  final imports = {
    "import 'package:${page.package}/${page.package}.dart';",
    for (final import in page.imports) 'import $import;',
    if (const {_drawing, _component, _form}.contains(path))
      for (final line in text.split('\n'))
        if (line.startsWith('import ')) line,
  };
  // What a painter calls its own, so that a call can be given in full.
  const painter =
      ', canvas, size, at, from, to, foot, box, path, points, color, ink, '
      'x, y, left, right, radius, pen';
  final code = [
    ...imports,
    'void names<T>(BuildContext context, ${page.theme} theme, int i'
        '${path == _drawing ? painter : ''}) {',
    for (final line in lines) '$line;',
    '}',
  ].join('\n');
  for (final error in await library.errors(code, prefix: page.prefix)) {
    final at = error.line - imports.length - 2;
    if (error.isUnknownName && at >= 0 && at < spans.length) {
      faults.add('$path, "${spans[at]}": ${error.message}');
    }
  }
  return faults;
}

/// The rows of the table "You need, Use, Not" whose two sides are one part.
List<String> _choices(String skill) => [
  for (final row in skill.split('\n'))
    if (row.startsWith('| '))
      if (row.split(' | ') case [final need, final use, final not])
        for (final other in not.split(RegExp(r'(?:; |, or |, )(?=(?:an? )?`)')))
          if (namesWhatToUse(other.replaceFirst(RegExp(r' \|$'), ''), use))
            'SKILL.md, "${need.substring(2)}": $other is what to use',
];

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

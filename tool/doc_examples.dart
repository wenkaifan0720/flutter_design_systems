// Checks that the examples in a package's doc comments, README, guides and page on the site compile, and that the names
// in them exist.
//
//   dart tool/doc_examples.dart [--count] [<package directory>...]
//
// Without a directory it checks every package under packages/. It takes each example from its text, a fenced block of
// Dart or an "Example:" line in a doc comment, writes it to a file of its own and has the analyzer read them all in one
// go. Nothing is copied by hand, so a new example is checked as soon as it is written.
//
// An example stands as a reader would paste it: a whole library as it is, a declaration under the package's imports, and
// anything else in a method of a State, where context and setState are at hand. What it leaves to the reader, a
// controller or a page of theirs, may stay undefined. A name that looks like one of the package's may not, nor one that
// its fix data has renamed.
//
// A member set as code in the text, such as KeycapTone.colorIn, has to exist as well.
//
// A design system's README and its page on the site are for somebody who has imported Flutter's widgets and that package.
// What they name has to come with `package:keycap_ui/keycap_ui.dart`: their examples get no other import.
//
// Run it from the repository's root after flutter pub get. It exits 1 and lists what does not compile, each at its line.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

/// Something in a text, from line [line] of [file] on.
typedef Found = ({String file, int line, String code});

/// Names an example may use of a library the package does not bring.
const _elsewhere = {
  'package:flutter/cupertino.dart': {'CupertinoApp', 'CupertinoIcons'},
  'package:flutter/foundation.dart': {'defaultTargetPlatform'},
  'package:flutter/material.dart': {
    'Icons',
    'MaterialApp',
    'PageTransitionsTheme',
    'SelectableText',
    'Theme',
    'ThemeData',
    'ThemeMode',
  },
  'package:lucide_icons_flutter/lucide_icons.dart': {'LucideIcons'},
};

/// What an example has of these only when a test is what it shows.
final _inTest = RegExp(r'\b(?:tester|setUpAll|testWidgets|flutter_test)\b');

/// The guide that names what is gone.
const _aboutOldNames = 'migrating.md';

final _fence = RegExp(r'^ *(?:///)? *```dart *$');
final _end = RegExp(r'^ *(?:///)? *``` *$');
final _line = RegExp(r'^ */// Example: (.+)$');

/// A call set as code in a sentence. One that leaves something out with dots is no code.
final _call = RegExp(
  r'`((?:const )?[A-Z]\w*[a-z]\w*(?:\.\w+)*\([^`]*\)[^`]*)`',
);
final _member = RegExp(r'[`[]([A-Z]\w*[a-z]\w*)\.([a-z]\w*)');

/// The names in what a sentence sets as code: types, their members, and functions that show something.
final _code = RegExp(r'`([^`]+)`');
final _name = RegExp(r'\b(?:[A-Z]\w*(?:\.[a-z]\w*)?|show[A-Z]\w*)\b');

/// The examples in [text], a Dart file's doc comments where [inComments], else a page of Markdown, and the calls and the
/// members its prose names.
({List<Found> examples, List<Found> calls, List<Found> members}) read(
  String file,
  String text, {
  required bool inComments,
}) {
  final examples = <Found>[], calls = <Found>[], members = <Found>[];
  final lines = text.split('\n');
  String bare(String line) =>
      inComments ? line.replaceFirst(RegExp(r'^ */// ?'), '') : line;
  for (var i = 0; i < lines.length; i++) {
    if (inComments && !lines[i].trimLeft().startsWith('///')) continue;
    if (inComments) {
      if (_line.firstMatch(lines[i]) case final one?) {
        examples.add((file: file, line: i + 1, code: one[1]!));
        continue;
      }
    }
    if (!_fence.hasMatch(lines[i])) {
      for (final m in _member.allMatches(lines[i])) {
        members.add((file: file, line: i + 1, code: '${m[1]}.${m[2]}'));
      }
      for (final m in _call.allMatches(lines[i])) {
        final code = m[1]!.replaceAllMapped(
          // `KeycapApp(density:)` names a parameter alone.
          RegExp(r'\b(\w+):(?=\s*[,)])'),
          (m) => '${m[1]}: ${m[1]}',
        );
        final open = '('.allMatches(code).length;
        if (open == ')'.allMatches(code).length &&
            !code.contains(RegExp(r'\.\.\.|…'))) {
          calls.add((file: file, line: i + 1, code: code));
        }
      }
      continue;
    }
    final start = i + 2;
    final indent = RegExp('^ *').stringMatch(bare(lines[i]))!;
    final code = <String>[];
    for (i++; i < lines.length && !_end.hasMatch(lines[i]); i++) {
      final line = bare(lines[i]);
      // In a list the fence stands further in, its code with it.
      code.add(line.startsWith(indent) ? line.substring(indent.length) : line);
    }
    examples.add((file: file, line: start, code: code.join('\n')));
  }
  return (examples: examples, calls: calls, members: members);
}

/// The names in what the sentences of [text] set as code, a page of Markdown.
Iterable<Found> _namesIn(String file, String text) sync* {
  var inCode = false;
  for (final (i, line) in text.split('\n').indexed) {
    if (line.trimLeft().startsWith('```')) {
      inCode = !inCode;
    } else if (!inCode) {
      for (final code in _code.allMatches(line)) {
        for (final m in _name.allMatches(code[1]!)) {
          yield (file: file, line: i + 1, code: m[0]!);
        }
      }
    }
  }
}

/// The page of each design system on the documentation site and its guides, by its package.
final _pages = {
  for (final MapEntry(key: id, value: look) in (jsonDecode(
    File('site/looks.json').readAsStringSync(),
  ) as Map).entries)
    look['package']: [
      File('site/look_pages/$id.md'),
      if (Directory('site/look_pages/$id') case final guides
          when guides.existsSync())
        ...guides.listSync().whereType<File>().where(
          (file) => file.path.endsWith('.md'),
        ),
    ],
};

/// Whether [file] is for somebody who has imported Flutter's widgets and the package [name]: a design system's README or
/// page.
bool _isForReaders(File file, String name) =>
    _pages[name] != null &&
    (file.path.endsWith('README.md') ||
        _pages[name]!.any((page) => page.path == file.path));

/// The texts of the package in [directory]: its doc comments, its guides, its READMEs and its page on the documentation
/// site.
Iterable<File> textsOf(String directory) sync* {
  for (final (folder, ending) in const [('lib', '.dart'), ('doc', '.md')]) {
    final within = Directory('$directory/$folder');
    if (!within.existsSync()) continue;
    yield* within
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith(ending))
        .toList()
      ..sort((a, b) => a.path.compareTo(b.path));
  }
  for (final page in ['README.md', 'example/README.md']) {
    final file = File('$directory/$page');
    if (file.existsSync()) yield file;
  }
  for (final page in _pages[directory.split('/').last] ?? const <File>[]) {
    if (page.existsSync()) yield page;
  }
}

final _import = RegExp("^import '", multiLine: true);
final _declaration = RegExp(
  r'^(?:(?:abstract|base|final|sealed|interface|mixin) )*'
  r'(?:class|mixin|enum|extension|typedef) \w|^[\w<>?]+ \w+\(.*(?:\{|=>)$',
  multiLine: true,
);

/// [code] as a library, and how many lines stand before its first.
(String, int) libraryOf(String code, List<String> imports) {
  if (_import.hasMatch(code)) return (code, 0);
  final head = [
    ...imports,
    for (final MapEntry(key: library, value: names) in _elsewhere.entries)
      if ({
            for (final name in names)
              if (RegExp('\\b$name\\b').hasMatch(code)) name,
          }
          case final used when used.isNotEmpty)
        "import '$library' show ${used.join(', ')};",
    if (_inTest.hasMatch(code))
      "import 'package:flutter_test/flutter_test.dart';",
    '',
  ];
  // Declarations stand by themselves, after what comes before the first of them.
  final lines = code.split('\n');
  final first = lines.indexWhere(_declaration.hasMatch);
  final start = first < 0 ? lines.length : first;
  if (!lines.take(start).any(RegExp(r'^\s*[^\s/@]').hasMatch)) {
    return ([...head, code].join('\n'), head.length);
  }
  // What a State has at hand, and a name of the reader's, build say, stays theirs.
  head.add(
    'abstract class Example implements TickerProvider { '
    'BuildContext get context; bool get mounted; dynamic get widget; '
    'void setState(VoidCallback change); Future<void> _example() async {',
  );
  return (
    [
      ...head,
      ..._statements(lines.take(start).join('\n')),
      '}} ${lines.skip(start).join('\n')}',
    ].join('\n'),
    head.length,
  );
}

/// How a line ends that can be the last of an expression.
final _ends = RegExp(
  r'[\w)\]}?!,'
  "'"
  r']$',
);

/// [code]'s lines, with a semicolon after each expression that stands by itself.
List<String> _statements(String code) {
  final lines = code.split('\n');
  var open = 0;
  for (var i = 0; i < lines.length; i++) {
    final bare = lines[i]
        // As long as they were, so that the comment stands where it stood.
        .replaceAllMapped(
          RegExp(r"'(?:[^'\\]|\\.)*'"),
          (m) => "'${'_' * (m[0]!.length - 2)}'",
        )
        .replaceFirst(RegExp('//.*'), '')
        .trimRight();
    open += '([{'.split('').fold(0, (n, c) => n + c.allMatches(bare).length);
    open -= ')]}'.split('').fold(0, (n, c) => n + c.allMatches(bare).length);
    if (open > 0 || bare.isEmpty || !_ends.hasMatch(bare)) {
      continue;
    }
    // One that goes on in the next line: a chain of calls, an operator.
    final next = lines
        .skip(i + 1)
        .where((l) => l.trim().isNotEmpty)
        .firstOrNull;
    if (next != null && RegExp(r'^\s+\S|^[.?:}]|^else\b').hasMatch(next)) {
      continue;
    }
    if (bare.endsWith('}') &&
        RegExp(r'^(?:if|for|}|try|switch)').hasMatch(bare)) {
      continue;
    }
    final end = bare.length - (bare.endsWith(',') ? 1 : 0);
    lines[i] =
        '${lines[i].substring(0, end)};${lines[i].substring(bare.length)}';
  }
  return lines;
}

final _oldName = RegExp(
  r'''^ {6}(?:class|enum|mixin|extension|typedef|function|variable|getter): ['"]?(\w+)['"]?$(?!\n {6}in)''',
  multiLine: true,
);

final _app = RegExp(r'^class (\w+)App extends', multiLine: true);

/// A package whose texts are read.
class Package {
  /// The package in [directory].
  Package(this.directory)
    : name = RegExp(
        r'^name: (\w+)',
        multiLine: true,
      ).firstMatch(File('$directory/pubspec.yaml').readAsStringSync())![1]! {
    final begins = {'Raw', if (name == 'ui_core_test') 'Design'};
    for (final file in Directory(
      '$directory/lib',
    ).listSync(recursive: true).whereType<File>()) {
      if (file.path.endsWith('.dart')) {
        for (final m in _app.allMatches(file.readAsStringSync())) {
          begins.add(m[1]!);
        }
      } else if (file.path.contains('fix_data')) {
        for (final m in _oldName.allMatches(file.readAsStringSync())) {
          _old.add(m[1]!);
        }
      }
    }
    final lower = [for (final b in begins) b[0].toLowerCase() + b.substring(1)];
    _begins = RegExp(
      '^(?:${[...begins, ...lower].join('|')}|show(?:${begins.join('|')}))[A-Z]',
    );
  }

  /// Where it is.
  final String directory;

  /// Its name.
  final String name;

  late final RegExp _begins;
  final _old = <String>{};

  /// Whether [word] looks like a name of its own or of ui_core's, or is one its fix data has renamed.
  bool claims(String word) => _begins.hasMatch(word) || _old.contains(word);

  /// What somebody imports who has read its README.
  late final List<String> own = [
    "import 'package:flutter/widgets.dart';",
    "import 'package:$name/$name.dart';",
  ];

  /// What a page of an app imports, all of the package's libraries among it.
  late final List<String> imports = [
    "import 'package:flutter/services.dart';",
    "import 'package:flutter/widgets.dart';",
    "import 'package:ui_core/ui_core.dart';",
    for (final f in Directory('$directory/lib').listSync().whereType<File>())
      if (f.path.endsWith('.dart') && !f.path.endsWith('/ui_core.dart'))
        "import 'package:$name/${f.uri.pathSegments.last}';",
  ];

  /// Every library of the package, for its own comments speak of what it keeps to itself too.
  late final List<String> libraries = [
    ...imports,
    for (final f
        in Directory('$directory/lib/src').existsSync()
            ? Directory('$directory/lib/src').listSync(recursive: true)
            : const <FileSystemEntity>[])
      if (f is File &&
          f.path.endsWith('.dart') &&
          !_isPart(f.readAsStringSync()))
        "import 'package:$name/${f.path.substring(directory.length + 5)}';",
  ];
}

bool _isPart(String text) =>
    RegExp(r'^part of\b', multiLine: true).hasMatch(text);

/// The analyzer's codes for a name that is not defined.
const _undefined = {
  'creation_with_non_type',
  'const_with_non_type',
  'new_with_non_type',
  'non_type_as_type_argument',
  'non_type_in_catch_clause',
  'not_a_type',
  'undefined_class',
  'undefined_function',
  'undefined_getter',
  'undefined_identifier',
  'undefined_identifier_await',
  'undefined_method',
  'undefined_setter',
};

/// The first word [message] quotes, the one it is about.
String _about(String message) =>
    RegExp("'([^']+)'").firstMatch(message)?[1] ?? '';

/// What an example's file holds: the one [from] a text, from the line after [before] on. [isCall] is one that only says
/// how something is called, and need not give all of it.
typedef Written = ({Package package, Found from, int before, bool isCall});

/// The analyzer's codes for what a call in a sentence may leave open.
const _leftOut = {
  'missing_required_argument',
  'not_enough_positional_arguments',
  'not_enough_positional_arguments_name_plural',
  'not_enough_positional_arguments_name_singular',
  'not_enough_positional_arguments_plural',
  'not_enough_positional_arguments_singular',
  'static_access_to_instance_member',
};

/// What a file of members asks: from each line four times for one, and the places that name it.
typedef Members = ({Package package, Map<int, List<Found>> asked});

void main(List<String> args) {
  final given = args.where((a) => !a.startsWith('--')).toList();
  final directories = given.isNotEmpty
      ? given
      : [
          for (final d in Directory('packages').listSync())
            if (File('${d.path}/pubspec.yaml').existsSync()) d.path,
        ];
  final work = Directory('.dart_tool/doc_examples');
  if (work.existsSync()) work.deleteSync(recursive: true);
  work.createSync(recursive: true);
  // Options of its own: what a reader's things are is not known here, so nothing is strict about them.
  File('${work.path}/analysis_options.yaml').writeAsStringSync('');

  final examples = <String, Written>{};
  final members = <String, Members>{};
  for (final directory in directories..sort()) {
    final package = Package(directory);
    final before = examples.length;
    final named = <String, List<Found>>{};
    final forReaders = <String, List<Found>>{};
    for (final file in textsOf(directory)) {
      final text = file.readAsStringSync();
      final inComments = file.path.endsWith('.dart');
      final found = read(file.path, text, inComments: inComments);
      final isForReaders = _isForReaders(file, package.name);
      if (isForReaders) {
        for (final name in _namesIn(file.path, text)) {
          (forReaders[name.code] ??= []).add(name);
        }
      } else if (!file.path.endsWith(_aboutOldNames)) {
        for (final member in found.members) {
          (named[member.code] ??= []).add(member);
        }
      }
      // An example may show what only the package itself uses.
      final itself = inComments
          ? "import 'package:${package.name}/${file.path.substring(directory.length + 5)}';"
          : null;
      final imports = [
        ...isForReaders ? package.own : package.imports,
        if (itself != null &&
            !package.imports.contains(itself) &&
            !_isPart(text))
          itself,
      ];
      for (final (example, isCall) in [
        for (final example in found.examples) (example, false),
        for (final call in found.calls)
          if (!file.path.endsWith(_aboutOldNames) &&
              package.claims(call.code.replaceFirst('const ', '')))
            (call, true),
      ]) {
        final (code, before) = libraryOf(example.code, imports);
        final name = 'example_${examples.length}.dart';
        File('${work.path}/$name').writeAsStringSync('$code\n');
        examples[name] = (
          package: package,
          from: example,
          before: before,
          isCall: isCall,
        );
      }
    }
    // Each member in every way one can be had: from the type, from an object, as an extension's, as a parameter.
    for (final (name, imports, codes) in [
      ('members_${package.name}.dart', package.libraries, named),
      ('readers_${package.name}.dart', package.own, forReaders),
    ]) {
      final lines = [...imports];
      final asked = <int, List<Found>>{};
      for (final MapEntry(key: code, value: places) in codes.entries) {
        final at = lines.length + 1;
        asked[at] = places;
        lines.addAll(switch (code.split('.')) {
          [final type, final member] => [
            'Object? a$at() => $code;',
            'Object? b$at($type it) => it.$member;',
            'Object? c$at(dynamic it) => $type(it).$member;',
            'Object? d$at(dynamic it) => $type($member: it);',
          ],
          // A name alone: a type, a function or an extension.
          _ => [
            'Object? a$at() => $code;',
            '$code? b$at() => null;',
            'Object? c$at(dynamic it) => $code(it);',
            'Object? d$at() => $code;',
          ],
        });
      }
      File('${work.path}/$name').writeAsStringSync(lines.join('\n'));
      members[name] = (package: package, asked: asked);
    }
    if (args.contains('--count')) {
      stdout.writeln(
        '${package.name}: ${examples.length - before} examples, '
        '${named.length + forReaders.length} names in sentences',
      );
    }
  }

  final report = _analyze(work.path);
  final wrong = <Wrong>{
    ..._inExamples(report, examples),
    ..._inMembers(report, members),
  }.toList()..sort(_byPlace);
  if (wrong.isEmpty) {
    stdout.writeln('${examples.length} examples compile.');
    return;
  }
  String? package;
  for (final w in wrong) {
    if (w.package != package) stdout.writeln('\n${package = w.package}');
    stdout.writeln('  ${w.file}:${w.line}: ${w.what}');
    if (Platform.environment['GITHUB_ACTIONS'] == 'true') {
      stdout.writeln('::error file=${w.file},line=${w.line}::${w.what}');
    }
  }
  stdout.writeln(
    '\n${wrong.length} to mend in ${{for (final w in wrong) w.package}.length} '
    'of ${directories.length} packages.',
  );
  exit(1);
}

/// What is wrong at a place in a package's texts.
typedef Wrong = ({String package, String file, int line, String what});

int _byPlace(Wrong a, Wrong b) => switch (a.package.compareTo(b.package)) {
  0 => switch (a.file.compareTo(b.file)) {
    0 => a.line.compareTo(b.line),
    final by => by,
  },
  final by => by,
};

/// What [report] says of the examples, without what comes of names that are the reader's.
Iterable<Wrong> _inExamples(
  List<Problem> report,
  Map<String, Written> examples,
) sync* {
  final free = <String, List<Problem>>{};
  for (final problem in report) {
    if (_undefined.contains(problem.code)) {
      (free[problem.file] ??= []).add(problem);
    }
  }
  for (final p in report) {
    final written = examples[p.file];
    if (written == null) continue;
    if (written.isCall && _leftOut.contains(p.code)) continue;
    // An object that shows itself: what it is made of is not there.
    if (p.code != 'undefined_named_parameter' &&
        p.message.contains("type 'Example'") &&
        !_undefined.contains(p.code)) {
      continue;
    }
    final readers = free[p.file] ?? const <Problem>[];
    if (_undefined.contains(p.code)) {
      // By itself or on something of the reader's it is theirs, unless it looks like the package's.
      final on = RegExp("for the type '([^']+)'").firstMatch(p.message)?[1];
      final readers =
          on == null ||
          const {'Example', 'InvalidType'}.contains(on) ||
          RegExp('\\bclass $on\\b').hasMatch(written.from.code);
      if (readers && !written.package.claims(_about(p.message))) {
        continue;
      }
    } else if (switch (p.code) {
      // A reader's controller is no constant, and may be null.
      final code when code.contains('const') => readers.any(
        (r) => r.offset < p.end && r.end > p.offset,
      ),
      'unchecked_use_of_nullable_value' => readers.isNotEmpty,
      // Nor is the type known of what is made of one.
      'argument_type_not_assignable' =>
        readers.isNotEmpty && _about(p.message) == 'Object?',
      'uri_does_not_exist' => RegExp(
        r"'(?:package:my_app/|\w+\.dart')",
      ).hasMatch(p.message),
      _ => false,
    }) {
      continue;
    }
    final (:file, :line, :code) = written.from;
    // An error at the very end is told on the last line.
    final at = min(p.line - written.before - 1, code.split('\n').length - 1);
    yield (
      package: written.package.name,
      file: file,
      line: line + at,
      what: p.message.trim(),
    );
  }
}

/// The [members] of the packages' own types that [report] finds in none of the ways they were asked for.
Iterable<Wrong> _inMembers(
  List<Problem> report,
  Map<String, Members> members,
) sync* {
  final wrong = <(String, int), Set<String>>{};
  for (final p in report) {
    if (members.containsKey(p.file)) {
      (wrong[(p.file, p.line)] ??= {}).add(p.code);
    }
  }
  for (final MapEntry(key: file, value: (:package, :asked))
      in members.entries) {
    for (final MapEntry(key: line, value: places) in asked.entries) {
      final code = places.first.code;
      // The build of a widget's State is said to be the widget's.
      if (!package.claims(code.split('.').first) || code.endsWith('.build')) {
        continue;
      }
      // A parameter is there where only the others are missing.
      final parameter = wrong[(file, line + 3)] ?? const {};
      if (wrong[(file, line)] == null ||
          wrong[(file, line + 1)] == null ||
          wrong[(file, line + 2)] == null ||
          parameter.every((code) => code.startsWith('missing_'))) {
        continue;
      }
      for (final place in places) {
        yield (
          package: package.name,
          file: place.file,
          line: place.line,
          what: file.startsWith('readers_')
              ? '$code does not come with ${package.name}.dart.'
              : 'There is no $code.',
        );
      }
    }
  }
}

/// An error of the analyzer's: in [file] at [line], from [offset] to [end].
typedef Problem = ({
  String file,
  String code,
  String message,
  int line,
  int offset,
  int end,
});

List<Problem> _analyze(String directory) {
  final run = Process.runSync(Platform.resolvedExecutable, [
    'analyze',
    '--format=json',
    directory,
  ]);
  final line = LineSplitter.split(run.stdout as String)
      .where((l) => l.startsWith('{'))
      .firstOrNull;
  if (line == null) {
    stderr.writeln('dart analyze gave no report:\n${run.stdout}${run.stderr}');
    exit(2);
  }
  final report = jsonDecode(line) as Map<String, Object?>;
  return [
    for (final d
        in (report['diagnostics']! as List).cast<Map<String, Object?>>())
      if (d['severity'] == 'ERROR')
        if (d['location'] case {
          'file': final String path,
          'range': {
            'start': {'offset': final int offset, 'line': final int line},
            'end': {'offset': final int end},
          },
        })
          (
            file: path.split('/').last,
            code: d['code']! as String,
            message: d['problemMessage']! as String,
            line: line,
            offset: offset,
            end: end,
          ),
  ];
}

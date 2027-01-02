// Runs the tests of a package with few starts: `flutter test` starts a program of its own for each test file, and a
// file's first test warms that program up, which in a package of small files takes longer than the tests. Here the files
// are dealt out over a few entries, written to build/test_entries, and each entry is one program.
//
//     dart tool/test_package.dart packages/minimal_ui [packages/minimal_ui/example ...] [--jobs 2] [--entries 6]
//                                 [--part 1/2] [--files <file>,<file>] [--record] [flutter test's own arguments]
//     dart tool/test_package.dart --browser packages/ui_core [packages/ui_core/example ...] [--files <file>,<file>]
//                                 [flutter test's own arguments]
//
// The files stay as they are: `flutter test` in the package runs the same tests, each file by itself. Those for a browser
// alone, `@TestOn('browser')`, are left out here, as there; --browser runs them, and only them, in Chrome, and fails, too,
// when one of them ran no test. Those for another system than this one, such as `@TestOn('mac-os')`, are left out as well. A
// folder without tests is passed over.
//
// Files share a program where the folder's dart_test.yaml names the tag `alone`: there they are written for it. Elsewhere
// each file has one of its own. A file tagged `@Tags(['alone'])` keeps its own, too: it has to come first, as one that
// reads whether a typeface has been loaded, or that waits for a shader, which an earlier test may have asked for with its
// clock held. So does a file in a folder below test/ with a flutter_test_config.dart of its own. Files that load typefaces
// and files that don't never share one, as a typeface, once loaded, stays.
//
// --part runs one of so many parts, which take about as long as each other: the files of all the folders together are
// dealt out by tool/test_times.json. --record, in a run of all the files, writes there how long they took.
//
// --files runs only these test files of the folders, such as those that tool/tests_for.py finds for a change, named as in the
// repository: packages/minimal_ui/test/avatar_test.dart. One that isn't there fails the run; one whose tests are all left out
// by a tag doesn't.
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

void main(List<String> arguments) async {
  final rest = [...arguments];
  String? option(String name) {
    final at = rest.indexOf(name);
    if (at < 0) return null;
    final value = rest[at + 1];
    rest.removeRange(at, at + 2);
    return value;
  }

  final jobs = int.parse(option('--jobs') ?? '2');
  final only = option('--files')?.split(',').toSet();
  // A few files are through sooner with fewer starts.
  final wanted = int.parse(
    option('--entries') ?? '${only == null ? jobs * 3 : jobs}',
  );
  final [part, parts] = [
    for (final n in (option('--part') ?? '1/1').split('/')) int.parse(n),
  ];
  final record = rest.remove('--record');
  final browser = rest.remove('--browser');
  final folders = [
    for (final path in rest.takeWhile((argument) => !argument.startsWith('-')))
      _Folder(Directory(path).absolute.uri, only),
  ];
  final own = rest.sublist(folders.length);
  if (folders.isEmpty ||
      part < 1 ||
      part > parts ||
      record && (parts > 1 || only != null)) {
    stderr.writeln('See the head of tool/test_package.dart.');
    exitCode = 64;
    return;
  }
  final missing = {...?only};
  for (final folder in folders) {
    missing.removeAll([
      for (final browser in [false, true])
        for (final file in folder.files(browser: browser)) folder.named(file),
    ]);
  }
  if (missing.isNotEmpty) {
    stderr.writeln('No such test here: ${missing.join(', ')}');
    exitCode = 1;
    return;
  }
  if (browser) {
    for (final folder in folders) {
      final code = await folder.runInBrowser(own);
      if (code != 0) exitCode = code;
    }
    return;
  }
  final all = [
    for (final folder in folders)
      for (final file in folder.files()) (folder, file),
  ];
  double time((_Folder, File) one) =>
      one.$1.kept(one.$2) + (one.$1.isAlone(one.$2) ? _start : 0);
  final mine = _deal(
    all,
    parts,
    time,
    // The folders run one after the other, each as long as its longest file at the least.
    takes: (hand) =>
        [
          for (final folder in folders)
            [
              for (final one in hand)
                if (one.$1 == folder) time(one),
            ],
        ].fold(0, (sum, times) {
          if (times.isEmpty) return sum;
          final together = times.reduce((a, b) => a + b);
          return sum + math.max(together / jobs, times.reduce(math.max));
        }),
  )[part - 1];
  var ran = false;
  for (final folder in folders) {
    final files = [
      for (final (its, file) in mine)
        if (its == folder) file,
    ];
    if (files.isEmpty) continue;
    ran = true;
    final code = await folder.run(files, jobs, wanted, own);
    if (code != 0) exitCode = code;
  }
  if (!ran) stdout.writeln('No tests');
  if (record && exitCode == 0) {
    for (final folder in folders) {
      folder.record();
    }
  }
}

/// About how many seconds a program takes to start and to warm up.
const _start = 3.0;

/// A package, or its example, with tests.
class _Folder {
  _Folder(this.root, this.only)
    : tests = root.resolve('test/'),
      shared = _names(
        root.resolve('dart_test.yaml'),
        RegExp(r'^  alone:', multiLine: true),
      );

  final Uri root;

  /// The names in the repository of the files to run, null for all.
  final Set<String>? only;
  final Uri tests;

  /// Whether its files can share a program.
  final bool shared;

  static bool _names(Uri file, RegExp what) =>
      File.fromUri(file).existsSync() &&
      File.fromUri(file).readAsStringSync().contains(what);

  /// Its test files, or those for a [browser] alone.
  late final List<File> _files = [
    if (Directory.fromUri(tests).existsSync())
      for (final file in Directory.fromUri(
        tests,
      ).listSync(recursive: true).whereType<File>())
        if (file.path.endsWith('_test.dart')) file,
  ]..sort((a, b) => a.path.compareTo(b.path));

  /// Those of its test files that are to run, or those for a [browser] alone.
  List<File> files({bool browser = false}) => [
    for (final file in _files)
      if ((only?.contains(named(file)) ?? true) &&
          _names(file.uri, _forBrowser) == browser &&
          !_forOther.any((system) => _names(file.uri, system)))
        file,
  ];

  static final _forBrowser = RegExp(r"^@TestOn\('browser'\)", multiLine: true);

  // The entry that a file is written into doesn't have the file's own @TestOn.
  static final _forOther = [
    for (final (system, here) in [
      ('mac-os', Platform.isMacOS),
      ('windows', Platform.isWindows),
      ('linux', Platform.isLinux),
    ])
      if (!here) RegExp("^@TestOn\\('$system'\\)", multiLine: true),
  ];

  final _alone = <String, bool>{};

  /// Whether [file] keeps a program of its own. The dealing asks for each file again and again.
  bool isAlone(File file) => _alone[file.path] ??=
      !shared || _names(file.uri, RegExp(r"@Tags\(\[[^\]]*'alone'"));

  /// Whether a folder below test/ that [file] is in sets up its tests in its own way.
  bool _hasOwnConfig(File file) {
    for (
      var folder = file.uri.resolve('.');
      folder.path.length > tests.path.length;
      folder = folder.resolve('..')
    ) {
      if (File.fromUri(folder.resolve('flutter_test_config.dart'))
          .existsSync()) {
        return true;
      }
    }
    return false;
  }

  String _name(File file) => file.uri.path.substring(root.path.length);

  /// The name of [file] in the repository.
  String named(File file) => '$_path/${_name(file)}';

  /// How long each file took in the last run here, if there was one.
  late final _last = File.fromUri(root.resolve('build/test_times.json'));

  Map<String, double>? _lastTimes() => _last.existsSync()
      ? _seconds(jsonDecode(_last.readAsStringSync()))
      : null;

  /// Its name in the repository.
  late final String _path = root.path
      .replaceFirst(Platform.script.resolve('../').path, '')
      .replaceFirst(RegExp(r'/$'), '');

  late final Map<String, double>? _kept = switch (_keptTimes()[_path]) {
    final times? => _seconds(times),
    null => null,
  };

  /// How long [file] takes by the times the repository keeps; where it keeps none for this folder, by its length.
  double kept(File file) => _time(file, _kept);

  double _time(File file, Map<String, double>? times) => times == null
      ? 1 + file.lengthSync() / 4000
      : times[_name(file)] ?? times[_others] ?? 1;

  /// Runs [files] in about [wanted] programs, [jobs] at a time.
  Future<int> run(
    List<File> files,
    int jobs,
    int wanted,
    List<String> own,
  ) async {
    final folder = Directory.fromUri(root.resolve('build/test_entries/'));
    if (folder.existsSync()) folder.deleteSync(recursive: true);
    folder.createSync(recursive: true);
    final last = _lastTimes();
    final times = last == null ? _kept : {...?_kept, ...last};
    double time(File file) => _time(file, times);
    final whole = files.fold(0.0, (sum, file) => sum + time(file));
    // What flutter test is given, with how long it takes.
    final entries = <(double, String)>[];
    final together = {true: <File>[], false: <File>[]};
    for (final file in files) {
      if (!shared || _hasOwnConfig(file)) {
        entries.add((time(file), _name(file)));
      } else if (isAlone(file)) {
        entries.add(_entry(folder, entries.length + 1, [file], time));
      } else {
        together[_loadsTypefaces(file.uri)]!.add(file);
      }
    }
    final alone = entries.length;
    for (final files in together.values) {
      if (files.isEmpty) continue;
      final part = files.fold(0.0, (sum, file) => sum + time(file)) / whole;
      final count = (part * wanted).round().clamp(1, files.length);
      for (final hand in _deal(files, count, time)) {
        entries.add(_entry(folder, entries.length + 1, hand, time));
      }
    }
    entries.sort((a, b) => b.$1.compareTo(a.$1));
    final all = only == null ? '' : ' of ${_files.length}';
    stdout.writeln(
      '$_path: ${files.length}$all files in ${entries.length} programs, $alone of them alone',
    );
    final report = File.fromUri(folder.uri.resolve('run.json'));
    final run = await Process.start(
      'flutter',
      [
        'test',
        '--no-pub',
        '--concurrency=$jobs',
        '--file-reporter',
        'json:${report.path}',
        ...own,
        for (final (_, path) in entries) path,
      ],
      workingDirectory: Directory.fromUri(root).path,
      mode: ProcessStartMode.inheritStdio,
    );
    final code = await run.exitCode;
    if (report.existsSync()) _report(report);
    // Of files that were asked for, a tag may leave out every test: flutter test ends so when it ran none.
    return only != null && code == 79 ? 0 : code;
  }

  /// Writes an entry that runs [files], and says how long it takes.
  (double, String) _entry(
    Directory folder,
    int number,
    List<File> files,
    double Function(File file) time,
  ) {
    final config = File.fromUri(tests.resolve('flutter_test_config.dart'));
    final code = StringBuffer()
      ..writeln("import 'package:flutter/foundation.dart';")
      ..writeln("import 'package:flutter/widgets.dart';")
      ..writeln("import 'package:flutter_test/flutter_test.dart';")
      ..writeln();
    if (config.existsSync()) {
      code.writeln("import '../../test/flutter_test_config.dart' as config;");
    }
    // What the example shows its pages with, such as a theme or no menu bar: its gallery sets it, and leaves it so.
    final shown = <String>[];
    for (final (i, part) in {
      for (final file in files) ..._madeOf(file.uri),
    }.indexed) {
      if (!part.path.startsWith(root.resolve('example/lib/').path)) continue;
      final names = _set.allMatches(_textOf(part));
      if (names.isEmpty) continue;
      code.writeln(
        "import '../../${part.path.substring(root.path.length)}' as e$i;",
      );
      shown.addAll([for (final name in names) 'e$i.${name[1]}']);
    }
    final calls = StringBuffer();
    for (final (i, file) in files.indexed) {
      final path = file.uri.path.substring(tests.path.length);
      code.writeln("import '../../test/$path' as t$i;");
      // A group takes no main that waits.
      calls.writeln(
        file.readAsStringSync().contains(RegExp(r'main\(\) async'))
            ? '    await t$i.main();'
            : "    group('$path:', () {\n      tearDownAll(asNew);\n      t$i.main();\n    });",
      );
    }
    code
      ..writeln()
      ..writeln('Future<void> main() async {')
      ..writeAll([
        for (final (i, name) in shown.indexed) '  final shown$i = $name;\n',
      ])
      ..writeln('  void asNew() {')
      ..writeln('    _asNew();')
      ..writeAll([
        for (final (i, name) in shown.indexed) '    $name = shown$i;\n',
      ])
      ..writeln('  }')
      ..writeln()
      ..writeln('  Future<void> tests() async {')
      ..write(calls)
      ..writeln('  }')
      ..writeln()
      ..writeln(
        config.existsSync()
            ? '  await config.testExecutable(tests);'
            : '  await tests();',
      )
      ..writeln('}')
      ..writeln(_asNew);
    final name = 'entry_${number}_test.dart';
    File.fromUri(folder.uri.resolve(name)).writeAsStringSync('$code');
    return (
      files.fold(0.0, (sum, file) => sum + time(file)),
      'build/test_entries/$name',
    );
  }

  /// Runs its files for a browser in Chrome.
  Future<int> runInBrowser(List<String> own) async {
    final left = {for (final file in files(browser: true)) _name(file)};
    if (left.isEmpty) {
      stdout.writeln('$_path: no tests for a browser');
      return 0;
    }
    final build = Directory.fromUri(root.resolve('build/browser_tests/'))
      ..createSync(recursive: true);
    final report = File.fromUri(build.uri.resolve('run.json'));
    if (report.existsSync()) report.deleteSync();
    final run = await Process.start(
      'flutter',
      [
        'test',
        '--no-pub',
        '--platform',
        'chrome',
        '--file-reporter',
        'json:${report.path}',
        ...own,
        ...left,
      ],
      workingDirectory: root.toFilePath(),
      environment: {
        if (Platform.isLinux &&
            !Platform.environment.containsKey('CHROME_EXECUTABLE'))
          'CHROME_EXECUTABLE': _chromeWithWebGL(build),
      },
      mode: ProcessStartMode.inheritStdio,
    );
    final code = await run.exitCode;
    if (report.existsSync()) {
      final suites = <int, String>{};
      final tests = <int, String>{};
      for (final line in report.readAsLinesSync()) {
        switch (jsonDecode(line)) {
          case {
            'type': 'suite',
            'suite': {'id': final int id, 'path': final String path},
          }:
            suites[id] = path;
          case {
            'type': 'testStart',
            'test': {'id': final int id, 'suiteID': final int suite},
          }:
            tests[id] = suites[suite] ?? '';
          case {
            'type': 'testDone',
            'testID': final int id,
            'hidden': false,
            'skipped': false,
          }:
            left.removeWhere((name) => tests[id]!.endsWith('/$name'));
        }
      }
    }
    for (final name in left) {
      stdout.writeln('No test of $_path/$name was run.');
    }
    return code == 0 && left.isNotEmpty ? 1 : code;
  }

  /// A start of Chrome that has WebGL without a graphics chip, too, as on GitHub: Flutter hands no flag on to the browser.
  static String _chromeWithWebGL(Directory folder) {
    final script = File.fromUri(folder.uri.resolve('chrome.sh'))
      ..writeAsStringSync(
        '#!/bin/sh\n'
        r'exec google-chrome --enable-unsafe-swiftshader "$@"'
        '\n',
      );
    Process.runSync('chmod', ['+x', script.path]);
    return script.path;
  }

  /// Names what failed in [run], by the file it stands in, with the command that runs it alone, and keeps how long each
  /// file took, for the next run here to deal them out by.
  void _report(File run) {
    final entries = <int, String>{};
    final tests = <int, _Test>{};
    final times = <String, double>{};
    final failed = <String, Set<String>>{};
    final told = <int>{};
    for (final line in run.readAsLinesSync()) {
      final Object? event;
      try {
        event = jsonDecode(line);
      } on FormatException {
        continue;
      }
      switch (event) {
        case {
          'type': 'suite',
          'suite': {'id': final int id, 'path': final String path},
        }:
          entries[id] = path;
        case {
          'type': 'testStart',
          'time': final int time,
          'test': {
            'id': final int id,
            'name': final String name,
            'suiteID': final int entry,
          },
        }:
          tests[id] = _Test(name, time, entry, entries[entry] ?? '');
        // What was made and never disposed is told once, at the end of a program, with the tests that made it.
        case {
          'type': 'error',
          'testID': final int id,
          'error': final String error,
        }:
          final last = tests[id]!;
          for (final leak in {
            for (final match in _leaking.allMatches(error)) match[1]!.trim(),
          }) {
            for (final test in tests.values) {
              if (test.entry != last.entry || test.file == null) continue;
              if (!test.name.endsWith(leak)) continue;
              (failed[test.file!] ??= {}).add('Not disposed: $leak');
              told.add(id);
            }
          }
        case {
          'type': 'testDone',
          'time': final int time,
          'testID': final int id,
          'result': final String result,
        }:
          final test = tests[id]!;
          if (test.file case final file?) {
            times[file] = (times[file] ?? 0) + (time - test.start) / 1000;
          }
          if (result != 'success' && !told.contains(id)) {
            (failed[test.file ?? ''] ??= {}).add(test.name);
          }
      }
    }
    if (times.isNotEmpty) {
      _last.writeAsStringSync(jsonEncode({...?_lastTimes(), ...times}));
    }
    for (final MapEntry(key: path, value: names) in failed.entries) {
      stdout.writeln('\n${path.isEmpty ? 'Failed:' : 'Failed in $path:'}');
      for (final name in names) {
        stdout.writeln('  $name');
      }
      if (path.isNotEmpty) stdout.writeln('Alone: flutter test $path');
    }
  }

  /// Keeps for the repository how long its files took: by name those that took over a two-hundredth of the whole, and
  /// what the others took on average.
  void record() {
    final there = {for (final file in files()) _name(file)};
    final times = {
      for (final MapEntry(:key, :value) in (_lastTimes() ?? const {}).entries)
        if (there.contains(key)) key: value,
    };
    if (times.isEmpty) return;
    final least = times.values.reduce((a, b) => a + b) / 200;
    final others = [...times.values.where((time) => time < least)];
    final all = _keptTimes()
      ..[_path] = {
        for (final name in times.keys.toList()..sort())
          if (times[name]! >= least) name: _round(times[name]!),
        if (others.isNotEmpty)
          _others: _round(others.reduce((a, b) => a + b) / others.length),
      };
    _keptFile.writeAsStringSync(
      '${const JsonEncoder.withIndent(' ').convert({for (final path in all.keys.toList()..sort()) path: all[path]})}\n',
    );
  }
}

/// A test of a run: its name, when it began, and the program it ran in, with that program's file.
class _Test {
  _Test(String whole, this.start, this.entry, String path)
    : file = path.contains('/build/test_entries/')
          ? switch (_inEntry.firstMatch(whole)) {
              final match? => 'test/${match[1]}',
              null => null,
            }
          : whole.startsWith('loading ')
          ? null
          : RegExp(r'/(test/.*)$').firstMatch(path)?[1],
      name = whole.replaceFirst(_inEntry, '');

  static final _inEntry = RegExp(r'^(\S+_test\.dart): ?');

  final String name;
  final int start;
  final int entry;

  /// The file it stands in, when it stands in one.
  final String? file;
}

final _leaking = RegExp(r'^\s*test: (.+)$', multiLine: true);

/// Deals [files] out over [count] hands that take about as long as each other: the longest file first, each to the hand
/// that is then done soonest. [takes] says how long a hand takes, by default as long as its files one after the other.
List<List<T>> _deal<T>(
  List<T> files,
  int count,
  double Function(T file) time, {
  double Function(List<T> hand)? takes,
}) {
  final whole =
      takes ?? (hand) => hand.fold(0.0, (sum, file) => sum + time(file));
  final hands = List.generate(count, (_) => <T>[]);
  for (final file in [...files]..sort((a, b) => time(b).compareTo(time(a)))) {
    final after = [
      for (final hand in hands) whole([...hand, file]),
    ];
    hands[after.indexOf(after.reduce(math.min))].add(file);
  }
  return hands;
}

/// What stands at the end of an entry: a file that leaves a window's size, a platform or a way to show the focus
/// behind takes it away from the next. An entry adds what the example's pages are shown with.
const _asNew = '''

void _asNew() {
  if (BindingBase.debugBindingType() == null) return;
  final binding = TestWidgetsFlutterBinding.instance;
  binding.platformDispatcher.clearAllTestValues();
  for (final view in binding.platformDispatcher.views) {
    view.reset();
  }
  debugDefaultTargetPlatformOverride = null;
  FocusManager.instance.highlightStrategy = FocusHighlightStrategy.automatic;
}''';

/// A variable that an example keeps for all its pages, by its name: each begins with "kit".
final _set = RegExp(
  r'^(?!final |const |late |import |export )\w[^=\n]* (kit\w+)(?: =(?!>).*|;)$',
  multiLine: true,
);

/// Whether [file], or a file of the tests it is made of, loads a typeface.
bool _loadsTypefaces(Uri file) => _madeOf(
  file,
).any((part) => _textOf(part).contains(RegExp(r'FontLoader|[lL]oad\w*Font')));

/// [file] and those of the tests and the example that it is made of.
Set<Uri> _madeOf(Uri file, [Set<Uri>? seen]) {
  seen ??= {};
  if (_textOf(file).isEmpty || !seen.add(file)) return seen;
  for (final match in RegExp(
    r"^(?:import|part|export) '([^:']+)'",
    multiLine: true,
  ).allMatches(_textOf(file))) {
    _madeOf(file.resolve(match[1]!), seen);
  }
  return seen;
}

final _texts = <Uri, String>{};

String _textOf(Uri file) => _texts[file] ??= File.fromUri(file).existsSync()
    ? File.fromUri(file).readAsStringSync()
    : '';

/// The times that the repository keeps, by folder and file, in seconds.
final _keptFile = File.fromUri(Platform.script.resolve('test_times.json'));

Map<String, Object?> _keptTimes() => _keptFile.existsSync()
    ? jsonDecode(_keptFile.readAsStringSync()) as Map<String, Object?>
    : {};

/// What stands there for the files that aren't named, on average.
const _others = 'others';

double _round(double seconds) =>
    seconds < 10 ? (seconds * 10).round() / 10 : seconds.roundToDouble();

Map<String, double> _seconds(Object? times) => {
  for (final MapEntry(:key, :value) in (times! as Map<String, Object?>).entries)
    key: (value! as num).toDouble(),
};

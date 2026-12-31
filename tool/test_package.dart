// Runs the tests of one package with few starts: `flutter test` starts a program of its own for each test file, and a
// file's first test warms that program up, which in a package of small files takes longer than the tests. Here the files
// are dealt out over a few entries, written to build/test_entries, and each entry is one program.
//
//     dart tool/test_package.dart packages/minimal_ui [--jobs 2] [--entries 6] [--part 1/2] [--record]
//                                                     [flutter test's own arguments]
//
// The files stay as they are: `flutter test` in the package runs the same tests, each file by itself. Those for a browser
// alone are left out here, as there.
//
// --part runs one of so many parts, which take about as long as each other by tool/test_times.json. --record writes
// there how long the files of the package took, after a run of all of them; a file that isn't named took a second or two.
//
// A file keeps a program of its own with `@Tags(['alone'])`: it reads what only the first to come sees (whether a
// typeface has been loaded). Files that load typefaces and files that don't never share one, as a typeface, once
// loaded, stays.
import 'dart:convert';
import 'dart:io';

void main(List<String> arguments) async {
  final rest = [...arguments];
  int number(String name, int without) {
    final at = rest.indexOf(name);
    if (at < 0) return without;
    final value = int.parse(rest[at + 1]);
    rest.removeRange(at, at + 2);
    return value;
  }

  final package = Directory(rest.removeAt(0)).absolute;
  final jobs = number('--jobs', 2);
  final wanted = number('--entries', jobs * 3);
  final record = rest.remove('--record');
  var (part, parts) = (1, 1);
  if (rest.indexOf('--part') case final at when at >= 0) {
    [part, parts] = [for (final n in rest[at + 1].split('/')) int.parse(n)];
    rest.removeRange(at, at + 2);
  }
  final root = package.uri;
  final tests = Directory.fromUri(root.resolve('test/'));
  var files = [
    if (tests.existsSync())
      for (final file in tests.listSync(recursive: true).whereType<File>())
        if (file.path.endsWith('_test.dart') &&
            !file.readAsStringSync().contains("@TestOn('browser')"))
          file,
  ]..sort((a, b) => a.path.compareTo(b.path));
  bool isAlone(File file) =>
      file.readAsStringSync().contains(RegExp(r"@Tags\(\[[^\]]*'alone'"));
  final kept = _kept(root);
  if (parts > 1) {
    files = _deal(
      files,
      parts,
      (file) => _time(file, root, kept) + (isAlone(file) ? 3 : 0),
    )[part - 1];
  }
  if (files.isEmpty) {
    stdout.writeln('No tests');
    return;
  }
  final folder = Directory.fromUri(root.resolve('build/test_entries/'));
  if (folder.existsSync()) folder.deleteSync(recursive: true);
  folder.createSync(recursive: true);

  final alone = <File>[];
  final together = {true: <File>[], false: <File>[]};
  for (final file in files) {
    if (isAlone(file)) {
      alone.add(file);
    } else {
      together[_loadsTypefaces(file.uri, {})]!.add(file);
    }
  }
  final times = _times(root) ?? kept;
  double time(File file) => _time(file, root, times);
  final whole = files.fold(0.0, (sum, file) => sum + time(file));
  final config = File.fromUri(root.resolve('test/flutter_test_config.dart'));
  final entries = <(double, String)>[];
  void write(List<File> files) {
    final name = 'entry_${entries.length + 1}_test.dart';
    final code = StringBuffer()
      ..writeln("import 'package:flutter/foundation.dart';")
      ..writeln("import 'package:flutter/widgets.dart';")
      ..writeln("import 'package:flutter_test/flutter_test.dart';")
      ..writeln();
    if (config.existsSync()) {
      code.writeln("import '../../test/flutter_test_config.dart' as config;");
    }
    final calls = StringBuffer();
    for (final (i, file) in files.indexed) {
      final path = file.uri.path.substring(tests.uri.path.length);
      code.writeln("import '../../test/$path' as t$i;");
      // A group takes no main that waits.
      calls.writeln(
        file.readAsStringSync().contains(RegExp(r'main\(\) async'))
            ? '    await t$i.main();'
            : "    group('$path:', () {\n      tearDownAll(_asNew);\n      t$i.main();\n    });",
      );
    }
    code
      ..writeln()
      ..writeln('Future<void> main() async {')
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
    File.fromUri(folder.uri.resolve(name)).writeAsStringSync('$code');
    entries.add((files.fold(0.0, (sum, file) => sum + time(file)), name));
  }

  for (final file in alone) {
    write([file]);
  }
  for (final files in together.values) {
    if (files.isEmpty) continue;
    final part = files.fold(0.0, (sum, file) => sum + time(file)) / whole;
    final count = (part * wanted).round().clamp(1, files.length);
    _deal(files, count, time).forEach(write);
  }
  entries.sort((a, b) => b.$1.compareTo(a.$1));
  stdout.writeln(
    '${files.length} files in ${entries.length} entries, ${alone.length} of them alone',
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
      ...rest,
      for (final (_, name) in entries) 'build/test_entries/$name',
    ],
    workingDirectory: package.path,
    mode: ProcessStartMode.inheritStdio,
  );
  exitCode = await run.exitCode;
  if (!report.existsSync()) return;
  _report(root, report);
  if (record && exitCode == 0) _record(root);
}

/// Deals [files] out over [count] hands that take about as long as each other: the longest first, each to the hand with
/// the least so far.
List<List<File>> _deal(
  List<File> files,
  int count,
  double Function(File file) time,
) {
  final long = [...files]..sort((a, b) => time(b).compareTo(time(a)));
  final hands = List.generate(count, (_) => <File>[]);
  final sums = List.filled(count, 0.0);
  for (final file in long) {
    var least = 0;
    for (var i = 1; i < count; i++) {
      if (sums[i] < sums[least]) least = i;
    }
    hands[least].add(file);
    sums[least] += time(file);
  }
  return hands;
}

String _name(File file, Uri root) => file.uri.path.substring(root.path.length);

/// How long [file] takes by [times]; where nothing is known of its package, by its length.
double _time(File file, Uri root, Map<String, double>? times) => times == null
    ? 1 + file.lengthSync() / 4000
    : times[_name(file, root)] ?? 1;

final _file = RegExp(r'^(\S+_test\.dart): ?');
final _leaking = RegExp(r'^\s*test: (.+)$', multiLine: true);

/// Names what failed, by the file it stands in, with the command that runs it alone, and keeps how long each file took,
/// for the next run to deal them out by.
void _report(Uri root, File record) {
  final tests = <int, (String, int, int)>{};
  final times = <String, double>{};
  final failed = <String, Set<String>>{};
  final named = <int>{};
  for (final line in record.readAsLinesSync()) {
    final Object? event;
    try {
      event = jsonDecode(line);
    } on FormatException {
      continue;
    }
    switch (event) {
      case {
        'type': 'testStart',
        'time': final int time,
        'test': {
          'id': final int id,
          'name': final String name,
          'suiteID': final int entry,
        },
      }:
        tests[id] = (name, time, entry);
      // What was made and never disposed is told once, at the end of an entry, with the tests that made it.
      case {
            'type': 'error',
            'testID': final int id,
            'error': final String error,
          }
          when _file.firstMatch(tests[id]!.$1) == null:
        for (final leak in {
          for (final match in _leaking.allMatches(error)) match[1]!.trim(),
        }) {
          for (final (name, _, entry) in tests.values) {
            final file = _file.firstMatch(name);
            if (file == null || entry != tests[id]!.$3) continue;
            if (!name.endsWith(leak)) continue;
            (failed['test/${file[1]}'] ??= {}).add('Not disposed: $leak');
            named.add(id);
          }
        }
      case {
        'type': 'testDone',
        'time': final int time,
        'testID': final int id,
        'result': final String result,
      }:
        final (name, start, _) = tests[id]!;
        final file = _file.firstMatch(name);
        final path = file == null ? '' : 'test/${file[1]}';
        if (file != null) {
          times[path] = (times[path] ?? 0) + (time - start) / 1000;
        }
        if (result != 'success' && !named.contains(id)) {
          (failed[path] ??= {}).add(name.substring(file?.end ?? 0));
        }
    }
  }
  if (times.isNotEmpty) {
    File.fromUri(root.resolve('build/test_times.json'))
        .writeAsStringSync(jsonEncode({...?_times(root), ...times}));
  }
  for (final MapEntry(key: path, value: names) in failed.entries) {
    stdout.writeln('\n${path.isEmpty ? 'Failed:' : 'Failed in $path:'}');
    for (final name in names) {
      stdout.writeln('  $name');
    }
    if (path.isNotEmpty) stdout.writeln('Alone: flutter test $path');
  }
}

/// What stands at the end of an entry: a file that leaves a window's size, a platform or a way to show the focus
/// behind takes it away from the next.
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

/// Whether [file], or a file of the tests it is made of, loads a typeface.
bool _loadsTypefaces(Uri file, Set<Uri> seen) {
  if (!seen.add(file)) return false;
  final source = File.fromUri(file);
  if (!source.existsSync()) return false;
  final code = source.readAsStringSync();
  if (code.contains(RegExp(r'FontLoader|[lL]oad\w*Font'))) return true;
  return RegExp(r"^(?:import|part|export) '([^:']+)'", multiLine: true)
      .allMatches(code)
      .any((match) => _loadsTypefaces(file.resolve(match[1]!), seen));
}

/// How long each file took in the last run here (build/test_times.json), if there was one.
Map<String, double>? _times(Uri root) {
  final file = File.fromUri(root.resolve('build/test_times.json'));
  return file.existsSync()
      ? _seconds(jsonDecode(file.readAsStringSync()))
      : null;
}

Map<String, double> _seconds(Object? times) => {
  for (final MapEntry(:key, :value) in (times! as Map<String, Object?>).entries)
    key: (value! as num).toDouble(),
};

/// The times that the repository keeps, by package.
final _keptTimes = File.fromUri(Platform.script.resolve('test_times.json'));

String _package(Uri root) => root.path
    .substring(Platform.script.resolve('../').path.length)
    .replaceFirst(RegExp(r'/$'), '');

Map<String, double>? _kept(Uri root) {
  if (!_keptTimes.existsSync()) return null;
  final all = jsonDecode(_keptTimes.readAsStringSync()) as Map<String, Object?>;
  final its = all[_package(root)];
  return its == null ? null : _seconds(its);
}

/// Keeps for the repository how long the files of a package took: those that took over a second and a half.
void _record(Uri root) {
  final all = _keptTimes.existsSync()
      ? jsonDecode(_keptTimes.readAsStringSync()) as Map<String, Object?>
      : <String, Object?>{};
  all[_package(root)] = {
    for (final MapEntry(:key, :value) in (_times(root) ?? const {}).entries)
      if (value >= 1.5 && File.fromUri(root.resolve(key)).existsSync())
        key: value.round(),
  };
  final sorted = {for (final key in all.keys.toList()..sort()) key: all[key]};
  _keptTimes.writeAsStringSync(
    '${const JsonEncoder.withIndent(' ').convert(sorted)}\n',
  );
}

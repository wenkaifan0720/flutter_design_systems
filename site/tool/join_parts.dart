import 'dart:convert';
import 'dart:io';

/// Joins the small parts of the previews' code, so that a preview asks the
/// server for some ten files of code instead of some 450.
///
///     dart tool/join_parts.dart <the folder of a build>
///
/// The compiler makes a part of every piece of code that another set of
/// deferred imports needs: 1800 for all looks, most of them under 2 KB. GitHub
/// Pages turns a reader away who asks for too many files. Here the parts under
/// [_alone] bytes are joined, one file for each deferred import and one with
/// those that half of the imports need. A larger part stays a file of its own,
/// which every look that needs it finds in the browser's store.
///
/// join_parts.js, which goes into the build's page, loads the files.
void main(List<String> args) {
  final build = args.single;
  final code = File('$build/main.dart.js').readAsStringSync();
  final found = _table.allMatches(code).toList();
  if (found.length != 1) {
    _stop(
      "main.dart.js doesn't have the one table of parts this script reads. "
      'The compiler may write it another way now.',
    );
  }
  final [libraries!, uris!, hashes!] = found.single.groups([1, 2, 3]);
  // Which parts each deferred import needs, as places in the two lists.
  final imports = {
    for (final library in _import.allMatches(libraries))
      library[1] ?? library[2]!: (jsonDecode(library[3]!) as List).cast<int>(),
  };
  final names = (jsonDecode(uris) as List).cast<String>();
  final marks = (jsonDecode(hashes) as List).cast<String>();
  if (libraries.replaceAll(_import, '').replaceAll(',', '') != '{}' ||
      names.length != marks.length ||
      !names.every(_name.hasMatch)) {
    _stop('the table of parts in main.dart.js has a form it had not before.');
  }
  final all = {for (var i = 0; i < names.length; i++) i};
  _same('the parts the imports name and those in the list', {
    for (final needed in imports.values) ...needed,
  }, all);
  _same('the parts in the list and the files', names.toSet(), {
    for (final file in Directory(build).listSync().whereType<File>())
      if (file.uri.pathSegments.last case final name
          when name.startsWith('main.dart.js_'))
        name,
  });

  File part(String name) => File('$build/$name');
  final small = {
    for (final i in all)
      if (part(names[i]).lengthSync() < _alone) i,
  };
  final shared = {
    for (final i in small)
      if (imports.values.where((needed) => needed.contains(i)).length * 2 >=
          imports.length)
        i,
  };
  final joined = {
    'shared': shared.toList(),
    for (final MapEntry(key: name, value: needed) in imports.entries)
      name: [
        for (final i in needed)
          if (small.contains(i) && !shared.contains(i)) i,
      ],
  };
  if (joined.length != imports.length + 1) {
    _stop('a deferred import is called "shared", as the file for all is.');
  }
  final texts = {for (final i in small) i: part(names[i]).readAsStringSync()};
  for (final MapEntry(key: name, value: parts) in joined.entries) {
    part(_joined(name))
        .writeAsStringSync([for (final i in parts) texts[i]].join('\n'));
  }
  for (final i in small) {
    part(names[i]).deleteSync();
  }

  // What was written, read again: every part an import needs is in the files
  // the page loads for it.
  final written = <String, Set<String>>{};
  Set<String> marksIn(String name) => written[name] ??= {
    for (final mark in _mark.allMatches(part(name).readAsStringSync()))
      mark[1]!,
  };
  for (final MapEntry(key: name, value: needed) in imports.entries) {
    final missing = [
      for (final i in needed)
        if (!marksIn(switch (i) {
          _ when !small.contains(i) => names[i],
          _ when shared.contains(i) => _joined('shared'),
          _ => _joined(name),
        }).contains(marks[i]))
          names[i],
    ];
    if (missing.isNotEmpty) {
      _stop('the files for "$name" lack ${missing.join(', ')}.');
    }
  }

  String numbers(Iterable<int> parts) => jsonEncode([
    for (final i in parts) int.parse(_name.firstMatch(names[i])![1]!),
  ]);
  final loader = File.fromUri(Platform.script.resolve('join_parts.js'))
      .readAsStringSync()
      .replaceFirst('ALONE', numbers(all.difference(small)))
      .replaceFirst('SHARED', numbers(shared));
  final page = File('$build/index.html');
  final text = page.readAsStringSync();
  const start = '<script src="flutter_bootstrap.js" async></script>';
  if (start.allMatches(text).length != 1) {
    _stop("index.html doesn't start Flutter with $start");
  }
  page.writeAsStringSync(
    text.replaceFirst(start, '<script>\n$loader  </script>\n  $start'),
  );
  final files = all.length - small.length + joined.length;
  stdout.writeln('${all.length} parts of code are in $files files');
}

/// A part of this many bytes or more is a file of its own.
const _alone = 24000;

final _table = RegExp(
  r'deferredLibraryParts:(\{[^{}]*\}),\s*'
  r'deferredPartUris:(\[[^\[\]]*\]),\s*'
  r'deferredPartHashes:(\[[^\[\]]*\])',
);
final _import = RegExp(r'(?:"([^"]+)"|([\w$]+)):(\[[\d,]*\])');
final _name = RegExp(r'^main\.dart\.js_(\d+)\.part\.js$');

/// How a part says which it is once it is loaded.
final _mark = RegExp(
  r'\(a=>\{a\["([^"]+)"\]=a\.current\}\)\(\$__dart_deferred_initializers__\)',
);

String _joined(String name) => 'main.dart.js_$name.part.js';

void _same<T>(String what, Set<T> one, Set<T> other) {
  final differing = {...one.difference(other), ...other.difference(one)};
  if (differing.isNotEmpty) {
    _stop('$what are not the same: ${differing.take(10).join(', ')}');
  }
}

Never _stop(String why) {
  stderr.writeln('join_parts: $why');
  exit(1);
}

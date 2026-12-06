// Writes the fix data a package needs for the ui_core and ui_core_test names it re-exports.
//
//   dart tool/reexport_fix_data.dart [--check | --all-libraries] <package directory>...
//
// dart fix changes a name only in a file that imports a library its fix data lists, and it follows no re-export: an
// app that imports only a design system's library gets none of ui_core's fixes for the names that library exports,
// nor for the design system's typedefs of ui_core types (typedef MyStyle = RawStyle; MyStyle(fill: ...)). For each
// package given, this reads ui_core's and ui_core_test's lib/fix_data.yaml and the package's own export directives
// (their show and hide lists, followed through its src/ libraries) and typedefs, and writes
// lib/fix_data/<source>.yaml: each transform for a name the package's libraries export, listing those libraries, and
// a copy for each typedef of the type the transform is in, under the typedef's name. dart fix reads lib/fix_data/
// beside the package's own lib/fix_data.yaml. A package that exports none of them gets no file.
//
// --check writes nothing and exits 1 when a package's files are not what this would write. --all-libraries writes
// lib/fix_data/migrate_<source>.yaml instead, listing every library of the package, for tool/migrate.sh.
import 'dart:io';

/// A package whose fix data other packages re-export: its name and the libraries its transforms list.
class Source {
  Source(this.name, this.root);

  final String name;
  final String root;

  late final List<Transform> transforms = Transform.parseAll(
    File('$root/lib/fix_data.yaml').readAsStringSync(),
  );

  /// The names a transform can be in: the containers and top-level elements its transforms name.
  late final Set<String> owners = {for (final t in transforms) t.owner};

  /// Whether [uri] (from an export directive) names one of this package's public libraries.
  bool exportsFrom(String uri) =>
      transforms.any((t) => t.uris.any((u) => uri == 'package:$name/$u'));
}

/// One transform of a fix_data.yaml, kept as its text.
class Transform {
  Transform(this.lines);

  final List<String> lines;

  static final _uris = RegExp(r"^(\s+)uris: \[(.*)\]\s*$");
  static final _container = RegExp(
    r"^(\s+)(inClass|inEnum|inMixin|inExtension): '(\w+)'\s*$",
  );
  static final _topLevel = RegExp(
    r"^\s+(class|enum|mixin|extension|function|typedef|variable|constant): '(\w+)'\s*$",
  );

  /// The transforms under `transforms:`, with YAML aliases of `uris` lists (&uris, *uris) written out.
  static List<Transform> parseAll(String text) {
    final anchors = <String, String>{};
    final anchor = RegExp(r"^(\s+uris: )&(\w+) (\[.*\])\s*$");
    final alias = RegExp(r"^(\s+uris: )\*(\w+)\s*$");
    final lines = <String>[];
    for (final line in text.split('\n')) {
      final a = anchor.firstMatch(line);
      final b = alias.firstMatch(line);
      if (a != null) {
        anchors[a[2]!] = a[3]!;
        lines.add('${a[1]}${a[3]}');
      } else if (b != null) {
        lines.add('${b[1]}${anchors[b[2]!]}');
      } else {
        lines.add(line);
      }
    }
    final start = lines.indexWhere((l) => l.trimRight() == 'transforms:');
    final transforms = <Transform>[];
    for (final line in lines.skip(start + 1)) {
      if (line.startsWith('  - title:')) {
        transforms.add(Transform([line]));
      } else if (transforms.isNotEmpty) {
        transforms.last.lines.add(line);
      }
    }
    for (final t in transforms) {
      while (t.lines.isNotEmpty && t.lines.last.trim().isEmpty) {
        t.lines.removeLast();
      }
    }
    return transforms;
  }

  /// The libraries the transform lists, as written (paths from the package's lib/).
  List<String> get uris {
    final m = lines.map(_uris.firstMatch).nonNulls.first;
    return [
      for (final u in m[2]!.split(','))
        if (u.trim().isNotEmpty)
          u.trim().replaceAll("'", '').replaceAll('"', ''),
    ];
  }

  /// The type the element is in (inClass and the like), or null for a top-level element.
  String? get container =>
      lines.map(_container.firstMatch).nonNulls.firstOrNull?[3];

  /// The name the element is reached by: its container, or the top-level element itself.
  String get owner =>
      container ?? lines.map(_topLevel.firstMatch).nonNulls.first[2]!;

  /// This transform listing [libraries], and in [container] instead of its own when given.
  String write(List<String> libraries, {String? container}) => [
    for (final line in lines)
      if (_uris.firstMatch(line) case final m?)
        "${m[1]}uris: [${libraries.map((l) => "'$l'").join(', ')}]"
      else if (container != null && _container.firstMatch(line) != null)
        line.replaceFirst(RegExp(r"'\w+'"), "'$container'")
      else
        line,
  ].join('\n');
}

/// An export directive: the library it names and its show or hide list.
class Export {
  Export(this.uri, this.show, this.hide);

  final String uri;
  final Set<String>? show;
  final Set<String> hide;

  bool passes(String name) =>
      (show?.contains(name) ?? true) && !hide.contains(name);

  static final _directive = RegExp(
    r"^export\s+'([^']+)'([^;]*);",
    multiLine: true,
  );

  static List<Export> parseAll(String text) => [
    for (final m in _directive.allMatches(text))
      Export(m[1]!, _names(m[2]!, 'show'), _names(m[2]!, 'hide') ?? const {}),
  ];

  /// The names after [keyword] (show or hide) in [combinators], or null when there is no such list.
  static Set<String>? _names(String combinators, String keyword) {
    final m = RegExp(
      '\\b$keyword\\b(.*?)(?=\\b(?:show|hide)\\b|\$)',
      dotAll: true,
    ).firstMatch(combinators);
    if (m == null) return null;
    return {
      for (final n in m[1]!.split(','))
        if (n.trim().isNotEmpty) n.trim(),
    };
  }
}

/// A package that may re-export the sources: its libraries, what each exports, and its typedefs.
class Package {
  Package(this.root, this.sources, {String? where})
    : where = where ?? root,
      name = RegExp(
        r'^name: (\w+)',
        multiLine: true,
      ).firstMatch(File('$root/pubspec.yaml').readAsStringSync())![1]! {
    final lib = Directory('$root/lib');
    if (!lib.existsSync()) return;
    for (final f in lib.listSync(recursive: true).whereType<File>()) {
      if (!f.path.endsWith('.dart')) continue;
      final path = f.path.substring(lib.path.length + 1);
      final text = f.readAsStringSync();
      _exports[path] = Export.parseAll(text);
      for (final m in _typedef.allMatches(text)) {
        _typedefs.putIfAbsent(path, () => {})[m[1]!] = m[2]!;
      }
    }
  }

  final String root;

  /// The package's directory from the repository's root, as the header names it.
  final String where;
  final String name;
  final List<Source> sources;
  final _exports = <String, List<Export>>{};
  final _typedefs = <String, Map<String, String>>{};
  final _visible = <String, Map<String, String>>{};

  static final _typedef = RegExp(
    r'^typedef\s+(\w+)(?:<[^=]*>)?\s*=\s*(\w+)\s*(?:<[^;]*>)?\s*;',
    multiLine: true,
  );

  /// The libraries under lib/, as paths from lib/ (the form fix data lists them in).
  List<String> get libraries => _exports.keys.toList()..sort();

  /// The library path [uri] names from the library at [from], or null when it is not this package's.
  String? _resolve(String from, String uri) {
    if (uri.startsWith('package:$name/')) {
      return uri.substring('package:$name/'.length);
    }
    if (uri.contains(':')) return null;
    final out = <String>[];
    for (final part in [...from.split('/')..removeLast(), ...uri.split('/')]) {
      if (part == '..') {
        if (out.isNotEmpty) out.removeLast();
      } else if (part != '.') {
        out.add(part);
      }
    }
    return out.join('/');
  }

  /// What importing [library] brings in of the sources' names: each name, with the source it comes from, or for a
  /// typedef of a source's type, '=' and that type.
  Map<String, String> visible(String library, [Set<String>? seen]) {
    if (_visible[library] case final done?) return done;
    seen ??= {};
    if (!seen.add(library)) return const {};
    final names = <String, String>{
      for (final e in (_typedefs[library] ?? const <String, String>{}).entries)
        if (sources.any((s) => s.owners.contains(e.value)))
          e.key: '=${e.value}',
    };
    for (final export in _exports[library] ?? const <Export>[]) {
      final source = sources
          .where((s) => s.exportsFrom(export.uri))
          .firstOrNull;
      if (source != null) {
        for (final owner in source.owners) {
          if (export.passes(owner)) names[owner] = source.name;
        }
        continue;
      }
      final target = _resolve(library, export.uri);
      if (target == null || !_exports.containsKey(target)) continue;
      for (final e in visible(target, seen).entries) {
        if (export.passes(e.key)) names[e.key] = e.value;
      }
    }
    return _visible[library] = names;
  }

  /// Whether the package's pubspec names [source] under dependencies: (not dev_dependencies:).
  bool dependsOn(Source source) {
    final spec = File('$root/pubspec.yaml').readAsStringSync();
    final deps = RegExp(
      r'^dependencies:\n((?:[ #].*\n|\n)*)',
      multiLine: true,
    ).firstMatch(spec);
    return deps != null &&
        RegExp('^  ${source.name}:', multiLine: true).hasMatch(deps[1]!);
  }

  /// The fix data for [source]'s names, or null when the package does not depend on [source] or re-exports none of
  /// its names.
  ///
  /// A transform lists every library that exports the name it is reached by (a type or a top-level element) or a
  /// typedef of that type, and for a member of a type, the package's public libraries (lib/*.dart) too: an app reads
  /// a member through a value the package hands it (theme.style.fill) without importing the type. With
  /// [allLibraries], every library of the package is listed, for a migration of the package's own files, whose
  /// values often have types no import names.
  String? fixData(Source source, {bool allLibraries = false}) {
    if (!dependsOn(source)) return null;
    // A package that re-exports none of the source's names leaves them to the source's own fix data.
    final reexports = libraries.any(
      (l) => visible(l).values.any(
        (v) =>
            v == source.name || source.owners.contains(v.replaceFirst('=', '')),
      ),
    );
    if (!allLibraries && !reexports) return null;
    final public = [
      for (final l in libraries)
        if (!l.contains('/')) l,
    ];
    final blocks = <String>[];
    for (final t in source.transforms) {
      final aliases = {
        for (final l in libraries)
          for (final e in visible(l).entries)
            if (e.value == '=${t.owner}') e.key,
      }.toList()..sort();
      final reached = [
        for (final l in libraries)
          if (allLibraries ||
              visible(l)[t.owner] == source.name ||
              aliases.any((a) => visible(l)[a] == '=${t.owner}') ||
              (t.container != null && public.contains(l)))
            l,
      ];
      if (reached.isNotEmpty) blocks.add(t.write(reached));
      if (t.container == null) continue;
      for (final alias in aliases) {
        final through = [
          for (final l in libraries)
            if (allLibraries || visible(l)[alias] == '=${t.owner}') l,
        ];
        blocks.add(t.write(through, container: alias));
      }
    }
    if (blocks.isEmpty) return null;
    final from = source.name;
    final header = allLibraries
        ? '# Written by tool/migrate.sh for one run of dart fix over $name\'s own files, then removed.\n'
        : '# Written by tool/reexport_fix_data.dart from $from\'s lib/fix_data.yaml: its transforms for the names an app\n'
              '# reaches through $name, listed under $name\'s libraries, and copies for $name\'s typedefs of the types\n'
              '# they are in. dart fix follows no re-export, so an app that imports only $name needs these. Do not edit:\n'
              '# run `dart tool/reexport_fix_data.dart $where` after $from\'s fix data changes.\n';
    return '${header}version: 1\ntransforms:\n${blocks.join('\n')}\n';
  }
}

void main(List<String> args) {
  final check = args.contains('--check');
  final all = args.contains('--all-libraries');
  final dirs = args.where((a) => !a.startsWith('--')).toList();
  if (dirs.isEmpty) {
    stderr.writeln(
      'usage: dart tool/reexport_fix_data.dart [--check | --all-libraries] <package directory>...',
    );
    exit(2);
  }
  final repo = File.fromUri(Platform.script).parent.parent.path;
  final sources = [
    Source('ui_core', '$repo/packages/ui_core'),
    Source('ui_core_test', '$repo/packages/ui_core_test'),
  ];
  final top = Directory(repo).absolute.uri.normalizePath().path;
  var stale = 0;
  for (final dir in dirs) {
    final at = Directory(dir).absolute.uri.normalizePath().path;
    final where = at.startsWith(top)
        ? at.substring(top.length).replaceAll(RegExp(r'/$'), '')
        : dir;
    final package = Package(dir, sources, where: where);
    for (final source in sources) {
      if (source.name == package.name) continue;
      final file = File(
        '$dir/lib/fix_data/${all ? 'migrate_' : ''}${source.name}.yaml',
      );
      final want = package.fixData(source, allLibraries: all);
      final have = file.existsSync() ? file.readAsStringSync() : null;
      if (want == have) continue;
      if (check) {
        stale++;
        stdout.writeln(
          '${file.path} is out of date: run dart tool/reexport_fix_data.dart $dir',
        );
      } else if (want == null) {
        file.deleteSync();
        stdout.writeln('removed ${file.path}');
      } else {
        file.parent.createSync(recursive: true);
        file.writeAsStringSync(want);
        final count = '  - title:'.allMatches(want).length;
        stdout.writeln('wrote ${file.path} ($count transforms)');
      }
    }
  }
  if (stale > 0) exit(1);
}

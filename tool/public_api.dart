// Checks that the next version of a package keeps the code of an app that uses the last one: it compares what each package
// gives its apps here with what its last version on pub.dev gives them.
//
//     dart tool/public_api.dart [<package>...] [--since <package>=<commit>]
//
// Without a package it checks all of packages/. Run it from the repository's root after flutter pub get. It prints a line for
// each place that can break an app and exits 1:
//
//   - a library, a name, a member, a constructor or an enum's value that is gone;
//   - a parameter that is gone, has to be given now, or takes less than before;
//   - a result, a field or a constant that is of a wider type than before;
//   - a constant or a constructor that is no longer const;
//   - a class that can't be built, extended or implemented any more, asks its subclasses for a new member, or has lost a
//     supertype.
//
// What is only new, a parameter's default and the docs don't count, nor does what is marked @internal or @visibleForTesting,
// nor whether a widget has a state.
//
// To rename something, keep the old name beside the new one, deprecated, until the next major version: a typedef for a class, a
// second parameter for a parameter. An intended break needs a major version: with that in the package's pubspec.yaml, the lines
// are printed and the check passes.
//
// --since compares a package with a commit of this repository instead, as while its last version isn't on pub.dev yet.
//
// The published versions are kept in build/public_api. Two analyses read all packages, one the published ones and one those here,
// so a type counts as wider or narrower by Dart's own rules.
import 'dart:convert';
import 'dart:io';

import 'package:analyzer/dart/analysis/analysis_context.dart';
import 'package:analyzer/dart/analysis/analysis_context_collection.dart';
import 'package:analyzer/dart/analysis/results.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/nullability_suffix.dart';
import 'package:analyzer/dart/element/type.dart';

final _root = Directory.current.uri;
final _work = _root.resolve('build/public_api/');

/// The packages of this repository, by name.
final _ours = {
  for (final folder in Directory.fromUri(
    _root.resolve('packages/'),
  ).listSync().whereType<Directory>())
    if (File('${folder.path}/pubspec.yaml').existsSync())
      folder.uri.pathSegments.lastWhere((s) => s.isNotEmpty): folder.uri,
};

typedef _Version = ({Uri folder, String number});

void main(List<String> arguments) async {
  final since = <String, String>{};
  final names = <String>[];
  for (var i = 0; i < arguments.length; i++) {
    if (arguments[i] == '--since' && i + 1 < arguments.length) {
      final [package, commit] = arguments[++i].split('=');
      since[package] = commit;
    } else {
      names.add(arguments[i]);
    }
  }
  final unknown = {...names, ...since.keys}.difference(_ours.keys.toSet());
  if (unknown.isNotEmpty) {
    stderr.writeln('public_api: no ${unknown.join(', ')} under packages/');
    exit(2);
  }
  if (names.isEmpty) names.addAll(_ours.keys.toList()..sort());

  final last = await _lastVersions(names, since);
  final then = await _Side.open('then', {
    for (final MapEntry(:key, :value) in last.entries) key: value.folder,
  });
  final now = await _Side.open('now', _ours);
  // GitHub shows such a line on the page of the run.
  final mark = Platform.environment.containsKey('GITHUB_ACTIONS')
      ? '::error::'
      : '';
  var broken = 0;
  var compared = 0;
  for (final package in names) {
    final before = last[package];
    if (before == null) {
      stdout.writeln('$package: not on pub.dev yet');
      continue;
    }
    final comparison = _Comparison(package, before.folder, then, now);
    await comparison.run();
    compared += comparison.count;
    final next = _numberIn(_ours[package]!);
    final major = _major(next) > _major(before.number);
    final allowed = major ? ' (allowed: $next is a major version)' : '';
    for (final line in comparison.finds) {
      stdout.writeln(
        '${major ? '' : mark}$package ${before.number}: $line$allowed',
      );
    }
    if (!major) broken += comparison.finds.length;
  }
  if (broken > 0) {
    stdout.writeln(
      '\n$broken ${broken == 1 ? 'place' : 'places'} that can break an app of the last version. Keep the old way beside the '
      'new one, or raise the major version (see the top of tool/public_api.dart).',
    );
    exit(1);
  }
  final keep = names.length == 1 ? 'package keeps' : 'packages keep';
  stdout.writeln(
    '${names.length} $keep the code of the apps on the last version: $compared names compared.',
  );
  exit(0);
}

String _numberIn(Uri package) => RegExp(r'^version: *(\S+)', multiLine: true)
    .firstMatch(
      File.fromUri(package.resolve('pubspec.yaml')).readAsStringSync(),
    )!
    .group(1)!;

int _major(String version) => int.parse(version.split('.').first);

/// The last versions of [names] and of the packages of this repository they need, unpacked, by name. A package that isn't on
/// pub.dev is left out.
Future<Map<String, _Version>> _lastVersions(
  List<String> names,
  Map<String, String> since,
) async {
  final client = HttpClient()..maxConnectionsPerHost = 8;
  final found = <String, _Version>{};
  final asked = <String>{};
  Future<void> fetch(String package) async {
    if (!asked.add(package)) return;
    final last = switch (since[package]) {
      final commit? => await _atCommit(package, commit),
      null => await _onPubDev(package, client),
    };
    if (last == null) return;
    found[package] = last;
    final pubspec = File.fromUri(last.folder.resolve('pubspec.yaml'));
    await Future.wait([
      for (final line in pubspec.readAsLinesSync())
        if (RegExp(r'^  (\w+):').firstMatch(line)?.group(1) case final name?)
          if (_ours.containsKey(name)) fetch(name),
    ]);
  }

  await Future.wait(names.map(fetch));
  client.close();
  return found;
}

Future<_Version?> _onPubDev(String package, HttpClient client) async {
  final host = Platform.environment['PUB_HOSTED_URL'] ?? 'https://pub.dev';
  final listing = await _get(client, Uri.parse('$host/api/packages/$package'));
  if (listing == null) return null;
  final all = jsonDecode(utf8.decode(listing)) as Map<String, Object?>;
  final latest = all['latest']! as Map<String, Object?>;
  final number = latest['version']! as String;
  final folder = _work.resolve('published/$package-$number/');
  if (!File.fromUri(folder.resolve('pubspec.yaml')).existsSync()) {
    final archive = await _get(
      client,
      Uri.parse(latest['archive_url']! as String),
    );
    if (archive == null) throw StateError('$package $number has no archive');
    await _unpack(archive, folder, compressed: true);
  }
  return (folder: folder, number: number);
}

Future<_Version> _atCommit(String package, String commit) async {
  final archive = await Process.run('git', [
    'archive',
    '$commit:packages/$package',
    'lib',
    'pubspec.yaml',
  ], stdoutEncoding: null);
  if (archive.exitCode != 0) throw StateError('${archive.stderr}');
  final folder = _work.resolve('published/$package-at-$commit/');
  await _unpack(archive.stdout as List<int>, folder, compressed: false);
  return (folder: folder, number: '${_numberIn(folder)} at $commit');
}

/// What [uri] answers, or null when there is no such thing.
Future<List<int>?> _get(HttpClient client, Uri uri) async {
  for (var tries = 1; ; tries++) {
    try {
      final response = await (await client.getUrl(uri)).close();
      final body = [for (final part in await response.toList()) ...part];
      if (response.statusCode == 200) return body;
      if (response.statusCode == 404) return null;
      throw HttpException('${response.statusCode}', uri: uri);
    } on IOException {
      if (tries == 4) rethrow;
      await Future<void>.delayed(Duration(seconds: 2 * tries));
    }
  }
}

/// Unpacks a package's libraries and pubspec from [archive] into [folder].
Future<void> _unpack(
  List<int> archive,
  Uri folder, {
  required bool compressed,
}) async {
  await Directory.fromUri(folder).create(recursive: true);
  final tar = await Process.start('tar', [
    compressed ? '-xzf' : '-xf',
    '-',
    '-C',
    folder.toFilePath(),
    'lib',
    'pubspec.yaml',
  ]);
  final told = tar.stderr.transform(utf8.decoder).join();
  tar.stdin.add(archive);
  await tar.stdin.close();
  if (await tar.exitCode != 0) throw StateError('tar: ${await told}');
}

/// All packages in one of their two states, read by one analysis.
class _Side {
  _Side._(this._context, this._asked);

  /// Opens [packages], the folders by name, on the Flutter and the other packages that the workspace resolved.
  static Future<_Side> open(String name, Map<String, Uri> packages) async {
    final folder = _work.resolve('$name/');
    final config = File.fromUri(
      _root.resolve('.dart_tool/package_config.json'),
    );
    final resolved =
        jsonDecode(config.readAsStringSync()) as Map<String, Object?>;
    final entries = [
      for (final entry
          in (resolved['packages']! as List).cast<Map<String, Object?>>())
        if (packages[entry['name']] case final own?)
          {...entry, 'rootUri': '$own'}
        else if (!_ours.containsKey(entry['name']))
          {
            ...entry,
            'rootUri': '${config.uri.resolve(entry['rootUri']! as String)}',
          },
    ];
    void put(String path, String text) =>
        File.fromUri(folder.resolve(path)).writeAsStringSync(text);
    await Directory.fromUri(folder.resolve('.dart_tool/'))
        .create(recursive: true);
    put(
      '.dart_tool/package_config.json',
      jsonEncode({'configVersion': 2, 'packages': entries}),
    );
    put('pubspec.yaml', 'name: $name\n');
    put('analysis_options.yaml', '');
    put('asked.dart', '');
    final asked = File.fromUri(folder.resolve('asked.dart'));
    final contexts = AnalysisContextCollection(
      includedPaths: [asked.path],
      sdkPath: File(Platform.resolvedExecutable).parent.parent.path,
    );
    return _Side._(contexts.contextFor(asked.path), asked);
  }

  final AnalysisContext _context;
  final File _asked;
  final _libraries = <Uri, Future<LibraryElement?>>{};

  Future<LibraryElement?> library(Uri uri) => _libraries[uri] ??= () async {
    final result = await _context.currentSession.getLibraryByUri('$uri');
    return result is LibraryElementResult ? result.element : null;
  }();

  /// [code] as a library.
  Future<LibraryElement> read(String code) async {
    _asked.writeAsStringSync(code);
    _context.changeFile(_asked.path);
    await _context.applyPendingFileChanges();
    _libraries.clear();
    return (await library(_asked.uri))!;
  }
}

/// Names for the type parameters of a class and a member, the same ones on both sides.
class _Letters {
  final _names = <TypeParameterElement, String>{};

  void add(List<TypeParameterElement> parameters) {
    for (final parameter in parameters) {
      _names.putIfAbsent(parameter.baseElement, () => 'T${_names.length}');
    }
  }

  String operator [](TypeParameterElement parameter) =>
      _names[parameter.baseElement] ?? parameter.name!;

  List<TypeParameterElement> get parameters => [..._names.keys];
}

typedef _Pair = (_Letters then, _Letters now);

/// Two types that aren't the same, and what to do when Dart doesn't take the one for the other.
typedef _Question = ({
  DartType then,
  DartType now,
  _Pair letters,
  bool wider,
  bool narrower,
  void Function() unless,
});

/// Writes types as code; [name] writes a class.
class _Writer {
  _Writer(this.letters, this.name);

  final _Letters letters;
  final String Function(Element) name;

  String type(DartType type) {
    final code = switch (type) {
      TypeParameterType(:final element) => letters[element],
      RecordType(:final positionalFields, :final namedFields) => [
        '(',
        for (final field in positionalFields) '${this.type(field.type)}, ',
        if (namedFields.isNotEmpty)
          _braces([
            for (final f in namedFields) '${this.type(f.type)} ${f.name}',
          ]),
        ')',
      ].join(),
      FunctionType() => _function(type),
      InterfaceType(:final element, :final typeArguments) =>
        typeArguments.isEmpty
            ? name(element)
            : '${name(element)}<${typeArguments.map(this.type).join(', ')}>',
      DynamicType() => 'dynamic',
      VoidType() => 'void',
      NeverType() => 'Never',
      _ => 'invalid',
    };
    return type.nullabilitySuffix == NullabilitySuffix.question
        ? '$code?'
        : code;
  }

  String _braces(List<String> parts) => '{${(parts..sort()).join(', ')}}';

  String _function(FunctionType function) {
    letters.add(function.typeParameters);
    final all = function.formalParameters;
    final optional = [
      for (final p in all)
        if (p.isOptionalPositional) type(p.type),
    ];
    final named = [
      for (final p in all)
        if (p.isNamed)
          '${p.isRequiredNamed ? 'required ' : ''}${type(p.type)} ${p.name}',
    ];
    final given = [
      for (final p in all)
        if (p.isRequiredPositional) type(p.type),
      if (optional.isNotEmpty) '[${optional.join(', ')}]',
      if (named.isNotEmpty) _braces(named),
    ];
    return '${type(function.returnType)} '
        'Function${parameters(function.typeParameters)}(${given.join(', ')})';
  }

  String parameters(List<TypeParameterElement> all) => all.isEmpty
      ? ''
      : '<${[for (final p in all)
          if (p.bound case final bound?) '${letters[p]} extends ${type(bound)}' else letters[p]].join(', ')}>';
}

/// The package a library is in, or null for one of Dart's.
String? _packageOf(Element element) => switch (element.library?.uri) {
  Uri(scheme: 'package', :final pathSegments) => pathSegments.first,
  _ => null,
};

bool _isOurs(Element element) => _ours.containsKey(_packageOf(element));

bool _isPrivate(Element element) => element.name?.startsWith('_') ?? true;

/// Whether apps are told to leave [element] alone.
bool _isKept(Element element) {
  bool marked(Metadata metadata) =>
      metadata.hasInternal || metadata.hasVisibleForTesting;
  return marked(element.metadata) ||
      element is PropertyAccessorElement && marked(element.variable.metadata);
}

/// How a widget is built is its own matter.
const _built = {'StatelessWidget', 'StatefulWidget', 'build', 'createState'};

String _kind(Element element) => switch (element) {
  EnumElement() => 'an enum',
  MixinElement() => 'a mixin',
  ExtensionTypeElement() => 'an extension type',
  ClassElement() => 'a class',
  ExtensionElement() => 'an extension',
  TypeAliasElement() => 'a typedef',
  PropertyAccessorElement() => 'a value',
  MethodElement() => 'a method',
  _ => 'a function',
};

bool _isMixable(InterfaceElement element) => switch (element) {
  MixinElement() => true,
  ClassElement(:final isMixinClass) => isMixinClass,
  _ => false,
};

bool _isImplementable(InterfaceElement element) => switch (element) {
  MixinElement(:final isImplementableOutside) => isImplementableOutside,
  ClassElement(:final isImplementableOutside) => isImplementableOutside,
  _ => false,
};

String _told(DartType type) => type.getDisplayString();

/// What one package gives its apps, in its last version and here.
class _Comparison {
  _Comparison(this.package, this._folder, this._then, this._now);

  final String package;

  /// The last version's.
  final Uri _folder;
  final _Side _then;
  final _Side _now;

  /// A line for each place that can break an app.
  final finds = <String>{};

  /// How many names the last version has.
  int get count => _exported.length;

  final _questions = <_Question>[];
  final _compared = <(Element, Element)>{};

  /// The last version's names, and those here.
  final _exported = <Element>{};
  final _names = <String, Element>{};

  Future<void> run() async {
    final lib = Directory.fromUri(_folder.resolve('lib/'));
    final libraries = [
      for (final file in lib.listSync(recursive: true).whereType<File>())
        if (file.path.substring(lib.path.length) case final path
            when path.endsWith('.dart') && !path.startsWith('src/'))
          path,
    ]..sort();
    final kept = <(Element, Element)>[];
    final gone = <String, List<String>>{};
    for (final path in libraries) {
      final uri = Uri.parse('package:$package/$path');
      final then = await _then.library(uri);
      // A part of another library.
      if (then == null || then.uri != uri) continue;
      final here = File.fromUri(_ours[package]!.resolve('lib/$path'));
      final now = here.existsSync() ? await _now.library(uri) : null;
      if (now == null) {
        finds.add('the library $path is gone');
        continue;
      }
      final names = now.exportNamespace.definedNames2;
      _names.addAll(names);
      final before = then.exportNamespace.definedNames2;
      for (final MapEntry(key: name, value: element) in before.entries) {
        _exported.add(element.baseElement);
        if (_isKept(element)) continue;
        if (names[name] case final other?) {
          kept.add((element, other));
        } else {
          (gone[name] ??= []).add(path);
        }
      }
    }
    if (count == 0) throw StateError('no names in $_folder');
    for (final MapEntry(key: name, value: paths) in gone.entries) {
      final from = paths.join(' and ');
      if (!name.endsWith('=')) {
        finds.add('$name is gone from $from');
      } else if (name.substring(0, name.length - 1) case final value
          when !gone.containsKey(value)) {
        finds.add('$value can\'t be set any more');
      }
    }
    for (final (then, now) in kept) {
      // What another package has made of its own name counts there.
      final home = _packageOf(then);
      if (home != package && home == _packageOf(now)) continue;
      _compare(then, now, then.name!);
    }
    await _answer();
  }

  /// Notes that [place], which is at [element] here, can break an app.
  void _find(String place, String what, Element element) {
    final fragment = element.firstFragment;
    final file = fragment.libraryFragment;
    final root = _root.toFilePath();
    final path = file?.source.fullName ?? '';
    final line = file?.lineInfo
        .getLocation(fragment.nameOffset ?? fragment.offset)
        .lineNumber;
    finds.add(
      path.startsWith(root)
          ? '$place $what (${path.substring(root.length)}:$line)'
          : '$place $what',
    );
  }

  void _compare(Element then, Element now, String place) {
    if (!_compared.add((then.baseElement, now.baseElement))) return;
    switch ((then, now)) {
      // An old name that stands for the new one.
      case (
        InterfaceElement(),
        TypeAliasElement(aliasedType: InterfaceType(:final element)),
      ):
        _compare(then, element, place);
      case (final TypeAliasElement then, final TypeAliasElement now):
        final letters = _lettersOf(then, now, place, now);
        if (letters == null) return;
        _ask(
          then.aliasedType,
          now.aliasedType,
          letters,
          () => _find(
            place,
            'is ${_told(now.aliasedType)} now, before ${_told(then.aliasedType)}',
            now,
          ),
          wider: true,
          narrower: true,
        );
      case (final InterfaceElement then, final InterfaceElement now)
          when then.kind == now.kind || then is MixinElement && _isMixable(now):
        _interfaces(then, now, place);
      case (final ExtensionElement then, final ExtensionElement now):
        final letters = _lettersOf(then, now, place, now);
        if (letters == null) return;
        _ask(
          then.extendedType,
          now.extendedType,
          letters,
          () => _find(
            place,
            'is on ${_told(now.extendedType)} now, before on ${_told(then.extendedType)}',
            now,
          ),
          narrower: true,
        );
        for (final member in _declared(then)) {
          _member(then, now, member, _like(member, now), place);
        }
      case (final ExecutableElement then, final ExecutableElement now)
          when then.kind == now.kind:
        _constant(then, now, place);
        _executables(then, now, place);
      default:
        _find(place, 'was ${_kind(then)} and is ${_kind(now)} now', now);
    }
  }

  List<ExecutableElement> _declared(InstanceElement element) => [
    ...element.getters,
    ...element.setters,
    ...element.methods,
  ];

  /// What [element] declares under the name of [member].
  ExecutableElement? _like(ExecutableElement member, InstanceElement element) =>
      _declared(element)
          .where(
            (other) =>
                other.lookupName == member.lookupName &&
                other.isStatic == member.isStatic,
          )
          .firstOrNull;

  void _member(
    InstanceElement then,
    InstanceElement now,
    ExecutableElement member,
    ExecutableElement? other,
    String place,
  ) {
    if (_isPrivate(member) || _isKept(member)) return;
    if (_built.contains(member.name)) return;
    final owner = member.enclosingElement!.baseElement;
    final at =
        '${_exported.contains(owner) ? owner.name : place}.${member.name}';
    if (other == null) {
      if (member is! SetterElement) {
        _find(at, 'is gone', now);
      } else if (then.getters.every((g) => g.name != member.name) ||
          now.getters.any((g) => g.name == member.name)) {
        _find(at, 'can\'t be set any more', now);
      }
      return;
    }
    if (!_compared.add((member.baseElement, other.baseElement))) return;
    if (member.kind != other.kind) {
      _find(at, 'was ${_kind(member)} and is ${_kind(other)} now', other);
      return;
    }
    _constant(member, other, at);
    _executables(member, other, at, around: (then, now));
  }

  void _constant(ExecutableElement then, ExecutableElement now, String place) {
    if (then is GetterElement &&
        now is GetterElement &&
        then.variable.isConst &&
        !now.variable.isConst) {
      _find(place, 'is no constant any more', now);
    }
  }

  void _interfaces(InterfaceElement then, InterfaceElement now, String place) {
    final letters = _lettersOf(then, now, place, now);
    if (letters == null) return;
    final makers = [
      if (then is! EnumElement)
        for (final maker in then.constructors)
          if (!_isPrivate(maker) && !_isKept(maker)) maker,
    ];
    final built = then is! ClassElement || then.isConstructable;
    final extended =
        then is ClassElement &&
        then.isExtendableOutside &&
        makers.any((maker) => !maker.isFactory);
    final implemented = _isImplementable(then);
    if (then is ClassElement && now is ClassElement) {
      if (built && makers.isNotEmpty && !now.isConstructable) {
        _find(place, 'is abstract now', now);
      }
      if (extended && !now.isExtendableOutside) {
        _find(place, 'can\'t be extended any more', now);
      }
      if (then.isAbstract && now.isAbstract && (extended || implemented)) {
        final before = {
          for (final member in then.interfaceMembers.values)
            if (member.isAbstract) member.lookupName,
        };
        for (final member in now.interfaceMembers.values) {
          if (!member.isAbstract || _isPrivate(member)) continue;
          if (before.contains(member.lookupName)) continue;
          _find(place, 'asks its subclasses for ${member.name}', member);
        }
      }
    }
    if (_isMixable(then) && !_isMixable(now)) {
      _find(place, 'can\'t be mixed in any more', now);
    }
    if (implemented && !_isImplementable(now)) {
      _find(place, 'can\'t be implemented any more', now);
    }

    for (final maker in makers) {
      // Nobody could call it.
      if (!built && !extended && !maker.isFactory) continue;
      final name = maker.name == 'new' ? '$place()' : '$place.${maker.name}()';
      final other = now.constructors
          .where((other) => other.name == maker.name)
          .firstOrNull;
      if (other == null) {
        _find(name, 'is gone', now);
        continue;
      }
      if (maker.isConst && !other.isConst) {
        _find(name, 'is not const any more', other);
      }
      if (extended && !maker.isFactory && other.isFactory) {
        _find(name, 'can\'t be called by a subclass any more', other);
      }
      _executables(maker, other, name, around: (then, now));
    }

    for (final member in _declared(then)) {
      if (member.isStatic) {
        _member(then, now, member, _like(member, now), place);
      }
    }
    final members = {
      for (final member in now.interfaceMembers.values)
        member.lookupName: member,
    };
    for (final member in then.interfaceMembers.values) {
      if (_isOurs(member)) {
        _member(then, now, member, members[member.lookupName], place);
      }
    }

    String name(Element element) => element.name!;
    final (before, after) = letters;
    final types = {
      for (final type in now.allSupertypes) _Writer(after, name).type(type),
    };
    for (final type in then.allSupertypes) {
      final element = type.element.baseElement;
      if (_isPrivate(element) || _built.contains(element.name)) continue;
      if (_isOurs(element) && !_exported.contains(element)) continue;
      if (types.contains(_Writer(before, name).type(type))) continue;
      _ask(
        type,
        now.thisType,
        letters,
        () => _find(place, 'is no ${_told(type)} any more', now),
        wider: true,
      );
    }
  }

  /// The letters for the type parameters of [then] and [now] and of the classes [around] them, unless the two take different
  /// ones.
  _Pair? _lettersOf(
    TypeParameterizedElement then,
    TypeParameterizedElement now,
    String place,
    Element at, {
    (TypeParameterizedElement, TypeParameterizedElement)? around,
  }) {
    final before = then.typeParameters;
    final after = now.typeParameters;
    if (before.length != after.length) {
      _find(
        place,
        'takes ${after.length} type arguments now, before ${before.length}',
        at,
      );
      return null;
    }
    final letters = (_Letters(), _Letters());
    if (around case (final then, final now)) {
      letters.$1.add(then.typeParameters);
      letters.$2.add(now.typeParameters);
    }
    letters.$1.add(before);
    letters.$2.add(after);
    for (final (i, parameter) in after.indexed) {
      final bound = parameter.bound;
      if (bound == null) continue;
      void narrower() =>
          _find(place, 'takes only ${_told(bound)} as a type argument now', at);
      if (before[i].bound case final old?) {
        _ask(old, bound, letters, narrower, narrower: true);
      } else {
        narrower();
      }
    }
    return letters;
  }

  /// Compares what [then] and [now] take and give.
  void _executables(
    ExecutableElement then,
    ExecutableElement now,
    String place, {
    (TypeParameterizedElement, TypeParameterizedElement)? around,
  }) {
    final letters = _lettersOf(then, now, place, now, around: around);
    if (letters == null) return;
    void takes(FormalParameterElement before, FormalParameterElement after) {
      if (before.isOptional && after.isRequired) {
        _find(place, 'needs ${after.name} now', now);
      }
      final what = then is SetterElement ? '' : ' as ${after.name}';
      _ask(
        before.type,
        after.type,
        letters,
        () => _find(
          place,
          'takes ${_told(after.type)}$what now, before ${_told(before.type)}',
          now,
        ),
        narrower: true,
      );
    }

    final named = {
      for (final parameter in now.formalParameters)
        if (parameter.isNamed) parameter.name: parameter,
    };
    final placed = [
      for (final parameter in now.formalParameters)
        if (parameter.isPositional) parameter,
    ];
    for (final parameter in then.formalParameters) {
      final other = parameter.isNamed
          ? named.remove(parameter.name)
          : placed.isEmpty
          ? null
          : placed.removeAt(0);
      if (other == null) {
        _find(place, 'takes no ${parameter.name} any more', now);
      } else {
        takes(parameter, other);
      }
    }
    for (final parameter in [...placed, ...named.values]) {
      if (parameter.isRequired) {
        _find(place, 'needs ${parameter.name} now', now);
      }
    }
    if (then is ConstructorElement || then is SetterElement) return;
    _ask(
      then.returnType,
      now.returnType,
      letters,
      () => _find(
        place,
        'gives ${_told(now.returnType)} now, before ${_told(then.returnType)}',
        now,
      ),
      wider: true,
    );
  }

  /// Has [unless] called when [now] is another type than [then] and is [wider] or [narrower].
  void _ask(
    DartType then,
    DartType now,
    _Pair letters,
    void Function() unless, {
    bool wider = false,
    bool narrower = false,
  }) {
    final (before, after) = letters;
    String name(Element element) => '${_packageOf(element)} ${element.name}';
    if (_Writer(before, name).type(then) == _Writer(after, name).type(now)) {
      return;
    }
    _questions.add((
      then: then,
      now: now,
      letters: letters,
      wider: wider,
      narrower: narrower,
      unless: unless,
    ));
  }

  /// Puts all questions into one library on the packages here, where Dart knows both types.
  Future<void> _answer() async {
    if (_questions.isEmpty) return;
    String code(String Function(Element) name) {
      final code = StringBuffer();
      for (final (i, question) in _questions.indexed) {
        final (before, after) = question.letters;
        final now = _Writer(after, name);
        final types = (
          _Writer(before, name).type(question.then),
          now.type(question.now),
        );
        code.writeln(
          'abstract class Q$i${now.parameters(after.parameters)} { '
          '${types.$1} get then; ${types.$2} get now; }',
        );
      }
      return '$code';
    }

    // Once to see which classes there are, and once to name them.
    final classes = <Element>{};
    code((element) {
      classes.add(element);
      return '';
    });
    final prefixes = <Uri, String>{};
    final names = <Element, String>{};
    for (final element in classes) {
      final name = element.name!;
      var home = element.library!.uri;
      // One that has moved is found by its name.
      if ((await _now.library(home))?.exportNamespace.get2(name) == null) {
        home = _names[name]?.library?.uri ?? home;
      }
      names[element] = '${prefixes[home] ??= 'p${prefixes.length}'}.$name';
    }
    final imports = [
      'import \'dart:core\';\n',
      for (final MapEntry(:key, :value) in prefixes.entries)
        'import \'$key\' as $value;\n',
    ].join();
    final library = await _now.read('$imports${code((e) => names[e]!)}');
    final system = library.typeSystem;
    for (final (i, question) in _questions.indexed) {
      final asked = library.getClass('Q$i')!;
      final then = asked.getGetter('then')!.returnType;
      final now = asked.getGetter('now')!.returnType;
      if (_isUnknown(then) ||
          _isUnknown(now) ||
          question.wider && !system.isSubtypeOf(now, then) ||
          question.narrower && !system.isSubtypeOf(then, now)) {
        question.unless();
      }
    }
  }

  /// Whether a class in [type] is gone.
  bool _isUnknown(DartType type) => switch (type) {
    InvalidType() => true,
    InterfaceType(:final typeArguments) => typeArguments.any(_isUnknown),
    FunctionType(:final returnType, :final formalParameters) =>
      _isUnknown(returnType) || formalParameters.any((p) => _isUnknown(p.type)),
    RecordType(:final positionalFields, :final namedFields) => [
      ...positionalFields,
      ...namedFields,
    ].any((field) => _isUnknown(field.type)),
    _ => false,
  };
}

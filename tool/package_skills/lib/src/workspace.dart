import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

/// This repository: where its packages, its documentation's components and the
/// skills' own files stand.
class Workspace {
  /// The repository at [root].
  const Workspace(this.root);

  /// The repository round the working directory.
  factory Workspace.find([String? from]) {
    var dir = p.absolute(from ?? Directory.current.path);
    while (!File(p.join(dir, 'site', 'looks.json')).existsSync()) {
      final parent = p.dirname(dir);
      if (parent == dir) {
        throw StateError('Run this inside the repository: no site/looks.json');
      }
      dir = parent;
    }
    return Workspace(p.canonicalize(dir));
  }

  /// The repository's folder.
  final String root;

  /// This tool's folder.
  String get tool => p.join(root, 'tool', 'package_skills');

  /// The documentation's components, a folder each.
  Directory get components =>
      Directory(p.join(root, 'site', 'examples', 'lib', 'components'));

  /// What site/looks.json says of [look].
  Map<String, Object?> look(String look) {
    final file = File(p.join(root, 'site', 'looks.json'));
    final looks = jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
    final entry = looks[look];
    if (entry == null) throw StateError('site/looks.json has no "$look"');
    return entry as Map<String, Object?>;
  }

  /// The looks that have a page of rules in tool/package_skills/looks.
  List<String> get written => [
    for (final file in Directory(p.join(tool, 'looks')).listSync())
      if (p.extension(file.path) == '.md')
        p.basenameWithoutExtension(file.path),
  ]..sort();

  /// The Dart SDK of the Flutter this workspace was resolved with.
  String get dartSdk {
    final config = File(p.join(root, '.dart_tool', 'package_config.json'));
    if (!config.existsSync()) {
      throw StateError('Run flutter pub get in $root first');
    }
    final json = jsonDecode(config.readAsStringSync()) as Map<String, Object?>;
    final flutter = (json['packages']! as List<Object?>)
        .cast<Map<String, Object?>>()
        .firstWhere((package) => package['name'] == 'flutter');
    final folder = p.fromUri(
      p
          .toUri('${p.join(root, '.dart_tool')}/')
          .resolve(flutter['rootUri']! as String),
    );
    return p.normalize(p.join(folder, '..', '..', 'bin', 'cache', 'dart-sdk'));
  }
}

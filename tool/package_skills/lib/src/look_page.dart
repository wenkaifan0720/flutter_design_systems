import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

import 'workspace.dart';

/// One look's own page in tool/package_skills/looks: all that is written by
/// hand for its skill.
class LookPage {
  LookPage._(this.look, this._head, this.sections, this.json);

  /// Reads [look]'s page.
  factory LookPage.read(Workspace workspace, String look) {
    final file = File(p.join(workspace.tool, 'looks', '$look.md'));
    final text = file.readAsStringSync();
    final parts = RegExp(
      r'^---\n(.*?)\n---\n(.*)$',
      dotAll: true,
    ).firstMatch(text);
    if (parts == null) throw FormatException('$look.md has no front matter');
    return LookPage._(
      look,
      loadYaml(parts[1]!) as YamlMap,
      split(parts[2]!, '## '),
      workspace.look(look),
    );
  }

  /// The look's name in site/looks.json.
  final String look;

  final YamlMap _head;

  /// The page's sections by title.
  final Map<String, String> sections;

  /// The look in site/looks.json.
  final Map<String, Object?> json;

  /// The package.
  String get package => json['package']! as String;

  /// The look's name as people write it.
  String get name => json['name']! as String;

  /// The function that loads the look's fonts for a test.
  String get fontLoader =>
      _head['fontLoader'] as String? ?? json['fontLoader']! as String;

  /// The theme's class.
  String get theme => _head['theme'] as String? ?? json['theme']! as String;

  /// What the look's own names begin with.
  String get prefix =>
      _head['prefix'] as String? ?? theme.replaceFirst('ThemeData', '');

  /// The app's class.
  String get app => _head['app'] as String? ?? '${prefix}App';

  /// What the skill is about, the last part of its name.
  String get topic => _head['topic'] as String;

  /// When an agent should take the skill up.
  String get description => (_head['description'] as String).trim();

  /// The skill's name. The format allows small letters, digits and hyphens.
  String get skill => '${package.replaceAll('_', '-')}-$topic';

  /// What the text names from another package, as in an import.
  List<String> get imports => [
    for (final line in (_head['imports'] as YamlList?) ?? YamlList())
      line as String,
  ];

  /// The classes whose names are listed whole (icons, colours, distances),
  /// each with how code reaches it.
  Map<String, String> get lists => {
    for (final MapEntry(:key, :value)
        in ((_head['lists'] as YamlMap?) ?? YamlMap()).entries)
      key as String: value as String,
  };

  /// The section titled [title], or nothing.
  String section(String title) => sections[title]?.trim() ?? '';
}

/// The parts of [text] under each heading that begins with [mark].
Map<String, String> split(String text, String mark) {
  final sections = <String, StringBuffer>{};
  StringBuffer? open;
  for (final line in text.split('\n')) {
    if (line.startsWith(mark)) {
      open = sections[line.substring(mark.length).trim()] = StringBuffer();
    } else {
      open?.writeln(line);
    }
  }
  return {
    for (final MapEntry(:key, :value) in sections.entries)
      key: value.toString().trim(),
  };
}

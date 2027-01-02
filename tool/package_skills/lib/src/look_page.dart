import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

import 'workspace.dart';

/// One look's own pages in tool/package_skills, looks/, drawing/, component/ and
/// form/: all that is written by hand for its skill.
class LookPage {
  LookPage._(
    this.look,
    this._head,
    this.sections,
    this.drawing,
    this.component,
    this.form,
    this.own,
    this._looks,
  );

  /// Reads [look]'s pages.
  factory LookPage.read(Workspace workspace, String look) {
    final file = File(p.join(workspace.tool, 'looks', '$look.md'));
    final text = file.readAsStringSync();
    final parts = RegExp(
      r'^---\n(.*?)\n---\n(.*)$',
      dotAll: true,
    ).firstMatch(text);
    if (parts == null) throw FormatException('$look.md has no front matter');
    final drawing = File(p.join(workspace.tool, 'drawing', '$look.md'));
    Map<String, String> own(String folder) {
      final page = File(p.join(workspace.tool, folder, '$look.md'));
      return page.existsSync() ? split(page.readAsStringSync(), '## ') : {};
    }

    return LookPage._(
      look,
      loadYaml(parts[1]!) as YamlMap,
      split(parts[2]!, '## '),
      split(drawing.readAsStringSync(), '## '),
      own('component'),
      own('form'),
      OwnComponent.read(workspace, look),
      workspace.looks(look),
    );
  }

  /// The look's name in site/looks.json.
  final String look;

  final YamlMap _head;

  /// The page's sections by title.
  final Map<String, String> sections;

  /// The sections of the look's page on drawing a widget of one's own.
  final Map<String, String> drawing;

  /// The sections of the look's page on a component of one's own; none where
  /// that page isn't written yet.
  final Map<String, String> component;

  /// The sections of the look's page on a form; none where that page isn't
  /// written yet.
  final Map<String, String> form;

  /// What the documentation says on a component of one's own, or null where
  /// the look's page there doesn't.
  final OwnComponent? own;

  /// Every look in site/looks.json.
  final Map<String, Map<String, Object?>> _looks;

  /// The look in site/looks.json.
  Map<String, Object?> get json => _looks[look]!;

  /// The package.
  String get package => json['package']! as String;

  /// The look's name as people write it.
  String get name => named('{$look}');

  /// [text] with a look's name in place of its id in braces, as the
  /// documentation writes it: the name the published package knows ("names" in
  /// the page's head), or that of site/looks.json.
  String named(String text) => text.replaceAllMapped(
    RegExp(r'\{([a-z0-9_]+)\}'),
    (match) =>
        (_head['names'] as YamlMap?)?[match[1]] as String? ??
        _looks[match[1]]?['name'] as String? ??
        match[0]!,
  );

  /// The function that loads the look's fonts for a test.
  String get fontLoader =>
      _head['fontLoader'] as String? ?? json['fontLoader']! as String;

  /// Whether the look writes in the device's own typeface. A test has none, so
  /// the screens' test loads one.
  bool get systemTypeface => _head['systemTypeface'] as bool? ?? false;

  /// How wide a page's content stands on a wide window, and where.
  String get width =>
      _head['width'] as String? ??
      'On a wide window the content is at most 1200 wide and stands in the '
          'middle, a form at most 760.';

  /// Over what the mouse shows a hand.
  String get hand =>
      _head['hand'] as String? ??
      'A mouse shows it over everything that can be pressed. The parts do so '
          'by themselves, and so does a press\n  area of the package. Where you '
          'catch a tap yourself, set `SystemMouseCursors.click`.';

  /// Whether the package brings Flutter's widgets with it, as most do. Code on
  /// one that doesn't imports them itself.
  bool get exportsWidgets => _head['exportsWidgets'] as bool? ?? true;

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

  /// What the example that changes a text needs: the class of the package's
  /// texts, the one that an app extends, and a text with other words. The head
  /// names them where the package has texts of its own; the others show ui_core's.
  /// Null where the head says `texts: false`.
  Map<String, String>? get texts => switch (_head['texts']) {
    false => null,
    final own => {
      'textsClass': 'RawWidgetsLocalizations',
      'textsExtended': 'DefaultRawWidgetsLocalizations',
      'textsChange': 'searchFieldLabel',
      'textsTo': 'Find',
      if (own case final YamlMap own) ...{
        'textsClass': own['class'] as String,
        'textsExtended': own['extended'] as String? ?? own['class'] as String,
        'textsChange': own['change'] as String,
        'textsTo': own['to'] as String,
      },
    },
  };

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

/// What a look's page on the documentation site, site/look_pages/, says on a
/// component of one's own: with which press area and on which surface one is
/// made, what else moves, and one whole.
class OwnComponent {
  /// The [text] with its example.
  const OwnComponent(this.text);

  /// Reads the section in [look]'s page.
  static OwnComponent? read(Workspace workspace, String look) {
    final page = File(p.join(workspace.root, 'site', 'look_pages', '$look.md'));
    return switch (split(
      page.readAsStringSync(),
      '## ',
    )['Make a component of your own']) {
      final text? => OwnComponent(text),
      null => null,
    };
  }

  /// The whole section.
  final String text;

  /// What it is made with, in two or three sentences.
  String get lead => text.split('\n\n').first;

  /// The code of the example.
  String get code =>
      RegExp(r'```dart\n(.*?)\n```', dotAll: true).firstMatch(text)![1]!;

  /// The classes and functions that the [lead] names.
  List<String> get names => [
    for (final match in RegExp(r'`(\w+)`').allMatches(lead)) match[1]!,
  ];

  /// How code reaches the look's motion, or null where the [lead] names none.
  String? get motion =>
      RegExp(r'`(theme\.motion|[A-Z]\w*Motion(?:\.of\(context\))?)`')
          .firstMatch(lead)?[1];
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

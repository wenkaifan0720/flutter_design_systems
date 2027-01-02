// Keeps the packages' READMEs in one short form, and what stands in more than one place the same.
//
//   dart tool/readmes.dart [--write] [<package directory>...]
//
// Without a directory it checks every design system of site/looks.json, ui_core and ui_core_test. A README has what a
// reader wants before they install the package: what it is, pictures, a first app and the components. Everything else is
// on the design system's page on the documentation site, site/look_pages/<design system>.md, and for the last two in
// their doc/. Checked are the sections, their names and their order, at most _mostWords words, code, pictures and
// tables left out, and for a design system:
//
//   - the opening: the pubspec's description, then the first paragraph of the design system's page;
//   - the first app: "Books", with one row and a button that shows a toast, in at most _mostLines lines, and no
//     import but the package and Flutter's widgets, which Liquid Glass doesn't bring;
//   - the table of components: those of the documentation site, by its groups and its names, with _notes behind some,
//     without those the design system's page there says it doesn't have (a "gap" in the api.json);
//   - the description in the repository's own README.
//
// With --write the opening, the table and the description are written. The row of Stint's pages is written with its
// pictures, by site/tool/package_pictures.mjs. Run it from the repository's root. It exits 1 and lists what is wrong.
import 'dart:convert';
import 'dart:io';

typedef Json = Map<String, dynamic>;

const _sections = [
  'Install',
  'A first app',
  'Components',
  'Documentation',
  'Licence',
];

/// The sections of the two packages that are no design systems.
const _others = {
  'ui_core': [
    'Install',
    'A first widget',
    'Widgets',
    'Documentation',
    'Licence',
  ],
  'ui_core_test': [
    'Install',
    'A first test',
    'Checks',
    'Documentation',
    'Licence',
  ],
};

/// What a component is, where its name alone doesn't say it. The table has it in brackets behind the name.
const _notes = {
  'arriving text': 'as it streams in',
  'docked panels': 'arranged by dragging, as in an editor',
  'followed list': 'stays at its end',
  'schedule': 'events by days and hours',
  'swap': 'one for another',
  'text editor': 'with flutter_quill',
  'wizard': 'a form in steps',
  'work mark': "a task's state",
};

const _mostWords = 280;

/// How long a first app may be. One UI's, with slivers and buttons at the bottom, has the most.
const _mostLines = 27;

/// The sentence a pubspec's description ends with where a company's design is followed. A README says it in full.
final _rights = RegExp(
  r' (Independent, not affiliated|Not affiliated|Not made by or connected) with [^.]*\.',
);

final _opening = RegExp(r'^(# \w+\n\n)(.*?)(?=\n\n(<p>|\[))', dotAll: true);
final _table = RegExp(
  r'^\| Group \| Components \|\n(\|.*\n)+',
  multiLine: true,
);

Json _json(String path) => jsonDecode(File(path).readAsStringSync()) as Json;

/// [text] in lines of at most 120 characters, as the READMEs have them.
String _lines(String text) {
  final lines = <String>[];
  for (final word in text.split(RegExp(r'\s+'))) {
    if (lines.isEmpty || lines.last.length + word.length >= 120) {
      lines.add(word);
    } else {
      lines.last += ' $word';
    }
  }
  return lines.join('\n');
}

/// Whether the documentation says that [look] doesn't have the component of the directory [component].
bool _lacks(String look, String component) {
  final api = File('$component/$look/api.json');
  return api.existsSync() && _json(api.path)['gap'] != null;
}

/// The components the design system [look] has on the documentation site, under their groups and in the site's order.
String _components(String look) {
  const at = 'site/examples/lib/components';
  final all =
      [
        for (final d in Directory(at).listSync().whereType<Directory>())
          if (File('${d.path}/component.json').existsSync() &&
              !_lacks(look, d.path))
            (
              about: _json('${d.path}/component.json'),
              name: File('${d.path}/content.md')
                  .readAsLinesSync()
                  .first
                  .substring(2),
            ),
      ]..sort(
        (a, b) => (a.about['order'] as num).compareTo(b.about['order'] as num),
      );
  final groups = <String, List<String>>{};
  for (final (:about, :name) in all) {
    final plain = name.toLowerCase(), note = _notes[plain];
    (groups[about['group'] as String] ??= []).add(
      note == null ? plain : '$plain ($note)',
    );
  }
  return [
    '| Group | Components |',
    '|---|---|',
    for (final MapEntry(key: group, value: names) in groups.entries)
      '| $group | ${names.join(', ')} |',
    '',
  ].join('\n');
}

int _wordsIn(String readme) => readme
    .replaceAll(RegExp(r'^`{3}.*?^`{3}', multiLine: true, dotAll: true), '')
    .replaceAll(RegExp(r'^\|.*$', multiLine: true), '')
    .replaceAll(RegExp('<[^>]*>', dotAll: true), '')
    .replaceAll(RegExp(r'\]\([^)]*\)'), ']')
    .split(RegExp(r'\s+'))
    .where((word) => word.contains(RegExp('[A-Za-z0-9]')))
    .length;

/// What is wrong with the form of [text]: its sections, which are [expected], and its length.
List<String> _form(String text, List<String> expected) {
  final prose = text.replaceAll(
    RegExp(r'^`{3}.*?^`{3}', multiLine: true, dotAll: true),
    '',
  );
  final sections = [
    for (final m in RegExp(r'^#{2,} (.*)$', multiLine: true).allMatches(prose))
      m[1]!,
  ].join(', ');
  final words = _wordsIn(text);
  return [
    if (sections != expected.join(', '))
      'its sections are $sections, not ${expected.join(', ')}',
    if (words > _mostWords) 'it has $words words, over $_mostWords',
  ];
}

void main(List<String> args) {
  final write = args.contains('--write');
  final given = {
    for (final a in args)
      if (!a.startsWith('--')) a.split('/').lastWhere((p) => p.isNotEmpty),
  };
  final looks = {
    for (final MapEntry(key: id, value: look) in _json(
      'site/looks.json',
    ).entries)
      if ((look as Json)['reference'] == null) id: look['package'] as String,
  };
  final root = File('README.md');
  var table = root.readAsStringSync();
  final wrong = <String>[];
  var count = 0;
  for (final MapEntry(key: id, value: package) in looks.entries) {
    if (given.isNotEmpty && !given.contains(package)) continue;
    count++;
    void say(String what) => wrong.add('packages/$package/README.md: $what');
    final components = _components(id);
    final file = File('packages/$package/README.md');
    final page = File('site/look_pages/$id.md');
    if (!page.existsSync()) {
      say('its page site/look_pages/$id.md is missing');
      continue;
    }
    final description =
        RegExp(r'^description: >-\n((?:  .*\n)+)', multiLine: true)
            .firstMatch(
              File('packages/$package/pubspec.yaml').readAsStringSync(),
            )![1]!
            .trim()
            .replaceAll(RegExp(r'\s+'), ' ');
    final about = page.readAsStringSync().trimLeft().split('\n\n').first;
    final opening = _lines('${description.replaceFirst(_rights, '')} $about');
    final row = RegExp(
      '(\\| \\[`$package`\\]\\(packages/$package\\) \\| )(.*?)( \\[Docs\\])',
    );

    var text = file.readAsStringSync();
    final before = text;
    if (write) {
      text = text
          .replaceFirstMapped(_opening, (m) => '${m[1]}$opening')
          .replaceFirst(_table, components);
      if (text != before) file.writeAsStringSync(text);
      table = table.replaceFirstMapped(
        row,
        (m) => '${m[1]}$description${m[3]}',
      );
    }
    if (_opening.firstMatch(text)?[2] != opening) {
      say('it opens with other words than its pubspec and its page');
    }
    if (_table.firstMatch(text)?[0] != components) {
      say('its components are not those of the documentation');
    }
    if (row.firstMatch(table)?[2] != description) {
      say('README.md describes it in other words than its pubspec');
    }
    _form(text, _sections).forEach(say);
    final app =
        RegExp(
          r'^`{3}dart\n(.*?)^`{3}',
          multiLine: true,
          dotAll: true,
        ).firstMatch(text)?[1] ??
        '';
    final imports = [
      for (final m in RegExp(
        r"^import '(.*)';$",
        multiLine: true,
      ).allMatches(app))
        m[1],
    ];
    imports.remove('package:flutter/widgets.dart');
    if (imports.length != 1 ||
        imports.single != 'package:$package/$package.dart') {
      say('its first app imports more than the package, or not the package');
    }
    if (!app.contains('runApp(') ||
        !app.contains('Books') ||
        !app.contains('Middlemarch') ||
        !app.contains('Add a book')) {
      say('its first app is not the one of the other READMEs');
    }
    if ('\n'.allMatches(app).length > _mostLines) {
      say('its first app has more than $_mostLines lines');
    }
  }
  for (final MapEntry(key: package, value: sections) in _others.entries) {
    if (given.isNotEmpty && !given.contains(package)) continue;
    count++;
    final text = File('packages/$package/README.md').readAsStringSync();
    for (final what in _form(text, sections)) {
      wrong.add('packages/$package/README.md: $what');
    }
  }
  if (write) root.writeAsStringSync(table);
  if (wrong.isEmpty) {
    stdout.writeln('$count READMEs have the short form.');
    return;
  }
  stdout.writeln(wrong.join('\n'));
  if (!write) {
    stdout.writeln(
      '\ndart tool/readmes.dart --write mends the openings and the tables.',
    );
  }
  exitCode = 1;
}

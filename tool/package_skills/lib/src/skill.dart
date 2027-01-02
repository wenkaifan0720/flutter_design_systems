import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import 'comments.dart' show firstSentence;
import 'library.dart';
import 'look_page.dart';
import 'workspace.dart';

/// One component of the documentation, as one look builds it.
class DocsPart {
  DocsPart._(this.slug, this.title, this.group, this.order, this._folder);

  /// The component's folder name.
  final String slug;

  /// Its name in the documentation.
  final String title;

  /// Its group in the documentation.
  final String group;

  /// Its place in the documentation.
  final num order;

  final Directory _folder;

  /// The class or function that is the part, or null where the look has none.
  late final String? widget;

  /// Why the look has none.
  late final String? gap;

  /// The documentation's words for the parameters it shows.
  late final ParameterNotes notes;

  /// What the part is.
  late final String lead;

  /// What it is for: "**Use it** for a reading people check at a glance".
  late final String use;

  /// The components that do better in some cases, by folder name, and when:
  /// "for a small bar in a row".
  late final List<(String slug, String why)> instead;

  /// The examples: their heading, their text and their code.
  late final List<(String heading, String text, String code)> examples;

  /// Every component, in the documentation's order, as [look] builds it.
  static List<DocsPart> read(Workspace workspace, LookPage page) {
    final parts = <DocsPart>[];
    for (final folder in workspace.components.listSync()) {
      final file = File(p.join(folder.path, 'component.json'));
      if (folder is! Directory || !file.existsSync()) continue;
      final json = _json(file);
      final part = DocsPart._(
        p.basename(folder.path),
        json['title']! as String,
        json['group']! as String,
        json['order']! as num,
        folder,
      );
      // Some examples are only for the looks that examplesIn names.
      final own = (json['examplesIn'] as Map<String, Object?>?) ?? const {};
      parts.add(
        part.._readLook(page, {
          for (final MapEntry(:key, :value)
              in (json['examples']! as Map<String, Object?>).entries)
            if ((own[key] as List<Object?>?)?.contains(page.look) ?? true)
              key: value! as String,
        }),
      );
    }
    return parts..sort((a, b) => a.order.compareTo(b.order));
  }

  void _readLook(LookPage page, Map<String, String> headings) {
    final look = page.look;
    final api = _json(File(p.join(_folder.path, look, 'api.json')), page.named);
    widget = api['widget'] as String?;
    gap = api['gap'] as String?;
    final shared = _json(File(p.join(_folder.path, 'component.json')));
    notes = (
      own: {
        for (final entry in (api['parameters'] as List<Object?>?) ?? const [])
          if (entry is Map) ...entry.cast<String, String>(),
      },
      functions: ((shared['parameters'] as Map<String, Object?>?) ?? const {})
          .cast<String, String>(),
    );
    final content = page
        .named(File(p.join(_folder.path, 'content.md')).readAsStringSync())
        .replaceFirst(RegExp(r'^# .*\n'), '');
    final head = content.split(RegExp('^## ', multiLine: true)).first;
    final parted = RegExp(
      r'^(.+?)\n\n(\*\*Use (?:it|them)\*\* .+?)'
      r'(?:\n\n\*\*Use instead:\*\*\n\n(.+))?$',
      dotAll: true,
    ).firstMatch(head.trim());
    if (parted == null) {
      throw StateError(
        '$slug/content.md does not say what the part is, then "**Use it**" '
        'and, if anything, "**Use instead:**"',
      );
    }
    lead = parted[1]!;
    use = parted[2]!;
    instead = [
      for (final line in (parted[3] ?? '').split('\n'))
        if (line.isNotEmpty)
          switch (RegExp(r'^- \[.+\]\(\.\./([a-z0-9-]+)/\) (.+)$')
              .firstMatch(line)) {
            final match? => (match[1]!, match[2]!),
            null => throw StateError('$slug/content.md: no link in "$line"'),
          },
    ];
    final texts = split(content, '## ');
    examples = [
      if (widget != null)
        for (final MapEntry(key: slug, value: heading) in headings.entries)
          (
            heading,
            texts[heading] ?? '',
            File(
              p.join(_folder.path, look, '${slug.replaceAll('-', '_')}.dart'),
            ).readAsStringSync().trim(),
          ),
    ];
  }

  static Map<String, Object?> _json(
    File file, [
    String Function(String text)? read,
  ]) {
    final text = file.readAsStringSync();
    return jsonDecode(read?.call(text) ?? text) as Map<String, Object?>;
  }
}

/// Writes [look]'s skill: its files by their path inside the skill's folder.
Future<Map<String, String>> buildSkill(
  Workspace workspace,
  LookPage page,
  PackageLibrary library,
) async {
  final parts = DocsPart.read(workspace, page);
  final more = split(
    page.section('More parts'),
    '### ',
  ).map((group, lines) => MapEntry(group, _uses(lines)));
  final files = <String, String>{
    'SKILL.md': _skill(workspace, page, parts),
    'assets/screens_test.dart': await _formatted(
      workspace,
      _fill(
        File(p.join(workspace.tool, 'template', 'screens_test.dart.template'))
            .readAsStringSync(),
        {
          ...page.fields,
          'appArgs': switch (page.section('App in the test')) {
            '' => '',
            final own => '\n$own',
          },
        },
      ),
    ),
    'references/parts.md': _index(page, library, parts, more),
    'references/drawing.md': _drawing(workspace, page, parts),
    if (page.component.isNotEmpty)
      'references/components.md': _own(
        workspace,
        page,
        'component',
        page.component,
      ),
    if (page.form.isNotEmpty)
      'references/form.md': _own(workspace, page, 'form', page.form),
  };

  // Where each class is described: on the first page about it.
  final standing = <String, String>{
    for (final MapEntry(key: group, value: uses) in more.entries)
      for (final name in uses.keys) name.split('.').first: _slug(group),
  };
  final described = <String, DocsPart>{};
  for (final part in parts) {
    if (part.widget case final widget?) {
      described.putIfAbsent(widget, () => part);
      standing.putIfAbsent(widget.split('.').first, () => part.slug);
    }
  }
  final except = {
    '${page.prefix}Style',
    '${page.prefix}Theme',
    'RawStyle',
    page.theme,
    page.app,
  };

  final widgets = {for (final part in parts) part.slug: part.widget};
  // A part this look lacks is no advice, nor is the same class again.
  String instead(DocsPart part) => [
    for (final (slug, why) in part.instead)
      if (widgets[slug] case final widget? when widget != part.widget)
        '- [`$widget`]($slug.md) $why',
  ].join('\n');

  List<String> related(Iterable<String> names, {String code = ''}) =>
      library.related(names, prefix: page.prefix, code: code, except: except);

  // A piece that only an example uses is described where a part takes it.
  final taken = <String, String>{};
  for (final MapEntry(key: widget, value: part) in described.entries) {
    for (final name in related([widget])) {
      taken.putIfAbsent(name, () => part.slug);
    }
  }

  String piece(String name) => switch (library.handedOut(name, page.theme)) {
    final way? =>
      '`$name`: ${firstSentence(library[name])} '
          'The theme has them: `${page.section('Theme')}.$way`.',
    null => library.describe(name, introduced: true),
  };

  String pieces(Iterable<String> names, String own, {String code = ''}) {
    final needed = related(names).toSet();
    final all = related(names, code: code);
    String? place(String name) =>
        standing[name] ?? (needed.contains(name) ? null : taken[name]);
    final elsewhere = [
      for (final name in all)
        if (place(name) case final slug? when slug != own)
          '[`$name`]($slug.md)',
    ];
    final here = [
      for (final name in all)
        if (place(name) == null) piece(name),
    ].where((text) => text.isNotEmpty);
    return [
      if (here.isNotEmpty) '## Its pieces\n\n${here.join('\n\n')}\n\n',
      if (elsewhere.isNotEmpty) 'Used with it: ${elsewhere.join(', ')}.\n\n',
    ].join();
  }

  for (final part in parts) {
    final widget = part.widget;
    if (widget == null) continue;
    final code = part.examples.map((e) => e.$3).join('\n');
    final others = instead(part);
    final first = described[widget]!;
    final made = first == part
        ? '${library.describe(widget, notes: part.notes)}\n\n'
              '${pieces([widget], part.slug, code: code)}'
        : 'With the constructors and parameters on the page '
              '[${first.title}](${first.slug}.md): it is the same component.\n\n';
    files['references/parts/${part.slug}.md'] = _tidy(
      '# ${part.title}: `$widget`\n\n${part.lead}\n\n'
      '${part.use}\n\n'
      '${others.isEmpty ? '' : '**Use instead:**\n\n$others\n\n'}'
      '## How it is made\n\n'
      '$made'
      '${[for (final (heading, text, code) in part.examples) '## $heading\n\n$text\n\n```dart\n$code\n```\n'].join('\n')}',
    );
  }
  for (final MapEntry(key: group, value: uses) in more.entries) {
    files['references/parts/${_slug(group)}.md'] = _tidy(
      '# $group\n\n'
      '${[for (final MapEntry(key: name, value: use) in uses.entries) '## `$name`\n\n$use\n\n${library.describe(name)}\n'].join('\n')}\n'
      '${pieces(uses.keys, _slug(group))}',
    );
  }
  if (page.own case final own? when page.component.isEmpty) {
    final names = [
      for (final name in own.names)
        if (library[name] != null && name != own.motion) name,
    ];
    files['references/parts/$_ownSlug.md'] = _tidy(
      // In the skill every file's code says what it imports.
      '# A component of your own\n\n${own.text.replaceFirst('```dart\n', '```dart\n${_imports(page)}\n\n')}\n\n'
      '${[for (final name in names) switch (standing[name]) {
          final slug? => '## `$name`\n\nIts constructors and parameters are on [its own page]($slug.md).',
          null => '## `$name`\n\n${library.describe(name)}',
        }].join('\n\n')}\n\n'
      '${_motion(page, library, own)}'
      '${pieces(names, _ownSlug, code: own.code)}',
    );
  }
  if (page.lists.isNotEmpty) {
    files['references/theme.md'] = _tidy(
      '# Colours, text styles, distances, icons\n\n'
      '${page.section('Theme').isEmpty ? '' : '`theme` is `${page.section('Theme')}`.\n\n'}'
      '${[for (final MapEntry(key: name, value: reach) in page.lists.entries) '## `$name`: `$reach`\n\n${_values(library.values(name, reach))}\n'].join('\n')}',
    );
  }
  return files;
}

/// The file on a component of one's own, beside those of the parts.
const _ownSlug = 'a-component-of-your-own';

/// What an app imports to write with the look.
String _imports(LookPage page) => [
  if (!page.exportsWidgets) "import 'package:flutter/widgets.dart';",
  "import 'package:${page.package}/${page.package}.dart';",
].join('\n');

/// The names of the look's motion, for what moves in a component of one's own.
String _motion(LookPage page, PackageLibrary library, OwnComponent own) {
  final reach = own.motion;
  if (reach == null) return '';
  final type = reach.startsWith('theme.')
      ? library.classOf(page.theme, 'motion')!
      : reach.split('.').first;
  // An object's values, or those of the class itself where code names it alone.
  final values = library.values(type, reach == type ? '$type.' : 'motion');
  return '## The motion: `$reach`\n\n${_values(values)}\n\n';
}

/// [code] as the workspace's own dart format writes it.
Future<String> _formatted(Workspace workspace, String code) async {
  final dart = p.join(workspace.dartSdk, 'bin', 'dart');
  final process = await Process.start(dart, ['format', '--output=show']);
  process.stdin.write(code);
  await process.stdin.close();
  final [text, faults] = await Future.wait([
    process.stdout.transform(utf8.decoder).join(),
    process.stderr.transform(utf8.decoder).join(),
  ]);
  if (await process.exitCode != 0) throw StateError(faults);
  return text;
}

String _values(List<(String, String)> values) =>
    values.length > 60 || values.every((value) => value.$2.isEmpty)
    ? values.map((value) => '`${value.$1}`').join(', ')
    : values
          .map(
            (value) =>
                '- `${value.$1}`${value.$2.isEmpty ? '' : ': ${value.$2}'}',
          )
          .join('\n');

String _skill(Workspace workspace, LookPage page, List<DocsPart> parts) {
  final template = p.join(workspace.tool, 'template');
  final rows = <String, String>{};
  void take(String text) {
    for (final line in text.split('\n')) {
      final need = RegExp(r'^\| (.*?) \|').firstMatch(line)?[1];
      if (need != null) rows[need] = line;
    }
  }

  take(File(p.join(template, 'choices.md')).readAsStringSync());
  take(page.section('Choices'));
  final widgets = {for (final part in parts) part.slug: part.widget};
  final titles = {for (final part in parts) part.slug: part.title};
  final choices = [for (final row in rows.values) ?_row(row, widgets, titles)];
  return _tidy(
    _fill(File(p.join(template, 'SKILL.md')).readAsStringSync(), {
      ...page.fields,
      'intro': page.section('Intro'),
      'setup': page.section('Set up'),
      'page': page.section('A page'),
      'choices': choices.join('\n'),
      'rules': page.section('Rules'),
      'never': page.section('Never'),
      'check': page.section('Check'),
      'texts': switch (page.texts) {
        final texts? => _fill(
          File(p.join(template, 'texts.md')).readAsStringSync(),
          {...page.fields, ...texts},
        ),
        null => '',
      },
      'component': page.component.isEmpty
          ? ''
          : 'What is pressed, dragged or opened and is missing there you make as '
                '[references/components.md](references/components.md) says. ',
      'own': switch (page.own) {
        final own? when page.component.isEmpty =>
          '${_wrapped('**What can be pressed and is missing there** you make '
          'yourself. ${own.lead} [references/parts/$_ownSlug.md]'
          '(references/parts/$_ownSlug.md) shows one whole, and what each '
          'of these takes.')}\n\n',
        _ => '',
      },
      'form': page.form.isEmpty
          ? ''
          : 'Read [references/form.md](references/form.md) before you write a page '
                'whose answers are sent together.\n\n',
    }),
  );
}

/// The components that show figures, so that nobody paints one of them.
const _figures = [
  'line-chart',
  'area-chart',
  'bar-chart',
  'pie-chart',
  'scatter-chart',
  'heatmap',
  'sparkline',
  'gauge',
  'meter',
  'linear-progress',
  'circular-progress',
  'step-progress',
  'stat-tile',
  'counter',
  'sound-bars',
  'timeline',
  'calendar',
  'slider',
  'range-slider',
  'ruler-picker',
  'dial-picker',
];

/// How a widget of one's own is painted: what every look shares, round the
/// look's own page.
String _drawing(Workspace workspace, LookPage page, List<DocsPart> parts) {
  final widgets = {for (final part in parts) part.slug: part.widget};
  const whole = 'One, whole';
  return _tidy(
    _fill(
      File(p.join(workspace.tool, 'template', 'drawing.md')).readAsStringSync(),
      {
        ...page.fields,
        'shown': {
          for (final slug in _figures)
            if (widgets[slug] case final widget?) '`$widget`',
        }.join(', '),
        'drawing': [
          for (final MapEntry(key: title, value: text) in page.drawing.entries)
            if (title != whole) '## $title\n\n$text',
        ].join('\n\n'),
        'whole': page.drawing[whole]!,
      },
    ),
  );
}

/// The page of the template called [name]: what every look shares, round the
/// look's own sections in [own], the last of which is the whole example.
String _own(
  Workspace workspace,
  LookPage page,
  String name,
  Map<String, String> own,
) {
  const whole = 'One, whole';
  return _tidy(
    _fill(
      File(p.join(workspace.tool, 'template', '$name.md')).readAsStringSync(),
      {
        ...page.fields,
        name: [
          for (final MapEntry(key: title, value: text) in own.entries)
            if (title != whole) '## $title\n\n$text',
        ].join('\n\n'),
        'whole': own[whole]!,
      },
    ),
  );
}

/// A row of the table with the look's own names, or null where the look lacks
/// what the row says to use.
String? _row(
  String row,
  Map<String, String?> widgets,
  Map<String, String> titles,
) {
  final cells = row.split(' | ');
  var lacks = false;
  String named(String cell, {required bool use}) =>
      cell.replaceAllMapped(RegExp(r'\{([a-z-]+)\}'), (match) {
        final slug = match[1]!;
        if (!widgets.containsKey(slug)) {
          throw StateError('The documentation has no component "$slug"');
        }
        final widget = widgets[slug];
        if (widget == null && use) lacks = true;
        return widget == null ? titles[slug]!.toLowerCase() : '`$widget`';
      });
  final use = _once(named(cells[1], use: true));
  final not = named(
    cells.skip(2).join(' | ').replaceFirst(RegExp(r' \|$'), ''),
    use: false,
  );
  return lacks ? null : '${cells.first} | $use | ${_other(not, use)} |';
}

/// [use] with a part named once that serves for two: "`Table`; `Table` to sort"
/// is "`Table`, also to sort".
String _once(String use) => use.replaceAllMapped(
  RegExp(r'(`[^`]+`); \1 (?=\w)'),
  (match) => '${match[1]}, also ',
);

/// [not] without what is itself the part to [use], where one part serves for
/// both, and without a part joined to itself.
String _other(String not, String use) {
  final all = not.split(RegExp(r'(?:; |, or |, )(?=(?:an? )?`|an? )'));
  final others = [
    for (final other in all)
      if (!namesWhatToUse(other, use)) other,
  ];
  return others.length == all.length
      ? not
      : others.isEmpty
      ? '–'
      : others.join(', ');
}

/// Whether [other], one of the things not to use, is nothing but the part to
/// [use], or one part named twice.
bool namesWhatToUse(String other, String use) {
  final parts = [for (final match in _named.allMatches(other)) match[0]!];
  final bare = other.split(': ').first.replaceFirst(RegExp('^an? '), '');
  return parts.toSet().length < parts.length ||
      parts.length == 1 && bare == parts.single && use.contains(bare);
}

/// A class or a function in a row of the table, not a parameter.
final _named = RegExp(r'`[A-Za-z][\w.<>]*`');

String _index(
  LookPage page,
  PackageLibrary library,
  List<DocsPart> parts,
  Map<String, Map<String, String>> more,
) {
  final out = StringBuffer(
    '# The parts of ${page.package}\n\n'
    'Find the part, then read its file: how it is made, what each parameter '
    'does and, for most, code that runs.\n',
  );
  for (final MapEntry(key: group, value: uses) in more.entries) {
    out.writeln(
      '\n## $group\n\nAll in [${_slug(group)}.md](parts/${_slug(group)}.md).\n',
    );
    uses.forEach(
      (name, use) => out.writeln('- `$name`: $use${_takes(library, name)}'),
    );
  }
  String? open;
  for (final part in parts) {
    if (part.group != open) {
      open = part.group;
      out.writeln('\n## $open\n');
    }
    final about = '${part.lead} ${part.use.replaceAll('**', '')}'.replaceAll(
      '\n',
      ' ',
    );
    out.writeln(
      part.widget == null
          ? '- No ${part.title.toLowerCase()}: ${part.gap}'
          : '- [${part.title}](parts/${part.slug}.md), `${part.widget}`: '
                '$about${_takes(library, part.widget!)}',
    );
  }
  if (page.own != null && page.component.isEmpty) {
    out.writeln(
      '\n## A component of your own\n\n'
      'A press area, a surface and what moves it, for what no part does: '
      '[$_ownSlug.md](parts/$_ownSlug.md).',
    );
  }
  if (page.lists.isNotEmpty) {
    out.writeln(
      '\n## The theme\n\n'
      'Colours, text styles, distances and icons by name: '
      '[theme.md](theme.md).',
    );
  }
  return _tidy('$out');
}

/// What [name] needs and takes, by name, in a few words.
String _takes(PackageLibrary library, String name) {
  final (first, needs, takes) = library.parameters(name);
  String list(Iterable<String> names) => names.map((n) => '`$n`').join(', ');
  // The rest stands in the part's own file.
  const most = 8;
  final more = takes.length - most;
  return [
    if (first.isNotEmpty)
      ' First ${list(first)}, without ${first.length > 1 ? 'their names' : 'its name'}.',
    if (needs.isNotEmpty) ' Needs ${list(needs)}.',
    if (takes.isNotEmpty)
      ' Takes ${list(takes.take(most))}${more > 0 ? ' and $more more' : ''}.',
  ].join();
}

Map<String, String> _uses(String lines) => {
  for (final line in lines.split('\n'))
    if (RegExp(r'^- ([\w.]+): (.*)$').firstMatch(line) case final match?)
      match[1]!: match[2]!,
};

String _slug(String title) =>
    title.toLowerCase().replaceAll(RegExp('[^a-z0-9]+'), '-');

String _fill(String template, Map<String, String> fields) =>
    template.replaceAllMapped(RegExp(r'\{\{(\w+)\}\}'), (match) {
      final value = fields[match[1]];
      if (value == null) throw StateError('No value for ${match[0]}');
      return value;
    });

/// [text], a paragraph, in lines of at most 120 letters.
String _wrapped(String text) {
  final lines = <String>[''];
  for (final word in text.split(' ')) {
    if (lines.last.isEmpty) {
      lines.last = word;
    } else if (lines.last.length + 1 + word.length > 120) {
      lines.add(word);
    } else {
      lines.last += ' $word';
    }
  }
  return lines.join('\n');
}

/// One blank line at most, and one line's end at the end.
String _tidy(String text) =>
    '${text.replaceAll(RegExp(r'\n{3,}'), '\n\n').trim()}\n';

/// Flutter's Roboto, for a look in the device's own typeface.
const _systemFont = r'''


  // The words are in the device's typeface. A test has none: Flutter's Roboto
  // stands in for it, by the names of a phone's and of a Mac's.
  final flutter = Platform.resolvedExecutable
      .split(RegExp(r'bin[/\\]cache'))
      .first;
  for (final family in ['Roboto', '.AppleSystemUIFont']) {
    final font = FontLoader(family);
    for (final weight in ['Regular', 'Medium', 'Bold']) {
      font.addFont(
        File('${flutter}bin/cache/artifacts/material_fonts/Roboto-$weight.ttf')
            .readAsBytes()
            .then(ByteData.sublistView),
      );
    }
    await font.load();
  }''';

/// The simple values a template takes from a look's page.
extension on LookPage {
  Map<String, String> get fields => {
    'skill': skill,
    'package': package,
    'name': name,
    'app': app,
    'width': width,
    'hand': hand,
    'load': fontLoader,
    'systemFont': systemTypeface ? _systemFont : '',
    'widgetsImport': exportsWidgets
        ? ''
        : "\nimport 'package:flutter/widgets.dart';",
    'widgets': exportsWidgets
        ? '`package:$package/$package.dart` brings\n'
              "  Flutter's widgets with it."
        : "Flutter's widgets come from\n"
              '  `package:flutter/widgets.dart`.',
    'description': description,
  };
}

/// The folder of [page]'s skill in its package.
Directory skillFolder(Workspace workspace, LookPage page) => Directory(
  p.join(workspace.root, 'packages', page.package, 'skills', page.skill),
);

/// Writes [files] into [folder] and removes what is no longer made.
void writeSkill(Directory folder, Map<String, String> files) {
  for (final path in staleFiles(folder, files)) {
    final file = File(p.join(folder.path, path));
    if (files[path] case final text?) {
      file
        ..parent.createSync(recursive: true)
        ..writeAsStringSync(text);
    } else {
      file.deleteSync();
    }
  }
}

/// The files of the skill in [folder], by their path inside it.
Map<String, String> readSkill(Directory folder) => {
  if (folder.existsSync())
    for (final file in folder.listSync(recursive: true))
      if (file is File)
        p.split(p.relative(file.path, from: folder.path)).join('/'): file
            .readAsStringSync(),
};

/// The paths where [folder] differs from [files].
List<String> staleFiles(Directory folder, Map<String, String> files) {
  final there = readSkill(folder);
  return [
    for (final path in {...files.keys, ...there.keys})
      if (files[path] != there[path]) path,
  ]..sort();
}

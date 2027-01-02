import 'dart:convert';
import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart' show parseString;
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart' show Token, TokenType;
import 'package:highlight/highlight.dart' show highlight;
import 'package:markdown/markdown.dart' as markdown;
import 'package:package_skills/package_skills.dart' show PackageComments;

import 'readme_looks.dart' show byName;
import 'version.dart';

part 'adjust.dart';
part 'pages.dart';
part 'parameters.dart';
part 'preset_samples.dart';
part 'presets.dart';
part 'texts.dart';
part 'whole_preset.dart';

typedef Json = Map<String, dynamic>;

final site = File.fromUri(Platform.script).parent.parent;
late final Directory output;
final libraries = Directory.fromUri(site.uri.resolve('examples/lib/'));
final looks = readJson(site.uri.resolve('looks.json')).cast<String, Json>();

/// [text] with the name of each look it speaks of in place of the look's id in
/// braces: '{civic}'. So a look's name stands in looks.json alone.
String named(String text) => text.replaceAllMapped(
  RegExp(r'\{([a-z0-9_]+)\}'),
  (match) => looks[match[1]]?['name'] as String? ?? match[0]!,
);

/// Looks listed together: what the group is called, what it is good for, and
/// its looks.
typedef LookGroup = ({
  String id,
  String name,
  String line,
  List<MapEntry<String, Json>> looks,
});

/// The design systems of this collection in their groups (look_groups.json),
/// each group by name, the order every list of them on the site has.
final List<LookGroup> lookGroups = [
  for (final MapEntry(key: id, value: group) in readJson(
    site.uri.resolve('look_groups.json'),
  ).entries)
    (
      id: id,
      name: group['name'] as String,
      line: group['line'] as String,
      looks: [
        for (final look in looks.entries)
          if (look.value['group'] == id) look,
      ]..sort((a, b) => byName(a.value, b.value)),
    ),
];

/// Flutter's own libraries, listed after the design systems.
final LookGroup referenceGroup = (
  id: 'flutter',
  name: 'Flutter’s own libraries',
  line: 'Flutter’s Material and Cupertino libraries, for comparison. They are Flutter’s packages, not part of this collection.',
  looks: [
    for (final look in looks.entries)
      if (isReference(look.key)) look,
  ],
);

/// The colours the Style and Palette chips draw, which build.sh reads from
/// each look's theme data (examples/tool/site_swatches.dart) before it
/// generates the pages. Without a build, the chips fall back to each
/// palette's swatches and an outline for a style's own colours.
final swatches = () {
  final file = File.fromUri(site.uri.resolve('../build/site-swatches.json'));
  return file.existsSync() ? readJson(file.uri) : <String, dynamic>{};
}();
final studyPackages = discoverStudies();
final components = discoverComponents();
final template = File.fromUri(site.uri.resolve('tool/page.html'))
    .readAsStringSync();
final _versions = <String, String>{};

/// The address of a file of the built site, from the site's root, with the
/// version of its content.
String versioned(String path) =>
    '$path?v=${_versions[path] ??= versionOf(File.fromUri(output.uri.resolve(path)))}';
const repository = 'https://github.com/wenkaifan0720/flutter_design_systems';
const docsUrl = 'https://wenkaifan0720.github.io/flutter_design_systems/docs/';

/// Flutter's Material and Cupertino libraries, shown beside the design systems
/// for comparison: they are not packages of this collection and have no style
/// presets or palettes of ours, and a row they don't cover says so in a
/// sentence of its own.
bool isReference(String id) => looks[id]!['reference'] != null;

/// The fonts that [style] of [look] needs beside the package's own: each a
/// family, its file and licence in the study's lib/assets/, and what it "sets",
/// its headings where it doesn't say.
List<Json> fontsOf(Json look, String style) => [
  for (final font in (look['styleFonts'] as Json?)?[style] as List? ?? const [])
    {'sets': 'headings', ...font as Json},
];

/// The build under docs/ that holds a look's previews and its Stint. A look
/// that is only itself with WebAssembly has a build of its own.
String examplesOf(Json look) =>
    look['wasm'] == true ? 'examples-wasm' : 'examples';

/// Where each package the site builds against lives (the site workspace's
/// package config), so the home page reads the README of that very version.
final packageRoots = () {
  final config = File.fromUri(
    site.uri.resolve('.dart_tool/package_config.json'),
  );
  final packages = (readJson(config.uri)['packages'] as List).cast<Json>();
  return {
    for (final p in packages)
      p['name'] as String: config.uri.resolve(
        (p['rootUri'] as String).endsWith('/')
            ? p['rootUri'] as String
            : '${p['rootUri']}/',
      ),
  };
}();

/// A look's minimal setup for the home page's third step: the first Dart block
/// of its README when that block imports the package, calls runApp and is at
/// most 22 lines. Otherwise the step keeps its introduction.
String? setupBlock(String readme, String package) {
  final block = RegExp(
    r'^```dart\n(.*?)^```',
    multiLine: true,
    dotAll: true,
  ).firstMatch(readme)?.group(1)?.trimRight();
  if (block == null) return null;
  final lines = block.split('\n');
  final imports = block.contains("import 'package:$package/");
  return imports && block.contains('runApp(') && lines.length <= 22
      ? block
      : null;
}

/// The width, in characters, that the samples on the home page and the looks'
/// pages are set to: what a phone shows without scrolling sideways.
const sampleWidth = 44;

/// The setup of each design system that has one, by look.
final lookSetups = setSamples({
  for (final group in lookGroups)
    for (final look in group.looks)
      look.key: ?lookSetup(look.value['package'] as String),
});

/// Each of [samples], set in lines of at most [width] characters where Dart lets
/// it.
Map<String, String> setSamples(
  Map<String, String> samples, {
  int width = sampleWidth,
}) {
  final folder = Directory.systemTemp.createTempSync('site-samples');
  try {
    final files = {
      for (final (index, id) in samples.keys.indexed)
        id: File.fromUri(folder.uri.resolve('$index.dart')),
    };
    for (final MapEntry(key: id, value: file) in files.entries) {
      file.writeAsStringSync('// dart format width=$width\n${samples[id]}\n');
    }
    final result = Process.runSync(Platform.resolvedExecutable, [
      'format',
      folder.path,
    ]);
    if (result.exitCode != 0) {
      throw StateError('dart format on the samples: ${result.stderr}');
    }
    return {
      for (final MapEntry(key: id, value: file) in files.entries)
        id: file.readAsStringSync().split('\n').skip(1).join('\n').trim(),
    };
  } finally {
    folder.deleteSync(recursive: true);
  }
}

/// A sample's [html], in which a long import may break after its package.
String breakImports(String html) => html.replaceAllMapped(
  RegExp('_ui(/|&#47;)'),
  (match) => '${match[0]}<wbr>',
);

String? lookSetup(String package) {
  final root = packageRoots[package];
  if (root == null) return null;
  final readme = File.fromUri(root.resolve('README.md'));
  return readme.existsSync()
      ? setupBlock(readme.readAsStringSync(), package)
      : null;
}

/// The skill for coding agents that a look's package carries, by name: `skills/<name>/SKILL.md` in the very version the
/// site is built on. Null while that version has none.
String? skillOf(String look) {
  if (isReference(look)) return null;
  final skills = Directory.fromUri(
    packageRoots[looks[look]!['package']]!.resolve('skills/'),
  );
  if (!skills.existsSync()) return null;
  return [
    for (final folder in skills.listSync().whereType<Directory>())
      if (File('${folder.path}/SKILL.md').existsSync())
        folder.path.split(Platform.pathSeparator).last,
  ].firstOrNull;
}

/// What a skill is good for, the command that gets it, and what an agent the command doesn't find needs.
const skillWords =
    'The package carries a skill for coding agents. With it an agent picks the right components, uses their real names and keeps to the design system.';
String skillCommand(String skill) => 'dart run skills@ get --skill $skill';
const skillHint =
    'If your app has no folder for your agent yet, add `--agent` with its name: `claude`, `cursor`, `codex` or another that the command lists.';

/// A command to run, with the button that copies it (navigation.js).
String commandBox(String html) =>
    '<div class="pub-add"><code>$html</code><button type="button" class="copy">Copy</button></div>';

/// [skillWords] on a page, with the [command] as the page marks it up.
String skillHtml(String command) => '<p>$skillWords</p>${commandBox(command)}';

/// A look's [name] with the ending that says something is its own: Minimal’s, Gloss’s, Northern Lights’.
String ofLook(String name) =>
    RegExp(r'[^sS]s$').hasMatch(name) ? '$name’' : '$name’s';

String escape(String value) => const HtmlEscape().convert(value);
String inlineCode(String value) =>
    escape(value).replaceAllMapped(RegExp(r'`([^`]+)`'), _codeInLine);
String html(String source) => markdown
    .markdownToHtml(
      source,
      inlineSyntaxes: [],
      extensionSet: markdown.ExtensionSet.gitHubFlavored,
    )
    .replaceAllMapped(RegExp(r'(?<!<pre>)<code>([^<]*)</code>'), _codeInLine);

/// Code in a line of text, which a phone breaks after a slash and before the
/// dot of a member: RawWidgetsLocalizations, .supportedLocales.
String _codeInLine(Match code) =>
    '<code>${code[1]!.replaceAllMapped(RegExp(r'(?<=\w)(?:/|&#47;)(?=\w)|(?<=\w)(?=\.[a-z]\w{3})'), (at) => '${at[0]}<wbr>')}</code>';

/// What a look's page says of the look itself, where it has something to
/// explain (`look_pages/<look>.md`): Markdown whose links lead from that page.
/// The words before its first heading go on from the package's own line at the
/// top of the page ([lookOpening]); this is the rest.
String? lookWords(String id) => _lookPage(id)?.$2;

/// The last sentence of a package's line where it says whose design it isn't.
final _notTheirs = RegExp(
  r'(?<=\.) [^.]*\bnot affiliated\b[^.]*\.$',
  caseSensitive: false,
);

/// The first paragraph of a look's page: the line its package has on pub.dev,
/// then what only the page says, in two sentences at most.
String? lookOpening(String id) => [
  ?lookLine(id)?.replaceFirst(_notTheirs, ''),
  ?_lookPage(id)?.$1,
].join(' ').trimOrNull;

/// Who made the design a look is after, once: in the package's own words where
/// its line says so.
String? lookNote(String id) => switch (lookLine(id)) {
  final line? when line.contains('affiliated') =>
    _notTheirs.stringMatch(line)?.trim(),
  _ => looks[id]!['note'] as String?,
};

(String?, String?)? _lookPage(String id) {
  final file = File.fromUri(site.uri.resolve('look_pages/$id.md'));
  return file.existsSync() ? _opened(named(file.readAsStringSync())) : null;
}

/// What a page says before its first section, and the rest.
(String?, String?) _opened(String text) {
  final first = RegExp('^## ', multiLine: true).firstMatch(text)?.start;
  return (
    text.substring(0, first ?? text.length).trimOrNull,
    text.substring(first ?? text.length).trimOrNull,
  );
}

/// A page of a look's own beside the look's page: its text is
/// `look_pages/<look>/<slug>.md`, its address `looks/<look>/<slug>/`.
typedef Guide = ({String slug, String title, String lead, String words});

/// The guides of the look [id], by their names.
List<Guide> guidesOf(String id) {
  final folder = Directory.fromUri(site.uri.resolve('look_pages/$id/'));
  if (!folder.existsSync()) return const [];
  final files =
      folder
          .listSync()
          .whereType<File>()
          .where((file) => file.path.endsWith('.md'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));
  return [
    for (final file in files)
      if (_opened(named(file.readAsStringSync())) case (
        final opening?,
        final words?,
      ))
        (
          slug: file.uri.pathSegments.last.replaceFirst(RegExp(r'\.md$'), ''),
          title: opening.split('\n').first.replaceFirst('# ', ''),
          lead: opening.split('\n').skip(1).join('\n').trim(),
          words: words,
        )
      else
        throw StateError('${file.path} has no section'),
  ];
}

extension on String {
  /// This without the room round it, or null when that leaves nothing.
  String? get trimOrNull => trim().isEmpty ? null : trim();
}

/// [words] as a page shows them: a section for each heading, their Dart in the
/// colours of the other samples.
String wordsHtml(String words) => [
  for (final section in words.split(RegExp(r'^(?=## )', multiLine: true)))
    if (section.isNotEmpty) wordsSection(section),
].join('\n');

/// A section of a page with words and Dart only: Markdown with its heading.
String wordsSection(String section) {
  final dart = RegExp(r'^```dart\n(.*?)^```$', multiLine: true, dotAll: true);
  return '<section class="look-facts look-words">${section.splitMapJoin(
    dart,
    onMatch: (match) => '<pre tabindex="0" aria-label="Dart source"><code>${highlight.parse(match[1]!.trimRight(), language: 'dart').toHtml()}</code></pre>',
    onNonMatch: html,
  )}</section>';
}

String titleCase(String slug) =>
    slug.split('-').map((w) => w[0].toUpperCase() + w.substring(1)).join();
String sourcePath(String look, String component, String example) =>
    "components/$component/$look/${example.replaceAll('-', '_')}.dart";

/// The JSON at [uri], its text through [read] first.
Json readJson(Uri uri, [String Function(String text)? read]) {
  final file = File.fromUri(uri);
  if (!file.existsSync()) throw StateError('Missing ${file.path}');
  final text = file.readAsStringSync();
  return jsonDecode(read?.call(text) ?? text) as Json;
}

Map<String, String> discoverStudies() {
  final studies = <String, String>{};
  for (final MapEntry(key: id, value: look) in looks.entries) {
    final package = look['package'] as String;
    final name = 'stint_${package.replaceFirst(RegExp(r'_ui$'), '')}';
    final library = site.uri.resolve('study/$package/lib/$name.dart');
    if (File.fromUri(library).existsSync()) studies[id] = name;
  }
  return studies;
}

class Component {
  Component(this.slug, this.folder, Json data)
    : order = data['order'] as num,
      group = data['group'] as String,
      title = data['title'] as String,
      previewHeight = data['previewHeight'] as int?,
      phonePreviewHeight = data['phonePreviewHeight'] as int?,
      lookPreviewHeights = {
        for (final MapEntry(:key, :value)
            in ((data['lookPreviewHeights'] as Json?) ?? const {}).entries)
          key: (
            previewHeight: (value! as Json)['previewHeight'] as int?,
            phonePreviewHeight: value['phonePreviewHeight'] as int?,
          ),
      },
      align = data['align'] as String?,
      opens = data['opens'] as String?,
      openText = data['openText'] as String?,
      apart = data['apart'] as bool? ?? false,
      parameters = ((data['parameters'] as Json?) ?? const {})
          .cast<String, String>(),
      examples = (data['examples'] as Json).cast<String, String>(),
      examplesIn = {
        for (final MapEntry(:key, :value)
            in ((data['examplesIn'] as Json?) ?? const {}).entries)
          key: {...(value! as List).cast<String>()},
      },
      examplePreviewHeights = {
        for (final MapEntry(:key, :value)
            in ((data['examplePreviewHeights'] as Json?) ?? const {}).entries)
          key: (
            previewHeight: (value! as Json)['previewHeight'] as int?,
            phonePreviewHeight: value['phonePreviewHeight'] as int?,
          ),
      };

  final String slug;
  final Directory folder;
  final num order;
  final String group;
  final String title;
  final int? previewHeight;

  /// The preview's height at phone width: a phone's screen, so a field's touch menu opens below the field as it does
  /// on a phone.
  final int? phonePreviewHeight;

  /// A look's own heights where its example needs far more than the other looks', so theirs keep a frame that fits
  /// them. A height the look leaves out is the page's.
  final Map<String, ({int? previewHeight, int? phonePreviewHeight})>
  lookPreviewHeights;

  /// An example's own heights where it needs another room than the page's
  /// other examples. They hold in every look; `look/example` names one in one
  /// look.
  final Map<String, ({int? previewHeight, int? phonePreviewHeight})>
  examplePreviewHeights;

  /// 'center' for an example that stands in the middle of a frame of a set height; null: at its top, over the room for
  /// what opens.
  final String? align;

  /// How the part opens, for a part that does ('click' or 'hover'): its frame holds it open too, which
  /// site/tool/preview_fit_test.mjs checks.
  final String? opens;

  /// What the check types into the part's field when a click opens nothing (a combobox that suggests as you type).
  final String? openText;

  /// Whether its examples are loaded only once one is shown, for those built on a heavy package: a look's other previews
  /// don't wait for it.
  final bool apart;

  /// What a parameter is for in every look whose package has no comment on it: a function's, which Dart has no place for.
  final Map<String, String> parameters;

  /// The preview's height of [example] in [look].
  int? previewHeightIn(String look, String example) =>
      examplePreviewHeights['$look/$example']?.previewHeight ??
      examplePreviewHeights[example]?.previewHeight ??
      lookPreviewHeights[look]?.previewHeight ??
      previewHeight;

  /// The preview's height of [example] at phone width in [look].
  int? phonePreviewHeightIn(String look, String example) =>
      examplePreviewHeights['$look/$example']?.phonePreviewHeight ??
      examplePreviewHeights[example]?.phonePreviewHeight ??
      lookPreviewHeights[look]?.phonePreviewHeight ??
      phonePreviewHeight;

  /// The examples by name, each with its heading.
  final Map<String, String> examples;

  /// The looks that have an example, where only some do: for what the others'
  /// part can't do. The pages of the others don't speak of it.
  final Map<String, Set<String>> examplesIn;

  /// Those of [examples] that the page has in [look].
  Map<String, String> examplesFor(String look) => {
    for (final MapEntry(:key, :value) in examples.entries)
      if (examplesIn[key]?.contains(look) ?? true) key: value,
  };

  late final api = {
    for (final look in looks.keys)
      look: readJson(folder.uri.resolve('$look/api.json'), named),
  };

  /// Why [look] has no such [example] ("without" in its api.json); null: it
  /// has one.
  String? without(String look, String example) =>
      (api[look]!['without'] as Json?)?[example] as String?;
}

Map<String, Component> discoverComponents() {
  final root = Directory.fromUri(libraries.uri.resolve('components/'));
  final entries = <Component>[];
  final orders = <num>{};
  final slugPattern = RegExp(r'^[a-z][a-z0-9]*(-[a-z0-9]+)*$');
  for (final folder in root.listSync().whereType<Directory>()) {
    final slug = folder.uri.pathSegments.where((s) => s.isNotEmpty).last;
    final component = Component(
      slug,
      folder,
      readJson(folder.uri.resolve('component.json')),
    );
    if (!slugPattern.hasMatch(slug) ||
        component.examples.isEmpty ||
        !component.examples.keys.every(slugPattern.hasMatch)) {
      throw StateError(
        '$slug needs a component slug and example slugs in kebab-case',
      );
    }
    if (component.order < 1 || !orders.add(component.order)) {
      throw StateError(
        '$slug needs a unique positive checklist row number: ${component.order}',
      );
    }
    if (component.previewHeight case final height? when height <= 0) {
      throw StateError('$slug needs a positive previewHeight');
    }
    if (component.phonePreviewHeight case final height? when height <= 0) {
      throw StateError('$slug needs a positive phonePreviewHeight');
    }
    for (final MapEntry(key: example, value: own)
        in component.examplesIn.entries) {
      if (!component.examples.containsKey(example) ||
          example == component.examples.keys.first ||
          own.isEmpty ||
          !own.every(looks.containsKey)) {
        throw StateError(
          '$slug: examplesIn needs one of its examples, not the first, with looks of looks.json: $example',
        );
      }
    }
    if (component.align case final align? when align != 'center') {
      throw StateError('$slug: align is center or nothing: $align');
    }
    if (component.opens case final opens?
        when opens != 'click' && opens != 'hover') {
      throw StateError('$slug: opens is click or hover, not $opens');
    }
    if (component.openText != null &&
        (component.opens == null || component.openText!.isEmpty)) {
      throw StateError('$slug: openText needs opens and some text');
    }
    for (final MapEntry(key: look, value: own)
        in component.lookPreviewHeights.entries) {
      if (!looks.containsKey(look) ||
          (own.previewHeight == null && own.phonePreviewHeight == null) ||
          [
            own.previewHeight,
            own.phonePreviewHeight,
          ].any((height) => height != null && height <= 0)) {
        throw StateError(
          '$slug: lookPreviewHeights needs a look of looks.json with a positive previewHeight or phonePreviewHeight: $look',
        );
      }
    }
    for (final MapEntry(key: name, value: own)
        in component.examplePreviewHeights.entries) {
      final [...look, example] = name.split('/');
      if (!component.examples.containsKey(example) ||
          look.length > 1 ||
          !look.every(looks.containsKey) ||
          (own.previewHeight == null && own.phonePreviewHeight == null) ||
          [
            own.previewHeight,
            own.phonePreviewHeight,
          ].any((height) => height != null && height <= 0)) {
        throw StateError(
          '$slug: examplePreviewHeights needs one of its examples, or look/example, with a positive previewHeight or phonePreviewHeight: $name',
        );
      }
    }
    for (final entry in component.api.entries) {
      final config = entry.value;
      // Flutter's own libraries have their words here, a package of ours in its comments.
      bool named(Object? parameters) =>
          isReference(entry.key) ? parameters is Json : parameters is List;
      if (config.containsKey('gap')) {
        if (config.length == 1 &&
            config['gap'] is String &&
            (config['gap'] as String).trim().isNotEmpty) {
          continue;
        }
      } else if (config['widget'] is String && named(config['parameters'])) {
        final without = (config['without'] as Json?) ?? const {};
        if (without.length < component.examples.length &&
            without.entries.every(
              (e) =>
                  component.examples.containsKey(e.key) &&
                  e.value is String &&
                  (e.value! as String).trim().isNotEmpty,
            ) &&
            ((config['also'] as List?) ?? const []).every(
              (part) =>
                  part is Json &&
                  part['widget'] is String &&
                  named(part['parameters']),
            )) {
          continue;
        }
      }
      throw StateError(
        '$slug/${entry.key}/api.json needs widget and parameters, or a gap reason; '
        '"without" gives a reason for some of the examples, "also" more widgets with their parameters',
      );
    }
    entries.add(component);
  }
  if (entries.isEmpty) throw StateError('No components in ${root.path}');
  entries.sort((a, b) => a.order.compareTo(b.order));
  // The navigation heads each run of a group once: a group that comes back
  // after another would get a second heading, its parts split from their kin.
  final passed = <String>{};
  var current = '';
  for (final component in entries) {
    if (component.group == current) continue;
    if (!passed.add(component.group)) {
      throw StateError(
        '${component.slug} comes back to ${component.group} after another '
        'group: number it among the ${component.group} rows',
      );
    }
    current = component.group;
  }
  return {for (final component in entries) component.slug: component};
}

/// A part to use in place of another: its page, and when, in the words that follow its name.
typedef Instead = ({String slug, String line});

/// A component page's words (content.md): what the part is ([lead]), when to
/// use it and what to use in its place, and the page's sections by heading.
class PageWords {
  PageWords(this.lead, this.useIt, this.use, this.instead, this.sections);

  final String lead;

  /// "Use it", or "Use them" for a part whose name is a plural, such as Tabs.
  final String useIt;

  /// The words after it: "for a short note about one thing."
  final String use;
  final List<Instead> instead;
  final Map<String, String> sections;

  /// The sections that show no example of [component], in Markdown, each with its
  /// heading. They stand after the examples.
  Iterable<String> without(Component component) => [
    for (final MapEntry(key: heading, value: text) in sections.entries)
      if (heading != 'Shared behaviour' &&
          !component.examples.containsValue(heading))
        '## $heading\n\n$text',
  ];
}

final _pageWords = <String, PageWords>{};

PageWords pageWords(String slug) => _pageWords[slug] ??= () {
  final component = components[slug]!;
  final text = named(
    File.fromUri(component.folder.uri.resolve('content.md')).readAsStringSync(),
  );
  final parts = text.trim().split(RegExp(r'^## ', multiLine: true));
  final head = parts
      .removeAt(0)
      .split('\n')
      .skip(1)
      .join('\n')
      .trim()
      .split(RegExp(r'\n\n+'));
  final sections = {
    for (final part in parts)
      part.substring(0, part.indexOf('\n')): part
          .substring(part.indexOf('\n'))
          .trim(),
  };
  for (final heading in [...component.examples.values, 'Shared behaviour']) {
    if (sections[heading]?.isNotEmpty != true) {
      throw StateError(
        '$slug/content.md needs a nonempty "## $heading" section',
      );
    }
  }
  const useInstead = '**Use instead:**';
  final useIt = RegExp(r'^\*\*(Use (?:it|them))\*\* (.+)$');
  final at = head.indexWhere(useIt.hasMatch);
  if (at < 1) {
    throw StateError(
      '$slug/content.md says in a line what the part is, then in one that starts with "**Use it**" what it is for',
    );
  }
  var instead = <Instead>[];
  final rest = head.sublist(at + 1);
  if (rest.isNotEmpty) {
    if (rest.length != 2 || rest.first != useInstead) {
      throw StateError(
        '$slug/content.md: after "Use it" stands "$useInstead" and its list, or nothing',
      );
    }
    instead = [
      for (final line in rest.last.split('\n'))
        if (RegExp(r'^- \[(.+)\]\(\.\./([a-z0-9-]+)/\) (.+)$').firstMatch(line)
            case final m? when components[m[2]!]?.title == m[1])
          (slug: m[2]!, line: m[3]!)
        else
          throw StateError(
            '$slug/content.md: "$line" is not "- [Title](../component/) when to use it", with that component’s title',
          ),
    ];
    if (instead.length > 3 || instead.any((other) => other.slug == slug)) {
      throw StateError(
        '$slug/content.md names at most three other components to use instead',
      );
    }
  }
  return PageWords(
    head.take(at).join('\n\n'),
    useIt.firstMatch(head[at])![1]!,
    useIt.firstMatch(head[at])![2]!,
    instead,
    sections,
  );
}();

void write(File file, String content) {
  if (file.existsSync() && file.readAsStringSync() == content) return;
  file.parent.createSync(recursive: true);
  file.writeAsStringSync(content);
}

/// The components with a field to type in.
const _typedIn = {
  'combobox',
  'command-palette',
  'input-group',
  'mentions',
  'money-field',
  'multi-select',
  'number-field',
  'password-field',
  'phone-field',
  'search-field',
  'text-area',
  'text-field',
};

/// The components whose controls have corners, all of them in one of these.
const _cornered = {
  'accordion',
  'action-sheet',
  'badge',
  'banner',
  'board',
  'bottom-sheet',
  'button',
  'button-group',
  'calendar',
  'card',
  'chat-bubble',
  'checkbox',
  'checkbox-group',
  'chips',
  'code-block',
  'color-picker',
  'combobox',
  'command-palette',
  'data-table',
  'date-picker',
  'dialog',
  'grouped-list',
  'hover-card',
  'icon-button',
  'image-viewer',
  'input-group',
  'keyboard-key',
  'list-row',
  'media',
  'menu',
  'menu-bar',
  'money-field',
  'multi-select',
  'navigation-bar',
  'navigation-drawer',
  'navigation-rail',
  'number-field',
  'one-time-code',
  'pagination',
  'phone-field',
  'popover',
  'radio-group',
  'search-field',
  'segmented-control',
  'select',
  'side-sheet',
  'slide-to-confirm',
  'split-button',
  'stat-tile',
  'step-progress',
  'table',
  'tabs',
  'tag',
  'text-area',
  'text-field',
  'time-picker',
  'toast',
  'toggle-group',
  'toolbar',
  'tooltip',
  'tour',
};

/// The examples of some components in every look, for site/examples/test, which
/// runs without a browser: what adds files needs one.
class _TestExamples {
  _TestExamples(this.components);

  final Set<String> components;
  final imports = <String>[];

  /// A `PreviewLook` for each look.
  final looks = <String>[];

  final _builders = <String>[];

  void add(String look, String component, String example, String path) {
    if (!components.contains(component)) return;
    final name = '${look}_${imports.length}';
    imports.add("import '../$path' as $name;");
    _builders.add(
      "    '$component/$example': (_) => const $name.${titleCase(example)}(),",
    );
  }

  /// Ends the examples of [look], whose theme is in the library `look`.
  void close(String look, String name) {
    imports.add("import '../$look/theme.dart' as $look;");
    looks.addAll([
      "  '$look': PreviewLook('$name', $look.wrapLook, {",
      ..._builders,
      '  }),',
    ]);
    _builders.clear();
  }
}

/// Whether the documentation lets a reader change [look]'s corners.
bool _cornersMove(Json look) {
  final settings = File.fromUri(
    site.uri.resolve('study/${look['package']}/lib/design/settings.dart'),
  );
  return settings.existsSync() &&
      settings.readAsStringSync().contains(RegExp("id: '(corner|cut)'"));
}

/// Writes the example app's routes, for every look or for those of one build,
/// of which [some] can name a few.
void generateRoutes([String build = 'all', Set<String>? some]) {
  bool built(String id) =>
      (build == 'all' || examplesOf(looks[id]!) == build) &&
      (some == null || some.contains(id));
  final imports = <String>[];
  final loaders = <String>[];
  write(
    File.fromUri(libraries.uri.resolve('generated/studies.dart')),
    [
      '// Generated by site/tool/generate.dart.',
      "import 'package:flutter/widgets.dart';",
      "import 'package:stint_core/stint_core.dart';",
      for (final MapEntry(key: id, value: package) in studyPackages.entries)
        if (built(id))
          "import 'package:$package/$package.dart' deferred as $id;",
      '',
      '/// The looks whose phone is an Android one: "phone" in looks.json.',
      'const android = <String>{${[for (final id in studyPackages.keys)
        if (built(id) && looks[id]!['phone'] == 'android') "'$id'"].join(', ')}};',
      '',
      '/// The old names of styles that have a new one, by look: "renamedStyles" in',
      '/// looks.json.',
      'const renamedStyles = <String, Map<String, String>>{',
      for (final id in studyPackages.keys.where(built))
        if (looks[id]!['renamedStyles'] case final Json renamed)
          "  '$id': {${[for (final e in renamed.entries) "'${e.key}': '${e.value}'"].join(', ')}},",
      '};',
      '',
      'Future<Widget?> openStudy(String look, StintLaunch launch) async {',
      '  switch (look) {',
      for (final MapEntry(key: id, value: package) in studyPackages.entries)
        if (built(id)) ...[
          "    case '$id':",
          '      await $id.loadLibrary();',
          '      return $id.open${titleCase(package.replaceAll('_', '-'))}(launch);',
        ],
      '    default: return null;',
      '  }',
      '}',
      '',
    ].join('\n'),
  );
  // Every preset's whole code, for the analyzer to read as an app's.
  if (build == 'all') {
    for (final preset in presets.values.expand((l) => l).expand((l) => l)) {
      write(
        File.fromUri(libraries.uri.resolve('generated/presets/${preset.file}')),
        preset.code,
      );
    }
  }
  final typed = _TestExamples(_typedIn), cornered = _TestExamples(_cornered);
  // A file's example calls the browser, which a test hasn't.
  final all = _TestExamples({...components.keys}..remove('file-upload'));
  final fonts = <String>[];
  final styleFonts = <String>[];
  for (final MapEntry(key: id, value: look) in looks.entries) {
    if (!built(id)) continue;
    final exampleImports = <String>[];
    final builders = <String>[];
    final cornersMove = _cornersMove(look);
    for (final MapEntry(key: slug, value: component) in components.entries) {
      final config = component.api[id]!;
      if (config.containsKey('gap')) continue;
      for (final example in component.examplesFor(id).keys) {
        if (component.without(id, example) != null) continue;
        final alias = 'example${builders.length}';
        final path = sourcePath(id, slug, example);
        if (!File.fromUri(libraries.uri.resolve(path)).existsSync()) {
          throw StateError('Missing example $path');
        }
        final apart = component.apart;
        exampleImports.add(
          "import '../$path' ${apart ? 'deferred ' : ''}as $alias;",
        );
        final name = '$alias.${titleCase(example)}';
        builders.add(
          apart
              ? "    '$slug/$example': (_) => LoadedExample($alias.loadLibrary, (_) => $name()),"
              : "    '$slug/$example': (_) => const $name(),",
        );
        typed.add(id, slug, example, path);
        if (cornersMove) cornered.add(id, slug, example, path);
        all.add(id, slug, example, path);
      }
    }
    // What PreviewLook has a default for, where this look differs.
    final options = [
      if (look['toEdges'] case final List<Object?> slugs)
        ", toEdges: const {${[for (final slug in slugs) "'$slug'"].join(', ')}}",
      if (look['phone'] == 'android') ', android: true',
      if (look['styleFonts'] != null) ', styleFonts: siteStyleFonts',
    ].join();
    write(
      File.fromUri(libraries.uri.resolve('generated/$id.dart')),
      [
        '// Generated by site/tool/generate.dart.',
        "import '../preview_look.dart';",
        "import '../$id/theme.dart';",
        ...exampleImports,
        '',
        'Future<PreviewLook> load() async {',
        "  await ${look['fontLoader']}();",
        "  return PreviewLook('${look['name']}', wrapLook, {",
        ...builders,
        '  }$options);',
        '}',
        '',
      ].join('\n'),
    );
    typed.close(id, look['name'] as String);
    if (cornersMove) cornered.close(id, look['name'] as String);
    all.close(id, look['name'] as String);
    fonts.add("  '$id': $id.${look['fontLoader']},");
    if (look['styleFonts'] != null) {
      styleFonts.add("  '$id': $id.siteStyleFonts,");
    }
    imports.add("import 'generated/$id.dart' deferred as $id;");
    loaders.add(
      "  '$id': () async {\n    await $id.loadLibrary();\n    return $id.load();\n  },",
    );
  }
  write(
    File.fromUri(libraries.uri.resolve('main.dart')),
    [
      '// Generated by site/tool/generate.dart.',
      "import 'preview_app.dart';",
      "import 'preview_look.dart';",
      "import 'study_app.dart' deferred as study;",
      ...imports,
      '',
      'Future<void> main() async {',
      "  final look = Uri.base.queryParameters['stint'];",
      '  if (look != null) {',
      '    await study.loadLibrary();',
      '    study.runStudy(look);',
      '    return;',
      '  }',
      '  runPreview(<String, Future<PreviewLook> Function()>{',
      ...loaders,
      '  });',
      '}',
      '',
    ].join('\n'),
  );
  write(
    File.fromUri(libraries.uri.resolve('generated/typed.dart')),
    [
      '// Generated by site/tool/generate.dart.',
      "import 'package:stint_core/stint_core.dart' show StyleFonts;",
      '',
      "import '../preview_look.dart';",
      ...typed.imports,
      '',
      '/// Each look with the examples of the components a reader types in.',
      'final typedExamples = <String, PreviewLook>{',
      ...typed.looks,
      '};',
      '',
      '/// What loads the fonts of each look before one of its previews is shown.',
      'final fontLoaders = <String, Future<void> Function()>{',
      ...fonts,
      '};',
      '',
      "/// The typefaces of each look's styles, where they have some.",
      'final styleFonts = <String, StyleFonts>{',
      ...styleFonts,
      '};',
      '',
    ].join('\n'),
  );
  write(
    File.fromUri(libraries.uri.resolve('generated/cornered.dart')),
    [
      '// Generated by site/tool/generate.dart.',
      "import '../preview_look.dart';",
      ...cornered.imports,
      '',
      '/// The looks whose corners a reader can change, each with the examples of the',
      '/// components whose controls have some.',
      'final corneredExamples = <String, PreviewLook>{',
      ...cornered.looks,
      '};',
      '',
    ].join('\n'),
  );
  write(
    File.fromUri(libraries.uri.resolve('generated/all.dart')),
    [
      '// Generated by site/tool/generate.dart.',
      "import '../preview_look.dart';",
      ...all.imports,
      '',
      '/// Each look with the examples of every component.',
      'final allExamples = <String, PreviewLook>{',
      ...all.looks,
      '};',
      '',
    ].join('\n'),
  );
  final names = {
    'studies.dart',
    'typed.dart',
    'cornered.dart',
    'all.dart',
    for (final id in looks.keys) '$id.dart',
  };
  final generated = Directory.fromUri(libraries.uri.resolve('generated/'));
  for (final file in generated.listSync().whereType<File>()) {
    if (!names.contains(file.uri.pathSegments.last) &&
        file.readAsStringSync().startsWith(
          '// Generated by site/tool/generate.dart.',
        )) {
      file.deleteSync();
    }
  }
}

String nav(String current, String root) {
  final result = StringBuffer();
  String selected(String slug) => slug == current ? ' aria-current="page"' : '';
  result.write(
    '<section class="nav-group"><h3>Start here</h3>'
    '<a data-follow-look href="$root"${selected('home')}>Overview</a>'
    '<a href="${root}presets/"${selected('presets')}>Presets</a>'
    '<a data-follow-look href="${root}stint/"${selected('stint')}>Stint team planner</a>'
    '<a class="in-menu" href="$repository">GitHub <span aria-hidden="true">↗</span></a></section>',
  );
  var previous = '';
  for (final MapEntry(key: slug, value: component) in components.entries) {
    final group = component.group;
    if (group != previous) {
      if (previous.isNotEmpty) result.write('</section>');
      result.write('<section class="nav-group"><h3>${escape(group)}</h3>');
      previous = group;
    }
    result.write(
      '<a data-component="$slug" href="$root$slug/"${selected(slug)}>${escape(component.title)}</a>',
    );
  }
  String lookLinks(LookGroup group) => [
    for (final MapEntry(key: id, value: look) in group.looks)
      '<a href="${root}looks/$id/"${selected('looks/$id')}>${escape(look['name'])}</a>',
  ].join();
  result.write('</section><section class="nav-group"><h3>Design systems</h3>');
  for (final group in lookGroups) {
    result.write(
      '<div class="nav-part"><h4>${escape(group.name)}</h4>${lookLinks(group)}</div>',
    );
  }
  result.write(
    '</section><section class="nav-group"><h3>${escape(referenceGroup.name)}</h3>${lookLinks(referenceGroup)}</section>',
  );
  return result.toString();
}

/// An example of [slug] in the look [id] as a reader runs it: its file, and a
/// main function with the look's own app widget.
({String path, String code}) exampleSource(
  String id,
  String slug,
  String example,
) {
  final look = looks[id]!;
  final path = sourcePath(id, slug, example);
  final source = File.fromUri(libraries.uri.resolve(path)).readAsStringSync();
  final home = 'Center(child: ${titleCase(example)}())';
  return (
    path: path,
    code: [
      source.trimRight(),
      '',
      'void main() => runApp(',
      ...switch (look['reference']) {
        // Flutter's own libraries: the app and page a Flutter developer
        // starts from.
        'Material' => [
          '  const MaterialApp(',
          '    home: Scaffold(body: $home),',
        ],
        'Cupertino' => [
          '  const CupertinoApp(',
          '    home: CupertinoPageScaffold(child: $home),',
        ],
        _ => [
          "  const ${(look['theme'] as String).replaceAll('ThemeData', 'App')}(",
          if (id == 'ledger') "    currency: 'USD',",
          '    home: $home,',
        ],
      },
      '  ),',
      ');',
    ].join('\n'),
  );
}

/// The page on pub.dev of the widget or function that [entry], a component's
/// api.json, names.
String apiReference(Json look, Json entry) {
  final widget = entry['widget'] as String;
  final package = look['package'] as String;
  final library = entry['library'] as String? ?? package;
  final suffix = widget.startsWith(RegExp('[A-Z]')) ? '-class.html' : '.html';
  return 'https://pub.dev/documentation/$package/latest/${entry['apiPath'] ?? '$library/${widget.contains('.') ? '${widget.replaceAll('.', '/')}.html' : '$widget$suffix'}'}';
}

/// Why the look [id] has no such part, or no such example.
String gapText(String id, String reason) =>
    '<p class="gap">${escape(gapWords(id, reason))}</p>';

String gapWords(String id, String reason) =>
    isReference(id) ? reason : 'Not in ${looks[id]!['name']}: $reason';

String bodyFor(String id, String slug, Component component, PageWords words) {
  final prose = words.sections;
  final look = looks[id]!;
  final entry = component.api[id]!;
  if (entry['gap'] case final String reason) return gapText(id, reason);
  final result = StringBuffer();
  for (final MapEntry(key: example, value: heading)
      in component.examplesFor(id).entries) {
    if (component.without(id, example) case final reason?) {
      result.write('''
<section class="without" id="$example">
  <div class="section-title"><h2>${escape(heading)}</h2><a class="permalink" href="#$example" aria-label="Link to ${escape(heading)}">#</a></div>
  ${gapText(id, reason)}
</section>
''');
      continue;
    }
    final keyboardNote = noteFor(entry, example);
    final (:path, code: source) = exampleSource(id, slug, example);
    final code = highlight.parse(source, language: 'dart').toHtml();
    result.write('''
<section class="example" id="$example" data-example="$example">
  <div class="section-title"><h2>${escape(heading)}</h2><a class="permalink" href="#$example" aria-label="Link to ${escape(heading)}">#</a></div>
  ${html(prose[heading]!)}
  <p class="keyboard-note"${keyboardNote == null ? ' hidden' : ''}>${inlineCode(keyboardNote ?? '')}</p>
  <div class="workbench">
    <div class="example-tabs" role="tablist" aria-label="${escape(heading)} example">
      <button type="button" role="tab" id="$example-preview-tab" aria-selected="true" aria-controls="$example-preview">Preview</button>
      <button type="button" role="tab" id="$example-code-tab" aria-selected="false" aria-controls="$example-code" tabindex="-1">Code</button>
    </div>
    <div role="tabpanel" id="$example-preview" aria-labelledby="$example-preview-tab">
    <div class="tools" aria-label="Preview settings">
      ${frameButtons('Frame width', id, desktopPressed: true)}
      <div class="environment">
        <button type="button" data-setting="theme" aria-label="Dark theme" aria-pressed="false"><span aria-hidden="true" class="sun"></span><span data-value>Light</span></button>
        <button type="button" data-setting="dir" aria-label="Right-to-left direction" aria-pressed="false"><span data-value>LTR</span></button>
        <button type="button" data-setting="scale" aria-label="Double text size" aria-pressed="false"><span aria-hidden="true" class="type-icon">Aa</span><span data-value>100%</span></button>
      </div>
    </div>
    <div class="stage"><div class="viewport"${component.previewHeightIn(id, example) == null ? '' : ' data-height="${component.previewHeightIn(id, example)}"'}${component.phonePreviewHeightIn(id, example) == null ? '' : ' data-phone-height="${component.phonePreviewHeightIn(id, example)}"'}${component.align == null ? '' : ' data-align="${component.align}"'}><div class="frame"><iframe loading="lazy" title="${escape(look['name'])} ${escape(component.title)} interactive example"></iframe></div></div></div>
    <div class="caption"><span><i class="status-dot" aria-hidden="true"></i>Flutter preview <span class="frame-size"></span></span><a class="open-preview" target="_blank" rel="noopener">Open preview <span aria-hidden="true">↗</span></a></div>
    </div>
    <div class="source" role="tabpanel" id="$example-code" aria-labelledby="$example-code-tab" hidden>
      <div class="source-head"><span class="filename"><span>${escape(path.substring(0, path.lastIndexOf('/') + 1))}</span>${escape(path.split('/').last)}</span><button type="button" class="copy">Copy code</button></div>
      <pre tabindex="0" aria-label="Dart source"><code>$code</code></pre>
    </div>
  </div>
</section>
''');
  }
  words.without(component).map(wordsSection).forEach(result.write);
  for (final (i, part) in apiParts(entry).indexed) {
    final params = parametersOf(id, component, part);
    final widget = part['widget'] as String;
    final reference = apiReference(look, part);
    result.write('''
<section class="reference" id="parameters${i == 0 ? '' : '-${i + 1}'}">
  <div class="section-title"><h2>${i == 0 ? 'Parameters' : 'Parameters of ${escape(widget)}'}</h2><a class="api" href="${escape(reference)}">$widget API ↗</a></div>
  <dl>${params.entries.map((p) => '<div><dt><code>${wordsApart(p.key)}</code></dt><dd>${inlineCode(p.value)}</dd></div>').join()}</dl>
</section>''');
  }
  return result.toString();
}

/// A name in Dart that a narrow column breaks before a word of it, not inside
/// one: onFollowing, Changed.
String wordsApart(String name) =>
    escape(name).replaceAll(RegExp('(?<=[a-z0-9])(?=[A-Z])'), '<wbr>');

/// The look's note to [example]: its keyboardNote, one for every example or a
/// map from an example to its own.
String? noteFor(Json entry, String example) => switch (entry['keyboardNote']) {
  final Json notes => notes[example] as String?,
  final note => note as String?,
};

/// The widgets a component's page lists the parameters of: the one its
/// api.json names, and those under "also".
List<Json> apiParts(Json entry) => [
  entry,
  ...((entry['also'] as List?) ?? const []).cast<Json>(),
];

/// When to use a component, and what to use in its place.
String whenToUse(PageWords words, String root) {
  final others = [
    for (final other in words.instead)
      '<li><a data-component="${other.slug}" href="$root${other.slug}/">${escape(components[other.slug]!.title)}</a> ${escape(other.line)}</li>',
  ].join();
  return '<div class="when"><p><strong>${words.useIt}</strong> <span>${escape(words.use)}</span></p>'
      '${others.isEmpty ? '' : '<div><strong id="use-instead">Use instead</strong><ul aria-labelledby="use-instead">$others</ul></div>'}</div>';
}

void renderComponent(String slug, String root, String relativeFile) {
  final component = components[slug]!;
  final words = pageWords(slug);
  final defaultLook = looks.keys.first;
  final bodies = {
    for (final id in looks.keys) id: bodyFor(id, slug, component, words),
  };
  for (final entry in bodies.entries) {
    write(
      File.fromUri(output.uri.resolve('$slug/parts/${entry.key}.html')),
      entry.value,
    );
  }
  // The page itself carries the first look; `<slug>/<look>/` carries each
  // look in full, so a reader without JavaScript (or a fetch of the page)
  // reaches every look's code and parameters.
  void page(String id, String root, String file, {required bool own}) {
    final lookLinks = [
      for (final group in [...lookGroups, referenceGroup])
        '<br>${escape(group.name)}: ${[for (final MapEntry(key: other, value: look) in group.looks) '<a href="$root$slug/$other/"${other == id ? ' aria-current="page"' : ''}>${escape(look['name'])}</a>'].join(', ')}',
    ].join();
    final fragment = fill(componentTemplate, {
      'root': root,
      'slug': slug,
      'title': escape(component.title),
      'group': escape(component.group),
      'lead': html(words.lead),
      'when': whenToUse(words, root),
      'pageText': pageText(root, textPath(slug, own ? id : null)),
      'lookPicker': lookPicker('look', selected: id),
      'styleRows':
          chipRow('label-style', 'Style', 'preset', link: presetLink(root)) +
          chipRow('label-palette', 'Palette', 'palette') +
          adjustSection(
            folded: true,
            opens: component.opens != null || component.group == 'Overlays',
          ),
      'firstLook': id,
      'firstLookName': escape(looks[id]!['name']),
      'firstLookPackage': looks[id]!['package'],
      'own': own ? ' data-own' : '',
      'lookLinks': lookLinks,
      'body': bodies[id]!,
      'behaviour': html(words.sections['Shared behaviour']!),
    });
    pageFile(
      file,
      root: root,
      slug: slug,
      title: own
          ? '${component.title} in ${looks[id]!['name']}'
          : component.title,
      description: plainText(words.lead),
      content: fragment,
      files: ['adjust.js', 'site.js'],
    );
    componentText(slug, words, id, own: own);
  }

  page(defaultLook, root, relativeFile, own: false);
  for (final id in looks.keys) {
    page(id, '$root../', '$slug/$id/index.html', own: true);
  }
}

/// Writes the example app's routes, and the site's pages into a directory.
/// `--routes examples-wasm` writes the routes alone, for the looks of that
/// build; `--routes all`, for every look; with `--looks a,b`, for these of them.
/// `--pages` after the directory writes the pages alone.
Future<void> main(List<String> args) async {
  switch (args) {
    case ['--routes', final build]:
      return generateRoutes(build);
    case ['--routes', final build, '--looks', final some]:
      return generateRoutes(build, some.split(',').toSet());
  }
  output = args.isEmpty
      ? Directory.fromUri(site.parent.uri.resolve('build/site/docs/'))
      : Directory(args.first);
  final timer = Stopwatch()..start();
  await readComments();
  if (!args.contains('--pages')) generateRoutes();
  final assets = Directory.fromUri(output.uri.resolve('assets/'))
    ..createSync(recursive: true);
  final own = Directory.fromUri(site.uri.resolve('assets/'));
  for (final file in own.listSync(recursive: true).whereType<File>()) {
    final copy = File.fromUri(
      assets.uri.resolve(file.uri.path.substring(own.uri.path.length)),
    )..parent.createSync(recursive: true);
    file.copySync(copy.path);
  }
  for (final asset in pageFiles) {
    final text = File.fromUri(site.uri.resolve('tool/$asset'))
        .readAsStringSync()
        .replaceAllMapped(
          RegExp(r'url\("(assets/[^"?]+)"\)'),
          (match) => 'url("${versioned(match[1]!)}")',
        );
    write(
      File.fromUri(output.uri.resolve(asset)),
      lookScripts.contains(asset) ? withLookAppearances(text) : text,
    );
  }
  for (final slug in components.keys) {
    renderComponent(slug, '../', '$slug/index.html');
  }
  renderDirectories();
  renderPresets();
  renderStint();
  renderAdjust();
  renderDiscontinued();
  renderNotFound();
  llmsText();
  stdout.writeln(
    '${components.length} component pages, ${looks.length} looks, ${timer.elapsedMilliseconds} ms',
  );
}

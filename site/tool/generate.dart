import 'dart:convert';
import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart' show parseString;
import 'package:analyzer/dart/ast/ast.dart'
    show FunctionDeclaration, TopLevelVariableDeclaration;
import 'package:highlight/highlight.dart' show highlight;
import 'package:markdown/markdown.dart' as markdown;

import 'version.dart';

part 'pages.dart';
part 'preset_samples.dart';
part 'texts.dart';

typedef Json = Map<String, dynamic>;

final site = File.fromUri(Platform.script).parent.parent;
late final Directory output;
final libraries = Directory.fromUri(site.uri.resolve('examples/lib/'));
final looks = readJson(site.uri.resolve('looks.json')).cast<String, Json>();

/// Looks listed together: what the group is called, what it is good for, and
/// its looks.
typedef LookGroup = ({
  String id,
  String name,
  String line,
  List<MapEntry<String, Json>> looks,
});

/// The design systems of this collection in their groups (look_groups.json),
/// the order every list of them on the site has.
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
      ],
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

/// Each of [samples], set in lines of at most [sampleWidth] characters where
/// Dart lets it.
Map<String, String> setSamples(Map<String, String> samples) {
  final folder = Directory.systemTemp.createTempSync('site-samples');
  try {
    final files = {
      for (final (index, id) in samples.keys.indexed)
        id: File.fromUri(folder.uri.resolve('$index.dart')),
    };
    for (final MapEntry(key: id, value: file) in files.entries) {
      file.writeAsStringSync(
        '// dart format width=$sampleWidth\n${samples[id]}\n',
      );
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

String escape(String value) => const HtmlEscape().convert(value);
String inlineCode(String value) => escape(
  value,
).replaceAllMapped(RegExp(r'`([^`]+)`'), (match) => '<code>${match[1]}</code>');
String html(String source) => markdown.markdownToHtml(
  source,
  inlineSyntaxes: [],
  extensionSet: markdown.ExtensionSet.gitHubFlavored,
);
String titleCase(String slug) =>
    slug.split('-').map((w) => w[0].toUpperCase() + w.substring(1)).join();
String sourcePath(String look, String component, String example) =>
    "components/$component/$look/${example.replaceAll('-', '_')}.dart";

Json readJson(Uri uri) {
  final file = File.fromUri(uri);
  if (!file.existsSync()) throw StateError('Missing ${file.path}');
  return jsonDecode(file.readAsStringSync()) as Json;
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
    : order = data['order'] as int,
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
      opens = data['opens'] as String?,
      openText = data['openText'] as String?,
      examples = (data['examples'] as Json).cast<String, String>();

  final String slug;
  final Directory folder;
  final int order;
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

  /// How the part opens, for a part that does ('click' or 'hover'): its frame holds it open too, which
  /// site/tool/preview_fit_test.mjs checks.
  final String? opens;

  /// What the check types into the part's field when a click opens nothing (a combobox that suggests as you type).
  final String? openText;

  /// The preview's height in [look].
  int? previewHeightIn(String look) =>
      lookPreviewHeights[look]?.previewHeight ?? previewHeight;

  /// The preview's height at phone width in [look].
  int? phonePreviewHeightIn(String look) =>
      lookPreviewHeights[look]?.phonePreviewHeight ?? phonePreviewHeight;
  final Map<String, String> examples;
  late final api = {
    for (final look in looks.keys)
      look: readJson(folder.uri.resolve('$look/api.json')),
  };
}

Map<String, Component> discoverComponents() {
  final root = Directory.fromUri(libraries.uri.resolve('components/'));
  final entries = <Component>[];
  final orders = <int>{};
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
    for (final entry in component.api.entries) {
      final config = entry.value;
      if (config.containsKey('gap')) {
        if (config.length == 1 &&
            config['gap'] is String &&
            (config['gap'] as String).trim().isNotEmpty) {
          continue;
        }
      } else if (config['widget'] is String && config['parameters'] is Json) {
        continue;
      }
      throw StateError(
        '$slug/${entry.key}/api.json needs widget and parameters, or a gap reason',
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
}

final _pageWords = <String, PageWords>{};

PageWords pageWords(String slug) => _pageWords[slug] ??= () {
  final component = components[slug]!;
  final text = File.fromUri(component.folder.uri.resolve('content.md'))
      .readAsStringSync();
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

/// Writes the example app's routes, for every look or for those of one build.
void generateRoutes([String build = 'all']) {
  bool built(String id) => build == 'all' || examplesOf(looks[id]!) == build;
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
  for (final MapEntry(key: id, value: look) in looks.entries) {
    if (!built(id)) continue;
    final exampleImports = <String>[];
    final builders = <String>[];
    for (final MapEntry(key: slug, value: component) in components.entries) {
      final config = component.api[id]!;
      if (config.containsKey('gap')) continue;
      for (final example in component.examples.keys) {
        final alias = 'example${builders.length}';
        final path = sourcePath(id, slug, example);
        if (!File.fromUri(libraries.uri.resolve(path)).existsSync()) {
          throw StateError('Missing example $path');
        }
        exampleImports.add("import '../$path' as $alias;");
        builders.add(
          "    '$slug/$example': (_) => const $alias.${titleCase(example)}(),",
        );
      }
    }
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
        '  });',
        '}',
        '',
      ].join('\n'),
    );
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
  final names = {'studies.dart', for (final id in looks.keys) '$id.dart'};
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

String bodyFor(
  String id,
  String slug,
  Component component,
  Map<String, String> prose,
) {
  final look = looks[id]!;
  final entry = component.api[id]!;
  if (entry['gap'] case final String reason) {
    return isReference(id)
        ? '<p class="gap">${escape(reason)}</p>'
        : '<p class="gap">Not in ${escape(look['name'])}: ${escape(reason)}</p>';
  }
  final keyboardNote = entry['keyboardNote'] as String?;
  final result = StringBuffer();
  for (final MapEntry(key: example, value: heading)
      in component.examples.entries) {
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
      ${frameButtons('Frame width', desktopPressed: true)}
      <div class="environment">
        <button type="button" data-setting="theme" aria-label="Dark theme" aria-pressed="false"><span aria-hidden="true" class="sun"></span><span data-value>Light</span></button>
        <button type="button" data-setting="dir" aria-label="Right-to-left direction" aria-pressed="false"><span data-value>LTR</span></button>
        <button type="button" data-setting="scale" aria-label="Double text size" aria-pressed="false"><span aria-hidden="true" class="type-icon">Aa</span><span data-value>100%</span></button>
      </div>
    </div>
    <div class="stage"><div class="viewport"${component.previewHeightIn(id) == null ? '' : ' data-height="${component.previewHeightIn(id)}"'}${component.phonePreviewHeightIn(id) == null ? '' : ' data-phone-height="${component.phonePreviewHeightIn(id)}"'}><div class="frame"><iframe loading="lazy" title="${escape(look['name'])} ${escape(component.title)} interactive example"></iframe></div></div></div>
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
  final params = entry['parameters'] as Json;
  final widget = entry['widget'] as String;
  final reference = apiReference(look, entry);
  result.write('''
<section class="reference" id="parameters">
  <div class="section-title"><h2>Parameters</h2><a class="api" href="${escape(reference)}">$widget API ↗</a></div>
  <dl>${params.entries.map((p) => '<div><dt><code>${escape(p.key)}</code></dt><dd>${inlineCode(p.value)}</dd></div>').join()}</dl>
</section>''');
  return result.toString();
}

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
    for (final id in looks.keys)
      id: bodyFor(id, slug, component, words.sections),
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
          chipRow('label-style', 'Style', 'preset') +
          chipRow('label-palette', 'Palette', 'palette'),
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
      script: 'site.js',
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
/// build; `--routes all`, for every look.
void main(List<String> args) {
  if (args case ['--routes', final build]) {
    generateRoutes(build);
    return;
  }
  output = args.isEmpty
      ? Directory.fromUri(site.parent.uri.resolve('build/site/docs/'))
      : Directory(args.single);
  final timer = Stopwatch()..start();
  generateRoutes();
  final assets = Directory.fromUri(output.uri.resolve('assets/'))
    ..createSync(recursive: true);
  for (final file in Directory.fromUri(
    site.uri.resolve('assets/'),
  ).listSync().whereType<File>()) {
    file.copySync(
      File.fromUri(assets.uri.resolve(file.uri.pathSegments.last)).path,
    );
  }
  for (final asset in pageFiles) {
    write(
      File.fromUri(output.uri.resolve(asset)),
      File.fromUri(site.uri.resolve('tool/$asset'))
          .readAsStringSync()
          .replaceAllMapped(
            RegExp(r'url\("(assets/[^"?]+)"\)'),
            (match) => 'url("${versioned(match[1]!)}")',
          ),
    );
  }
  for (final slug in components.keys) {
    renderComponent(slug, '../', '$slug/index.html');
  }
  renderDirectories();
  renderStint();
  renderNotFound();
  llmsText();
  stdout.writeln(
    '${components.length} component pages, ${looks.length} looks, ${timer.elapsedMilliseconds} ms',
  );
}

part of 'generate.dart';

// Every page as text: Markdown that stands by itself, for a reader who hands a page to a coding agent or keeps it as
// a note. It is made from what the page is made from, so the two never differ, and its links are whole addresses.

/// The address, under docs/, of the text of the page [slug], or of that page in a [look]: the page's own address with
/// `.md` in place of its last slash.
String textPath(String slug, [String? look]) =>
    look == null ? '$slug.md' : '$slug/$look.md';

String textLink(String name, String path) => '[$name]($docsUrl$path)';

/// Writes a page's text: its parts, each apart from the next by an empty line.
void textFile(String path, List<String?> parts) => write(
  File.fromUri(output.uri.resolve(path)),
  '${parts.nonNulls.map((part) => part.trim()).where((part) => part.isNotEmpty).join('\n\n')}\n',
);

String codeBlock(String code, [String language = 'dart']) =>
    '```$language\n${code.trim()}\n```';

String nameOf(String look) => looks[look]!['name'] as String;

/// What a look's package says of itself on pub.dev, on one line. Flutter's own libraries have no line of ours.
String? lookLine(String look) {
  if (isReference(look)) return null;
  final root = packageRoots[looks[look]!['package']];
  if (root == null) return null;
  final pubspec = File.fromUri(root.resolve('pubspec.yaml')).readAsStringSync();
  final line = RegExp(
    r'^description: *(?:[>|]-?\n)?((?:.+)(?:\n +.+)*)',
    multiLine: true,
  ).firstMatch(pubspec)?[1]?.replaceAll(RegExp(r'\s+'), ' ').trim();
  final quoted = RegExp(r'''^(["'])(.*)\1$''').firstMatch(line ?? '');
  return quoted?[2] ?? line;
}

/// The Flutter version a look's package needs and the platforms it runs on, as its README says.
String? lookNeeds(String look) {
  final root = packageRoots[looks[look]!['package']];
  if (root == null) return null;
  final readme = File.fromUri(root.resolve('README.md'));
  if (!readme.existsSync()) return null;
  return RegExp(r'^It needs Flutter (?:.+\n)+', multiLine: true)
      .firstMatch('${readme.readAsStringSync()}\n')?[0]
      ?.trim()
      .replaceAll('\n', ' ');
}

/// When to use a part, and what to use in its place, each a link to that part's text in the same [look].
String useText(PageWords words, String? look) => [
  '**${words.useIt}** ${words.use}',
  if (words.instead.isNotEmpty)
    [
      '**Use instead:**\n',
      for (final other in words.instead)
        '- ${textLink(components[other.slug]!.title, textPath(other.slug, look))} ${other.line}',
    ].join('\n'),
].join('\n\n');

/// A component's page as text in the look [id]: at the look's own address, or, for the page without a look, with the
/// first look's code and the way to the others.
void componentText(
  String slug,
  PageWords words,
  String id, {
  required bool own,
}) {
  final component = components[slug]!;
  final look = looks[id]!;
  final name = nameOf(id);
  final entry = component.api[id]!;
  final package = look['package'] as String;
  final others = [
    for (final group in [...lookGroups, referenceGroup])
      for (final other in group.looks)
        if (other.key != id)
          textLink(nameOf(other.key), textPath(slug, other.key)),
  ].join(', ');
  textFile(textPath(slug, own ? id : null), [
    own ? '# ${component.title} in $name' : '# ${component.title}',
    words.lead,
    useText(words, own ? id : null),
    own
        ? 'Package: [`$package`](https://pub.dev/packages/$package), added with `flutter pub add $package`. Setup, styles and palettes: ${textLink(name, textPath('looks', id))}.'
        : 'The code and the parameters below are those of ${textLink(name, textPath('looks', id))}, package [`$package`](https://pub.dev/packages/$package), added with `flutter pub add $package`. The same page in another design system: $others.',
    if (entry['gap'] case final String reason) ...[
      '## ${component.examples.values.first}',
      gapWords(id, reason),
    ] else ...[
      for (final MapEntry(key: example, value: heading)
          in component.examplesFor(id).entries) ...[
        '## $heading',
        if (component.without(id, example) case final reason?)
          gapWords(id, reason)
        else ...[
          noteFor(entry, example),
          codeBlock(exampleSource(id, slug, example).code),
        ],
      ],
      ...words.without(component),
      for (final (i, part) in apiParts(entry).indexed) ...[
        i == 0 ? '## Parameters' : '## Parameters of ${part['widget']}',
        [
          for (final p in parametersOf(id, component, part).entries)
            '- `${p.key}`: ${p.value}',
        ].join('\n'),
        'API: [${part['widget']}](${apiReference(look, part)})',
      ],
    ],
    '## Shared behaviour',
    words.sections['Shared behaviour'],
  ]);
}

/// [words] of the page at [page], such as `looks/fluent2/`, with whole addresses in place of the links from page to
/// page. A link to a page that is there as text leads to its text.
String wholeLinks(String words, String page) =>
    words.replaceAllMapped(RegExp(r'\]\(((?:\.\./|[a-z])[^):]*)\)'), (match) {
      final docs = Uri.parse(docsUrl);
      final to = docs.resolve(page).resolve(match[1]!);
      final path = to.path.replaceFirst(docs.path, '');
      final text = switch (path.split('/')) {
        ['stint', ''] => null,
        ['looks', final look, ''] when looks.containsKey(look) => textPath(
          'looks',
          look,
        ),
        ['looks', final look, final guide, '']
            when guidesOf(look).any((other) => other.slug == guide) =>
          'looks/$look/$guide.md',
        [final slug, final look, '']
            when components.containsKey(slug) && looks.containsKey(look) =>
          textPath(slug, look),
        _ => throw StateError('$page links to ${match[1]}, no page'),
      };
      return '](${text == null ? to : docs.resolve(text)})';
    });

/// How a coding agent gets the skill of the look [id], where its package has one.
List<String> skillText(String id) => [
  if (skillOf(id) case final skill?) ...[
    skillWords,
    codeBlock(skillCommand(skill), 'sh'),
    skillHint,
  ],
];

/// A look's page as text: how to add its package, a first app, and its styles, palettes and parts by name.
void lookText(String id) {
  final look = looks[id]!;
  final name = nameOf(id);
  final package = look['package'] as String;
  final parts = [
    for (final component in components.values)
      if (!component.api[id]!.containsKey('gap')) '`${component.slug}`',
  ].join(', ');
  final partsText = [
    '## Components',
    'The text of each, with its code in $name, is at `$docsUrl<component>/$id.md`. In place of `<component>` stands one of: $parts.',
  ];
  if (look['reference'] case final String reference) {
    textFile(textPath('looks', id), [
      '# $name',
      'Flutter’s own $reference library, `$package`, shown beside the design systems for comparison.',
      ...partsText,
    ]);
    return;
  }
  final styles = (look['styles'] as Json).cast<String, String>();
  final palettes = (look['paletteOptions'] as List).cast<Json>();
  final recipes = (look['recipeSources'] as Json).cast<String, String>();
  final code = '${docsUrl}looks/$id/code/';
  final folder = Directory.fromUri(
    site.uri.resolve('study/$package/lib/design/'),
  );
  final group = lookGroups.firstWhere(
    (group) => group.looks.any((other) => other.key == id),
  );
  final preset = styles.keys.skip(1).firstOrNull;
  String recipeLinks(Iterable<String> files) =>
      files.map((file) => '[`$file`]($code$file)').join(', ');
  textFile(textPath('looks', id), [
    '# $name',
    lookOpening(id),
    '${group.name}: ${group.line[0].toLowerCase()}${group.line.substring(1)}',
    lookNote(id),
    [
      '- Package: [`$package`](https://pub.dev/packages/$package)',
      '- Source: [packages/$package]($repository/tree/main/packages/$package)',
      if (studyPackages.containsKey(id))
        '- A whole app in it, a team planner: [site/study/$package]($repository/tree/main/site/study/$package)',
    ].join('\n'),
    '## Add the package',
    codeBlock('flutter pub add $package', 'sh'),
    lookNeeds(id),
    ...skillText(id),
    '## First app',
    lookSetups[id] == null
        ? 'Its [README](https://pub.dev/packages/$package) shows the first app.'
        : codeBlock(lookSetups[id]!),
    if (lookWords(id) case final words?) wholeLinks(words, 'looks/$id/'),
    if (preset != null) ...[
      '## Style presets',
      '${styles.values.first} is how the package looks without a preset.${recipes.isEmpty ? '' : ' The others are Dart code to copy into the app: ${recipeLinks({for (final recipe in recipes.values) 'presets/${recipe.split('#').first}'})}. Each link leads to one of them.'}',
      [
        for (final style in styles.keys.cast<String>())
          if (Preset(id, style) case final own)
            '- ${textLink(own.name, '${own.path}.md')}${own.isDefault ? '' : ': ${own.line}'}',
      ].join('\n'),
      '${styles[preset]}, as an example:',
      codeBlock(presetSamples['$id/$preset/preset']!),
      if (look['styleCredits'] case final Json credits)
        [
          for (final MapEntry(key: style, value: credit) in credits.entries)
            '- ${styles[style]}, based on [${credit['after']}](${credit['url']}) (${credit['licence']})',
        ].join('\n'),
      if (look['styleFonts'] case final Json fonts)
        [
          for (final style in fonts.keys)
            for (final font in fontsOf(look, style))
              '- ${styles[style]} sets ${fontUse(font)} in ${font['family']}: [the font](${code}assets/fonts/${font['file']}), listed under `fonts:` in the app’s `pubspec.yaml` ([licence](${code}assets/fonts/${font['licence']})).',
        ].join('\n'),
    ],
    if (palettes.isNotEmpty) ...[
      '## Palettes',
      '${palettes.map((palette) => palette['name']).join(', ')}. ${palettes.first['name']} is ${ofLook(name)} own.${look['shipsPalettes'] == true
          ? ' The others come with the package too.'
          : palettes.length > 1 && File.fromUri(folder.uri.resolve('palettes.dart')).existsSync()
          ? ' The others are in ${recipeLinks(['palettes.dart'])}, to copy into the app.'
          : ''}${ownPalettesNote(look)}',
    ],
    if (palettes.length > 1) ...[
      '${palettes[1]['name']}, as an example:',
      codeBlock(
        presetSamples['$id/${styles.keys.first}/${palettes[1]['id']}']!,
      ),
    ],
    ...partsText,
    if ((look['parts'] as Json).isNotEmpty) ...[
      '## More in $name',
      [
        for (final part in (look['parts'] as Json).entries)
          '- [${part.key}](https://pub.dev/documentation/$package/latest/${part.value}): ${ownLine(id, part.key)}',
      ].join('\n'),
    ],
  ]);
}

/// The looks in their groups, a line each.
List<String> looksList({required int level}) => [
  for (final group in lookGroups) ...[
    '${'#' * level} ${group.name}',
    group.line,
    [
      for (final look in group.looks)
        '- ${textLink(nameOf(look.key), textPath('looks', look.key))}, package `${look.value['package']}`: ${lookLine(look.key)}',
    ].join('\n'),
  ],
];

/// The home page as text with the setup of the look [id]: at the look's own address, or the page's.
void homeText(String intro, String id, {required bool own}) {
  final name = nameOf(id);
  final package = looks[id]!['package'] as String;
  textFile(textPath('index', own ? id : null), [
    '# Flutter Design Systems',
    intro,
    'All design systems and components, a link to the text of each: ${docsUrl}llms.txt',
    '## 1. Pick a design system',
    ...looksList(level: 3),
    '## 2. Add its package',
    codeBlock('flutter pub add $package', 'sh'),
    '## 3. Build with its widgets',
    'A first app in ${textLink(name, textPath('looks', id))}:',
    lookSetups[id] == null
        ? 'Its [README](https://pub.dev/packages/$package) shows it.'
        : codeBlock(lookSetups[id]!),
    if (skillOf(id) case final skill?) ...[
      '## 4. Give its skill to a coding agent',
      skillWords,
      codeBlock(skillCommand(skill), 'sh'),
    ],
  ]);
}

/// Every text of the site by name, for a coding agent to start from: https://llmstxt.org
void llmsText() {
  textFile('llms.txt', [
    '# Flutter Design Systems',
    '> ${numberWord([for (final group in lookGroups) ...group.looks].length)} design systems for Flutter, one package each, all built on one foundation, `ui_core`. '
        'Each link leads to a page as text; a component’s code in a design system is at `$docsUrl<component>/<design system>.md`, such as ${docsUrl}button/frosted.md.',
    ...looksList(level: 2),
    if (lookGroups
            .expand((group) => group.looks)
            .map((look) => skillOf(look.key))
            .nonNulls
            .firstOrNull
        case final skill?)
      'A package carries a skill that tells a coding agent which part to use and what makes a screen look right: `${skillCommand(skill)}`, for one. The text of each design system says how to get its own.',
    '## Presets',
    '- ${textLink('Presets', textPath('presets'))}: every style of every design system, each with its whole code to copy into an app.',
    '## Components',
    [
      for (final component in components.values)
        if (pageWords(component.slug) case final words)
          '- ${textLink(component.title, textPath(component.slug))}: ${words.lead} ${words.useIt} ${words.use}',
    ].join('\n'),
  ]);
}

/// The button that copies a page's text and the link that opens it, beside the page's title. Its script is in
/// navigation.js; [path] is the text the page is served with, and site.js and home.js follow the chosen look.
String pageText(String root, String path) =>
    '<div class="page-text"><button type="button" class="copy-page">'
    '<svg viewBox="0 0 16 16" aria-hidden="true" fill="none" stroke="currentColor" stroke-width="1.4" stroke-linecap="round" stroke-linejoin="round">'
    '<path class="sheets" d="M10.5 5.5V3.4a.9.9 0 0 0-.9-.9H3.4a.9.9 0 0 0-.9.9v6.2c0 .5.4.9.9.9h2.1M6.4 5.5h6.2c.5 0 .9.4.9.9v6.2c0 .5-.4.9-.9.9H6.4a.9.9 0 0 1-.9-.9V6.4c0-.5.4-.9.9-.9Z"/>'
    '<path class="tick" d="m3 8.5 3.2 3.2L13 5"/></svg>'
    '<span class="copy-words"><span>Copy page</span><span aria-hidden="true">Copied</span></span></button>'
    '<a id="page-text" href="$root$path">View as text</a>'
    '<span class="sr-only" role="status"></span></div>';

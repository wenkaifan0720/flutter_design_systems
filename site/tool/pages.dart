part of 'generate.dart';

final componentTemplate = File.fromUri(site.uri.resolve('tool/component.html'))
    .readAsStringSync();

String fill(String source, Map<String, String> values) => source
    .replaceAllMapped(RegExp(r'\{\{(\w+)\}\}'), (match) => values[match[1]]!);

String plainText(String markdownText) => markdownText
    .replaceAllMapped(RegExp(r'\[([^\]]+)\]\([^)]+\)'), (m) => m[1]!)
    .replaceAll('`', '')
    .replaceAll('**', '')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

/// What the Style and Palette rows draw of the look [id], each part by the name
/// the scripts read it by. Flutter's own libraries have no style presets; their
/// palettes are their Stint edition's.
Map<String, Object> lookAppearance(String id) {
  final look = looks[id]!;
  final colours = swatches[id] as Json?;
  if (isReference(id)) return {'palettes': ?colours?['palettes']};
  return {
    'styles': ?look['styles'],
    'palettes': ?look['paletteOptions'],
    'stylePalettes': ?look['stylePalettes'],
    'styleColours': ?colours?['styles'],
    'stylePairs': ?look['stylePairs'],
    'stylesDark': ?look['stylesDark'],
    'stylesDarkFoot': ?look['stylesDarkFoot'],
    'stylesAlike': ?look['stylesAlike'],
    'renamedStyles': ?look['renamedStyles'],
    if (adjustable.containsKey(id)) 'adjust': true,
    'computers': ?adjustable[id]?['computers'],
  };
}

/// The scripts of the pages on which a reader changes the look.
const lookScripts = ['site.js', 'stint.js'];

/// [script], one of [lookScripts], with the [lookAppearance] of every look: in
/// every page, it was three quarters of the site's pages.
String withLookAppearances(String script) {
  const empty = 'const lookAppearances = {};';
  if (!script.contains(empty)) {
    throw StateError('${lookScripts.join(' and ')} need the line "$empty"');
  }
  final all = {for (final id in looks.keys) id: lookAppearance(id)};
  return script.replaceFirst(
    empty,
    'const lookAppearances = ${jsonEncode(all)};',
  );
}

/// The options of a select of looks. The [selected] one, the page's own look,
/// carries its [lookAppearance]; the others' is in [lookScripts].
String lookOptions({String? selected}) {
  String option(MapEntry<String, Json> entry) {
    final look = entry.value;
    final name = escape(look['name']);
    String attribute(String part) => part.replaceAllMapped(
      RegExp('[A-Z]'),
      (match) => '-${match[0]!.toLowerCase()}',
    );
    final appearance = entry.key != selected
        ? ''
        : [
            for (final MapEntry(key: part, :value) in lookAppearance(
              entry.key,
            ).entries)
              ' data-${attribute(part)}="${escape(jsonEncode(value))}"',
          ].join();
    return '<option value="${entry.key}"${entry.key == selected ? ' selected' : ''}$appearance data-name="$name" data-swatch="${look['swatch']}" data-package="${look['package']}" data-study="${studyPackages.containsKey(entry.key)}"${look['wasm'] == true ? ' data-examples="${examplesOf(look)}"' : ''}${look['stintDensity'] == false ? ' data-density="false"' : ''}${look['tapFloor'] == null ? '' : ' data-tap-floor="${escape(look['tapFloor'])}"'}>$name</option>';
  }

  return lookOptionGroups([...lookGroups, referenceGroup], option);
}

/// The groups of a select of looks, each look drawn by [option].
String lookOptionGroups(
  List<LookGroup> groups,
  String Function(MapEntry<String, Json>) option,
) => [
  for (final group in groups)
    '<optgroup label="${escape(group.name)}">${group.looks.map(option).join()}</optgroup>',
].join();

/// The design-system picker on component pages, look pages and Stint: its
/// label, the chosen look's swatch, the select and its chevron. [id] names the
/// select: site.js and stint.js read `#look`; a look's page navigates from
/// `#look-directory`.
String lookPicker(String id, {required String selected}) {
  return '<label for="$id">Design system</label>'
      '${lookSelect(
        'id="$id"',
        lookOptions(selected: selected),
        swatchId: 'swatch',
        selected: selected,
      )}';
}

/// A select of looks, with the chosen look's swatch and a chevron.
String lookSelect(
  String attributes,
  String options, {
  required String swatchId,
  required String selected,
}) {
  final colour = looks[selected]!['swatch'];
  return '<div class="look-select"><span id="$swatchId" class="swatch" style="background:$colour" aria-hidden="true"></span>'
      '<select $attributes>$options</select>'
      '<span class="chevron" aria-hidden="true"></span></div>';
}

/// The Desktop and Phone frame widths of a component example. In a look with
/// several designs for a computer each of them stands in place of Desktop.
String frameButtons(String label, String look, {required bool desktopPressed}) {
  final computers =
      ((adjustable[look]?['computers'] as Json?)?['names'] as Json?) ??
      const <String?, dynamic>{null: 'Desktop'};
  return '<div class="frame-options" role="group" aria-label="$label">'
      '${[for (final (i, MapEntry(key: computer, value: name)) in computers.entries.indexed) '<button type="button" data-width="1440"${computer == null ? '' : ' data-computer="$computer"'} aria-pressed="${desktopPressed && i == 0}" title="Use the available preview width"><i class="monitor" aria-hidden="true"></i>$name</button>'].join()}'
      '<button type="button" data-width="390" aria-pressed="false" title="390 px phone frame"><i class="phone" aria-hidden="true"></i>Phone</button>'
      '</div>';
}

/// A labelled row of one-choice chips, which a script fills: hidden until it does.
String chipRow(String id, String label, String set, {String link = ''}) =>
    '<div class="prow" hidden><span class="prow-label" id="$id">$label</span>'
    '<div class="chips" role="radiogroup" aria-labelledby="$id" data-set="$set"></div>$link</div>';

/// The link beside the Style chips to the chosen style's own page, which the
/// page's script keeps to the choice (showPresetLink in navigation.js).
String presetLink(String root) =>
    '<a class="preset-link" href="${root}presets/">About this style</a>';

/// A segmented one-choice control. Each option is its value, its label and, optionally, an icon
/// class.
String segment(String set, String labelledBy, List<List<String>> options) {
  final buttons = [
    for (final (i, o) in options.indexed)
      '<button type="button" class="opt" role="radio" data-value="${o[0]}" aria-checked="false" tabindex="${i == 0 ? 0 : -1}">'
          '${o.length > 2 ? '<i class="${o[2]}" aria-hidden="true"></i>' : ''}'
          '<span class="lbl" data-t="${o[1]}">${o[1]}</span></button>',
  ];
  return '<div class="segc" role="radiogroup" aria-labelledby="$labelledBy" data-set="$set">${buttons.join()}</div>';
}

/// A row of page actions.
String actions(List<String> links) =>
    '<div class="home-actions">${links.join()}</div>';

/// A link that leaves the docs, marked with an arrow.
String external(String href, String text) =>
    '<a href="$href">$text&nbsp;<span aria-hidden="true">↗</span></a>';

/// [n], below a hundred, in words that start a sentence: Nine, Twenty-one.
String numberWord(int n) {
  const ones =
      'Zero One Two Three Four Five Six Seven Eight Nine Ten Eleven Twelve Thirteen Fourteen Fifteen Sixteen '
      'Seventeen Eighteen Nineteen';
  const tens = 'Twenty Thirty Forty Fifty Sixty Seventy Eighty Ninety';
  if (n < 20) return ones.split(' ')[n];
  final ten = tens.split(' ')[n ~/ 10 - 2];
  return n % 10 == 0 ? ten : '$ten-${ones.split(' ')[n % 10].toLowerCase()}';
}

void pageFile(
  String file, {
  required String root,
  required String slug,
  required String title,
  required String description,
  required String content,
  List<String> files = const [],
  String? fixedLook,
  String base = '',
}) {
  write(
    File.fromUri(output.uri.resolve(file)),
    fill(template, {
      'root': root,
      'base': base,
      'slug': slug,
      'title': escape(title),
      'description': escape(description),
      'firstLook': looks.keys.first,
      'fixedLook': fixedLook ?? '',
      'inDocs': slug == 'stint' || slug.startsWith('presets')
          ? ''
          : ' aria-current="true"',
      'inPresets': switch (slug) {
        'presets' => ' aria-current="page"',
        _ when slug.startsWith('presets/') => ' aria-current="true"',
        _ => '',
      },
      'inStint': slug == 'stint' ? ' aria-current="page"' : '',
      'repository': repository,
      'nav': nav(slug, root),
      'favicon': versioned('assets/favicon.svg'),
      'styles': versioned('site.css'),
      'navigation': versioned('navigation.js'),
      'files': [
        for (final file in files)
          file.endsWith('.css')
              ? '<link rel="stylesheet" href="$root${versioned(file)}">'
              : '<script defer src="$root${versioned(file)}"></script>',
      ].join('\n  '),
      'content': content,
    }),
  );
}

String componentDirectory(String root, {String? look}) {
  final groups = <String, List<Component>>{};
  for (final component in components.values) {
    if (look != null && component.api[look]!.containsKey('gap')) continue;
    (groups[component.group] ??= []).add(component);
  }
  final sections = groups.entries.map((entry) {
    final links = entry.value
        .map(
          (c) =>
              '<li><a data-component="${c.slug}" href="$root${c.slug}/${look == null ? '' : '$look/'}">${escape(c.title)}</a></li>',
        )
        .join();
    return '<section><h3>${escape(entry.key)}</h3><ul>$links</ul></section>';
  }).join();
  return '<div class="directory">$sections</div>';
}

/// A card for each look, in the groups: their names are headings of [level].
String lookCards(String root, {required int level}) {
  String card(MapEntry<String, Json> e) =>
      '<li><a href="${root}looks/${e.key}/" data-look-id="${e.key}"><i aria-hidden="true" style="background:${e.value['swatch']}"></i>${escape(e.value['name'])}<span aria-hidden="true">→</span></a></li>';
  return [
    for (final group in [...lookGroups, referenceGroup])
      '<h$level class="look-group">${escape(group.name)}</h$level>'
          '<p class="look-group-note">${escape(group.line)}</p>'
          '<ul class="look-grid">${group.looks.map(card).join()}</ul>',
  ].join();
}

/// The picture of Stint in a look that the home page shows
/// (stint_pictures.mjs takes them).
String picture(String look) => 'assets/stint-$look.webp';

void renderDirectories() {
  final ours = [for (final group in lookGroups) ...group.looks];
  // The look the start steps open on: the one the reader chose last
  // (home.js), else Minimal.
  final start = looks.containsKey('minimal') ? 'minimal' : ours.first.key;
  final startName = escape(looks[start]!['name']);
  final startPackage = looks[start]!['package'] as String;
  final startSkill = skillOf(start);
  String chips(LookGroup group) => group.looks
      .map(
        (e) =>
            '<button type="button" data-look="${e.key}" data-name="${escape(e.value['name'])}" data-package="${e.value['package']}" data-skill="${skillOf(e.key) ?? ''}" data-swatch="${e.value['swatch']}" data-picture="${versioned(picture(e.key))}" aria-pressed="${e.key == start}"><i aria-hidden="true" style="background:${e.value['swatch']}"></i>${escape(e.value['name'])}</button>',
      )
      .join();
  final picks = [
    for (final group in lookGroups)
      '<div class="pick"><div class="pick-group"><h3 id="pick-${group.id}">${escape(group.name)}</h3><p>${escape(group.line)}</p></div>'
          '<div class="look-chips" role="group" aria-labelledby="pick-${group.id}">${chips(group)}</div></div>',
  ].join();
  final options = lookOptionGroups(
    lookGroups,
    (e) =>
        '<option value="${e.key}"${e.key == start ? ' selected' : ''}>${escape(e.value['name'])}</option>',
  );
  final setups = lookSetups;
  final fallbacks = [
    for (final e in ours)
      if (!setups.containsKey(e.key)) e.key,
  ];
  stdout.writeln(
    'Home setup code inline for ${ours.length - fallbacks.length} of ${ours.length} looks; the sentence for ${fallbacks.isEmpty ? 'none' : fallbacks.join(', ')}',
  );
  final setupBlocks = setups.entries
      .map(
        (e) =>
            '<pre class="setup" data-setup="${e.key}"${e.key == start ? '' : ' hidden'} tabindex="0" aria-label="${escape(looks[e.key]!['name'])} setup"><code>${breakImports(highlight.parse(e.value, language: 'dart').toHtml())}</code></pre>',
      )
      .join();
  final intro =
      '${numberWord(ours.length)} design systems for Flutter, one package each, all built on one foundation, ui_core. Try each one’s components side by side, then add it to your app.';
  pageFile(
    'index.html',
    root: './',
    slug: 'home',
    title: 'Documentation',
    description: intro,
    files: ['home.js'],
    content:
        '''
      <div class="page-head"><h1>Flutter Design Systems</h1>${pageText('./', textPath('index'))}
      <p class="lead">${numberWord(ours.length)} design systems for Flutter, one package each, all built on one foundation, <code>ui_core</code>. Start with a design system’s app widget and its default palette. Explore its style presets or bring your own colours, in light and dark themes.</p></div>
      ${actions(['<a class="primary-link" href="#components">Browse components <span aria-hidden="true">↓</span></a>', '<a class="second-link" data-follow-look href="stint/">Try Stint <span aria-hidden="true">→</span></a>'])}
      <div id="start" data-start="$start">
        <section class="step" id="looks"><div class="step-head"><h2 data-step="1">Pick one of ${ours.length} design systems</h2><a href="looks/">All design systems <span aria-hidden="true">→</span></a></div><div class="picks">$picks</div>${lookSelect('id="start-look" aria-label="Design system"', options, swatchId: 'start-swatch', selected: start)}</section>
        <div class="home-pair">
          <a class="study-card" data-follow-look href="stint/"><img src="${versioned(picture(start))}" width="1200" height="800" alt="Stint’s Today page in $startName"><span><strong>Stint in <span data-start-name>$startName</span></strong><small>A team planner, built in every design system</small><i aria-hidden="true">→</i></span></a>
          <div class="steps">
            <section class="step"><h2 data-step="2">Add its package</h2>${commandBox('flutter pub add <span data-start-package>$startPackage</span>')}</section>
            <section class="step"><h2 data-step="3">Build with its widgets</h2><p data-start-note${setups[start] == null ? '' : ' hidden'}>Start with the design system’s app widget as its README shows, then use its components:</p>$setupBlocks<p><a data-start-readme href="https://pub.dev/packages/$startPackage">$startName on pub.dev</a> · <a data-start-page href="looks/$start/">$startName components</a></p></section>
            <section class="step" id="start-skill"${startSkill == null ? ' hidden' : ''}><h2 data-step="4">Give its skill to a coding agent</h2>${skillHtml(skillCommand('<span>${startSkill ?? ''}</span>'))}</section>
          </div>
        </div>
      </div>
      <section class="directory-section home-looks"><h2>Design systems</h2>${lookCards('./', level: 3)}</section>
      <section class="directory-section" id="components"><h2>Components</h2>${componentDirectory('./')}</section>''',
  );
  homeText(intro, start, own: false);
  for (final e in ours) {
    homeText(intro, e.key, own: true);
  }
  textFile(textPath('looks'), ['# Design systems', ...looksList(level: 2)]);
  pageFile(
    'looks/index.html',
    root: '../',
    slug: 'looks',
    title: 'Design systems',
    description: 'Browse Flutter components in each design system.',
    content:
        '<div class="page-head"><h1>Design systems</h1>${pageText('../', textPath('looks'))}</div>${lookCards('../', level: 2)}',
  );
  for (final e in looks.entries) {
    final name = escape(e.value['name']);
    final id = e.key;
    final package = e.value['package'] as String;
    final reference = e.value['reference'] as String?;
    final group = [
      ...lookGroups,
      referenceGroup,
    ].firstWhere((group) => group.looks.any((look) => look.key == id));
    final lead = reference == null
        ? inlineCode(lookOpening(id)!)
        : 'Flutter’s own $reference library, <code>$package</code>, shown beside the design systems for comparison. Each component page shows the $reference widget a Flutter developer would reach for, or says that $reference has none.';
    lookText(id);
    pageFile(
      'looks/$id/index.html',
      root: '../../',
      slug: 'looks/$id',
      fixedLook: id,
      files: [
        if (reference == null) ...['phone.css', 'phone.js', 'gallery.js'],
      ],
      title: e.value['name'],
      description:
          'Explore Flutter components and examples in ${e.value['name']}.',
      content:
          '''
      <div class="breadcrumb"><a href="../">Design systems</a> <span aria-hidden="true">/</span> ${escape(group.name)}</div>
      <div class="page-head"><h1>$name</h1>${pageText('../../', textPath('looks', id))}
      <p class="lead">$lead</p>${lookNote(id) == null ? '' : '\n      <p class="look-note">${escape(lookNote(id)!)}</p>'}</div>
      <div class="look-bar"><div class="look-pick">${lookPicker('look-directory', selected: id)}</div></div>
      ${actions(['<a class="primary-link" data-follow-look href="../../stint/?look=$id">${studyPackages.containsKey(id) ? 'Try Stint' : 'Explore Stint'} <span aria-hidden="true">→</span></a>', '<div class="look-links">${external('https://pub.dev/packages/$package', 'On pub.dev')}${reference == null ? external('$repository/tree/main/packages/$package', 'Source on GitHub') : ''}</div>'])}
      ${reference == null ? lookFacts(id, e.value) : ''}
      ${reference == null ? addHtml(id, package, skillOf(id)) : ''}
      ${wordsHtml(lookWords(id) ?? '')}
      ${reference == null ? lookPartsHtml(id, e.value) : ''}
      <section class="directory-section"><h2>Components in $name</h2>${componentDirectory('../../', look: id)}</section>''',
    );
    for (final guide in guidesOf(id)) {
      final slug = 'looks/$id/${guide.slug}';
      textFile('$slug.md', [
        '# ${guide.title}',
        wholeLinks(guide.lead, '$slug/'),
        wholeLinks(guide.words, '$slug/'),
      ]);
      pageFile(
        '$slug/index.html',
        root: '../../../',
        slug: slug,
        fixedLook: id,
        title: guide.title,
        description: '${guide.title}, a guide to ${e.value['name']}.',
        content:
            '''
      <div class="breadcrumb"><a href="../../">Design systems</a> <span aria-hidden="true">/</span> <a href="../">$name</a></div>
      <div class="page-head"><h1>${escape(guide.title)}</h1>${pageText('../../../', '$slug.md')}
      ${html(guide.lead).replaceAll('<p>', '<p class="lead">')}</div>
      ${wordsHtml(guide.words)}''',
      );
    }
  }
}

/// A look's page, how the package gets into an app, and its [skill] into the hands of a coding agent.
String addHtml(String id, String package, String? skill) =>
    '<section class="look-facts" id="add"><h2>Add it to your app</h2>${commandBox('flutter pub add $package')}${switch (lookNeeds(id)) {
      final needs? => '<p>${inlineCode(needs)}</p>',
      _ => '',
    }}${skill == null ? '' : '${skillHtml(skillCommand(skill))}<p>${inlineCode(skillHint)}</p>'}</section>';

/// The names of the styles that offer palettes of their own.
List<String> stylesWithPalettes(Json look) =>
    _stylesWhosePalettes(look, (palettes) => palettes.isNotEmpty);

List<String> _stylesWhosePalettes(Json look, bool Function(List own) fit) => [
  for (final MapEntry(key: style, value: own)
      in ((look['stylePalettes'] as Json?) ?? const {}).entries)
    if (fit(own as List)) look['styles'][style] as String,
];

/// The styles that don't take [look]'s palettes, in a sentence or two after a
/// space; empty where all of them do.
String ownPalettesNote(Json look) {
  final own = stylesWithPalettes(look);
  final fixed = _stylesWhosePalettes(look, (palettes) => palettes.isEmpty);
  return [
    if (own.isNotEmpty)
      ' ${listed(own)} ${own.length == 1 ? 'has palettes of its' : 'have palettes of their'} own instead, in the same file as the style.',
    if (fixed.isNotEmpty)
      ' ${listed(fixed)} ${fixed.length == 1 ? 'keeps to its' : 'keep to their'} own colours.',
  ].join();
}

/// Names in a sentence: "Paper, Bento and Dairy".
String listed(List<String> names) => names.length < 2
    ? names.join()
    : '${names.take(names.length - 1).join(', ')} and ${names.last}';

/// What a style sets in [font], one of its own ([fontsOf]): its headings, its
/// words or everything.
String fontUse(Json font) => switch (font['sets']) {
  'everything' => 'everything',
  final sets => 'its $sets',
};

/// Whose kit each style is after, one line a style: its name, the kit with a
/// link, and the kit's licence. Empty where a look's styles are all its own.
String styleCreditsHtml(String id, Json look) {
  final credits = (look['styleCredits'] as Json?) ?? const {};
  if (credits.isEmpty) return '';
  return '<ul class="style-credits">${[for (final MapEntry(key: style, value: credit) in credits.entries) '<li data-style="$style"><a href="../../presets/$id/$style/">${escape(look['styles'][style])}</a>, based on ${external(credit['url'], credit['after'])} (${escape(credit['licence'])})</li>'].join()}</ul>\n';
}

String lookFacts(String id, Json look) {
  final package = look['package'] as String;
  final name = escape(look['name']);
  final source = Directory.fromUri(
    site.uri.resolve('study/$package/lib/design/'),
  );
  final files =
      source
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.uri.pathSegments.last != 'theme.dart')
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));
  for (final file in files) {
    final relative = file.path.substring(source.path.length);
    write(
      File.fromUri(output.uri.resolve('looks/$id/code/$relative')),
      file.readAsStringSync(),
    );
  }
  var fontDownloads = '';
  for (final (style, font) in [
    for (final style in (look['styles'] as Map).keys.cast<String>())
      for (final font in fontsOf(look, style)) (style, font),
  ]) {
    for (final name in [font['file'] as String, font['licence'] as String]) {
      final copy = File.fromUri(
        output.uri.resolve('looks/$id/code/assets/fonts/$name'),
      )..parent.createSync(recursive: true);
      File.fromUri(site.uri.resolve('study/$package/lib/assets/$name'))
          .copySync(copy.path);
    }
    fontDownloads +=
        '<p>${escape(look['styles'][style])} sets ${fontUse(font)} in ${escape(font['family'])}: put <a href="code/assets/fonts/${font['file']}" download>the font</a> and its <a href="code/assets/fonts/${font['licence']}" download>licence</a> in your app and list the file under <code>fonts:</code> in <code>pubspec.yaml</code> as the family <code>${escape(font['family'])}</code>.</p>';
  }
  final recipeLinks = files.where((file) => file.path.endsWith('.dart')).map((
    file,
  ) {
    final relative = file.path.substring(source.path.length);
    return '<li><a href="code/$relative" download>${escape(relative)}</a></li>';
  }).join();
  final recipeCode = <String, String>{};
  for (final item in (look['recipeSources'] as Map).entries) {
    final parts = (item.value as String).split('#');
    final file = File.fromUri(source.uri.resolve('presets/${parts.first}'));
    final code = file.readAsStringSync();
    if (parts.length == 1) {
      recipeCode[item.key as String] = code;
      continue;
    }
    final symbol = parts.last;
    final unit = parseString(content: code).unit;
    final declaration = unit.declarations.firstWhere(
      (node) => switch (node) {
        FunctionDeclaration() => node.name.lexeme == symbol,
        TopLevelVariableDeclaration() => node.variables.variables.any(
          (v) => v.name.lexeme == symbol,
        ),
        _ => false,
      },
    );
    recipeCode[item.key as String] = code.substring(
      declaration.offset,
      declaration.end,
    );
  }
  final recipeTemplates = recipeCode.entries
      .map(
        (e) =>
            '<template data-recipe="${escape(e.key)}">${escape(e.value)}</template>',
      )
      .join();
  final sampleTemplates = <String>[
    for (final style in (look['styles'] as Map).keys.cast<String>())
      for (final palette in ['preset', ...palettesOf(look, style)])
        '<template data-sample="$style/$palette">${breakImports(escape(presetSamples['$id/$style/$palette']!))}</template>',
  ].join();
  final paletteCode = File.fromUri(source.uri.resolve('palettes.dart'))
      .readAsStringSync();
  // A look with one style has nothing to compare: one app, in its palettes, the first of them its own.
  final presets = (look['styles'] as Map).length > 1;
  final palettes = [
    for (final p in look['paletteOptions'] as List) p['name'] as String,
  ];
  // Palettes that are the package's own leave nothing to copy into the app.
  final shipped = look['shipsPalettes'] == true;
  final palettesNote = shipped
      ? 'All ${numberWord(palettes.length).toLowerCase()} come with the package.'
      : presets
      ? '$name comes with its own palette. The ${numberWord(palettes.length - 1).toLowerCase()} others are Dart code to copy into your app.'
      : '${palettes.first} is ${ofLook(name)} own palette. The ${numberWord(palettes.length - 1).toLowerCase()} others are Dart code to copy into your app.';
  // What the theme can be given, each with what a person sees of it, where a look tells it.
  final settings = look['settings'] as Map?;
  final themeSettings = settings == null
      ? ''
      : '<section class="look-facts" id="settings-of-the-theme"><h2>Theme settings</h2><ul>${[for (final e in settings.entries) '<li><code>${escape(e.key as String)}</code>: ${escape(e.value as String)}</li>'].join()}</ul></section>\n';
  // What Stint opens on where Today doesn't show the styles apart.
  final view = look['presetView'] as String?;
  final opensOn = view == null ? '' : ' data-view="${escape(view)}"';
  // Stint on a phone (phone.js), called [title].
  String app(String title) =>
      '<div class="mini-place"><div class="mini-app"$opensOn aria-busy="true"><div class="frame"><iframe title="$title"></iframe></div></div></div>';
  // The styles with palettes of their own, which stand in place of the look's.
  final ownPalettes = ownPalettesNote(look);
  // The styles' pictures side by side, in light and in dark mode, where a look has something to say about them.
  final caption = look['stylesCaption'] as String?;
  final sideBySide = caption == null
      ? ''
      : '<figure class="style-phones">${[
          for (final (mode, words) in [('day', 'light'), ('night', 'dark')]) '<div role="group" tabindex="0" aria-label="The styles in $words mode">${[for (final MapEntry(key: style, value: name) in (look['styles'] as Map).entries) '<div><strong>${escape(name)}</strong><span class="phone-picture"><img src="../../${versioned('assets/styles/$id-$style-$mode.webp')}" alt="Stint in ${escape(name)}, $words" width="402" height="874" loading="lazy" decoding="async"></span></div>'].join()}</div>',
        ].join()}<figcaption>${escape(caption)}</figcaption></figure>\n';
  return '''
<section class="look-facts" id="styles"><h2>${presets ? 'Style presets' : 'Palettes'}</h2>
<p>${presets ? 'Compare Stint, a team planner, in ${ofLook(name)} default style and in a preset. ${ownPalettes.isEmpty ? 'Choose a palette for both, or keep each preset’s own colours.' : 'Choose a palette, or keep each preset’s own colours.'}' : 'Stint, a team planner, in $name. Choose a palette and a brightness.'}</p>
$sideBySide<div class="rows gallery-rows">${chipRow('label-gallery-style', 'Style', 'preset', link: presetLink('../../'))}${chipRow('label-gallery-palette', 'Palette', 'palette')}<div class="prow"><span class="prow-label" id="label-brightness">Brightness</span><div>${segment('brightness', 'label-brightness', [
    ['day', 'Light'],
    ['night', 'Dark'],
  ])}</div></div></div>
<div class="preset-pair">${presets ? '<figure><figcaption>${escape((look['styles'] as Map).values.first)}</figcaption>${app('Default Stint workspace')}</figure>\n' : ''}<figure><figcaption id="preset-name"${presets ? '' : ' hidden'}></figcaption>${app(presets ? 'Selected preset in Stint' : 'Stint workspace')}</figure></div>
${styleCreditsHtml(id, look)}<p><a class="second-link" id="gallery-stint" href="../../stint/?look=$id">Open this ${presets ? 'style' : 'palette'} in Stint →</a></p>
<h3>Use this ${presets ? 'preset' : 'palette'}</h3><pre tabindex="0"><code id="preset-code"></code></pre>$sampleTemplates
<details id="style-recipe"><summary>See the style’s Dart code</summary><pre tabindex="0"><code id="selected-recipe"></code></pre></details>$recipeTemplates
${shipped ? '' : '<details><summary>Download the Dart files</summary><ul>$recipeLinks</ul>$fontDownloads</details>'}
${look['corners'] == null ? '' : '<p>${escape(look['corners'])}</p>'}
${presets ? '</section>\n<section class="look-facts" id="palettes"><h2>Palettes</h2><p>' : '<p id="palettes">'}$palettesNote$ownPalettes Select a swatch to preview it above.</p>
<div id="palette-swatches" class="swatch-grid"></div>
${shipped ? '' : '<details><summary>Copy palette definitions</summary><button type="button" class="copy" data-copy-palette>Copy Dart</button><pre tabindex="0"><code id="all-palette-code">${escape(paletteCode)}</code></pre></details>'}</section>
$themeSettings''';
}

/// The classes of the look [id] beyond the components that every look has, a
/// line each; empty where it has none.
String lookPartsHtml(String id, Json look) {
  final package = look['package'] as String;
  final parts = [
    for (final MapEntry(key: name, value: page)
        in (look['parts'] as Map).entries)
      '<li><a href="https://pub.dev/documentation/$package/latest/$page"><code>${escape(name as String)}</code></a>: ${inlineCode(ownLine(id, name))}</li>',
  ].join();
  return parts.isEmpty
      ? ''
      : '<section class="look-facts"><h2>More in ${escape(look['name'])}</h2><ul>$parts</ul></section>';
}

void renderStint() {
  if (studyPackages.isEmpty) throw StateError('No Stint studies found');
  final first = studyPackages.containsKey('minimal')
      ? 'minimal'
      : studyPackages.keys.first;
  const intro =
      'Plan the studio’s day, edit tasks and log time. Switch design systems to try the same workspace with different controls and layouts.';
  pageFile(
    'stint/index.html',
    root: '../',
    slug: 'stint',
    title: 'Stint',
    description: intro,
    files: ['phone.css', 'phone.js', 'keyboard.js', 'adjust.js', 'stint.js'],
    content:
        '''
      <div class="stint-app">
        <div class="stint-bar"><h1>Stint</h1><p class="lead">One team planner, built in every design system</p>
          ${stintView()}<span class="frame-size" hidden></span><a class="open-preview" href="../examples/?stint=$first" target="_blank" rel="noopener" title="Open full app"><span class="words">Open full app</span> <span aria-hidden="true">↗</span></a>
          <div class="stint-tools">${lookSelect(
          'id="look" aria-label="Design system"',
          lookOptions(selected: first),
          swatchId: 'swatch',
          selected: first,
        )}<button type="button" class="customise" id="customise" aria-haspopup="dialog" aria-controls="settings" aria-expanded="false"><svg viewBox="0 0 16 16" aria-hidden="true" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round"><path d="M2 4h7M13 4h1M2 12h2M8 12h6"/><circle cx="11" cy="4" r="1.8"/><circle cx="6" cy="12" r="1.8"/></svg>Customise</button></div>
        </div>
        <noscript><p><a href="../examples/?stint=$first">Open the ${escape(looks[first]!['name'])} app</a>. Stint requires JavaScript.</p></noscript>
        <div id="unavailable" hidden><p role="status"></p>
          ${[
          for (final group in [...lookGroups, referenceGroup]) '<h2>${escape(group.name)}</h2><ul class="editions">${[for (final look in group.looks)
              if (studyPackages.containsKey(look.key)) '<li><a href="?look=${look.key}">${escape(look.value['name'])}</a></li>'].join()}</ul>',
        ].join()}
        </div>
        <div class="workbench study" id="study" data-start="$first" hidden>
          <div class="stage"><div class="viewport"><div class="frame"><iframe title="Stint app"></iframe></div></div></div>
        </div>
      </div>
      ${studyPanel(first)}
      <div class="scrim" id="scrim"></div>''',
  );
}

/// The devices and light and dark as signs with a name each, in the bar over the
/// app: a short way to two of the panel's settings where that is folded away.
String stintView() {
  String sign(String lines) =>
      '<svg viewBox="0 0 16 16" aria-hidden="true" fill="none" stroke="currentColor" stroke-width="1.4" stroke-linecap="round" stroke-linejoin="round">$lines</svg>';
  String choice(String set, String label, List<List<String>> options) =>
      '<div class="segc" role="radiogroup" aria-label="$label" data-set="$set">${[for (final (i, [value, name, lines]) in options.indexed) '<button type="button" class="opt" role="radio" data-value="$value" aria-checked="false" tabindex="${i == 0 ? 0 : -1}" title="$name">${sign(lines)}<span class="sr-only">$name</span></button>'].join()}</div>';
  return '<div class="view-bar" id="view">${choice('width', 'Device', [
    ['1440', 'Desktop', '<rect x="1.5" y="2.5" width="13" height="8.6" rx="1.4"/><path d="M5.5 13.8h5"/>'],
    ['820', 'Tablet', '<rect x="3" y="1.7" width="10" height="12.6" rx="1.6"/><path d="M7.2 12h1.6"/>'],
    ['390', 'Phone', '<rect x="4.4" y="1.7" width="7.2" height="12.6" rx="1.7"/><path d="M7.4 12h1.2"/>'],
  ])}${choice('theme', 'Theme', [
    ['day', 'Light', '<circle cx="8" cy="8" r="2.8"/><path d="M8 1.5v1.3M8 13.2v1.3M1.5 8h1.3M13.2 8h1.3M3.4 3.4l.9.9M11.7 11.7l.9.9M3.4 12.6l.9-.9M11.7 4.3l.9-.9"/>'],
    ['night', 'Dark', '<path d="M13.6 9.7A5.9 5.9 0 0 1 6.3 2.4a5.9 5.9 0 1 0 7.3 7.3Z"/>'],
  ])}</div>';
}

/// The Stint page's settings, in one column: first the design system's own, with
/// its style, palette and density, then the system's the app runs on and those
/// of accessibility, a row each in two boxes. At 1200 px and wider they sit
/// beside the app and hold the design-system menu; below, they open as a drawer
/// from the Customise button and name the look. Each choice changes the running
/// app in place; the palettes stay hidden until the edition names them.
String studyPanel(String first) {
  String group(
    String id,
    String label,
    String control, {
    bool hidden = false,
  }) =>
      '<div class="sgroup"${hidden ? ' hidden' : ''}><span class="sg-title" id="$id">$label</span>$control</div>';
  String chips(String id, String label, String set) => group(
    id,
    label,
    '<div class="chips" role="radiogroup" aria-labelledby="$id" data-set="$set"></div>',
    hidden: true,
  );
  String choice(
    String set,
    String label,
    List<List<String>> options, [
    String extra = '',
  ]) => group('cap-$set', label, '${segment(set, 'cap-$set', options)}$extra');
  String rows(String id, String label, List<String> rows, {String kind = ''}) =>
      '<div class="sgroup$kind" role="group" aria-labelledby="$id"><span class="sg-title" id="$id">$label</span><div class="s-rows">${rows.join()}</div></div>';
  String row(String set, String label, List<List<String>> options) =>
      '<div class="s-row"><span id="cap-$set">$label</span>${segment(set, 'cap-$set', options)}</div>';
  String toggle(String key, String label) =>
      '<button type="button" class="s-row toggle" data-toggle="$key" aria-pressed="false"><span>$label</span><i class="box" aria-hidden="true"></i></button>';
  const languages = [
    ('en', 'en', 'English'),
    ('ar', 'ar', 'العربية'),
    ('zh', 'zh-Hans', '简体中文'),
    ('es', 'es', 'Español'),
  ];
  return '<section class="settings" id="settings" aria-labelledby="settings-title">'
      '<div class="s-head"><h2 id="settings-title" tabindex="-1">Customise</h2>'
      '<button type="button" class="drawer-close" aria-label="Close">×</button></div>'
      '<div class="sgroup"><div class="sg-head"><span class="sg-title" id="stint-look"><span class="label">Design system</span><span class="look-name"></span></span>'
      '<a id="look-details" aria-describedby="stint-look" href="../looks/$first/">About it</a></div><div class="ds-slot"></div></div>'
      '<div class="settings-body">'
      '${chips('label-style', 'Style', 'preset')}'
      '${chips('label-palette', 'Palette', 'accent')}'
      '${adjustSection()}'
      '${choice('density', 'Density', [
        ['standard', 'Standard'],
        ['compact', 'Compact'],
      ], '<span class="seg-off" hidden></span>')}'
      '${rows('group-system', 'System', [
        row('width', 'Device', [
          ['1440', 'Desktop'],
          ['820', 'Tablet'],
          ['390', 'Phone'],
        ]),
        toggle('keyboard', 'Keyboard'),
        row('theme', 'Theme', [
          ['day', 'Light'],
          ['night', 'Dark'],
        ]),
        row('scale', 'Text size', [
          ['1', '100%'],
          ['1.5', '150%'],
          ['2', '200%'],
        ]),
        '<div class="s-row"><label for="language">Language</label><div class="look-select"><select id="language">${[for (final (id, lang, name) in languages) '<option value="$id" lang="$lang">$name</option>'].join()}</select><span class="chevron" aria-hidden="true"></span></div></div>',
      ], kind: ' system')}'
      '${rows('group-access', 'Accessibility', [toggle('motion', 'Reduce motion'), toggle('bold', 'Bold text'), toggle('targets', 'Show tap targets'), toggle('reader', 'Show screen reader stops')])}'
      '<p class="quick-note" id="quick-note" hidden></p>'
      '</div></section>';
}

/// The addresses of a look that has no new versions (site/discontinued.json):
/// its page says so, and those of its presets lead there. A component's page in
/// it leads to the component's own, where every other look is a choice away.
/// Each has its text, too.
void renderDiscontinued() {
  final gone = readJson(site.uri.resolve('discontinued.json'))
      .cast<String, Json>();
  for (final MapEntry(key: look, :value) in gone.entries) {
    final name = escape(value['name']), package = value['package'];
    final said =
        '${value['name']} is discontinued. Version ${value['version']} stays on [pub.dev](https://pub.dev/packages/$package) and gets no new versions.';
    pageFile(
      'looks/$look/index.html',
      root: '../../',
      slug: 'looks/$look',
      title: '${value['name']} is discontinued',
      description:
          '${value['name']} is discontinued. Find another design system for Flutter.',
      base: '<meta name="robots" content="noindex">',
      content:
          '''
      <h1>$name is discontinued</h1>
      <p class="lead">Version ${value['version']} stays on <a href="https://pub.dev/packages/$package">pub.dev</a> and gets no new versions.</p>
      ${actions(['<a class="primary-link" href="../">All design systems</a>'])}''',
    );
    // Its own, and the home page's with it picked.
    for (final slug in ['looks', 'index']) {
      textFile(textPath(slug, look), [
        '# ${value['name']} is discontinued',
        said,
        textLink('All design systems', 'looks.md'),
      ]);
    }
    void leadOn(String path, String to, String title) =>
        write(File.fromUri(output.uri.resolve('$path/index.html')), '''
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>${escape(title)}</title>
<meta name="robots" content="noindex">
<meta http-equiv="refresh" content="0; url=$to">
</head>
<body>
<p><a href="$to">${escape(title)}</a></p>
</body>
</html>
''');
    for (final preset in value['presets'] as List) {
      leadOn(
        'presets/$look/$preset',
        '../../../looks/$look/',
        '${value['name']} is discontinued',
      );
      textFile('presets/$look/$preset.md', [
        '# ${value['name']} is discontinued',
        said,
      ]);
    }
    for (final MapEntry(key: slug, value: component) in components.entries) {
      leadOn('$slug/$look', '../', component.title);
      textFile(textPath(slug, look), [
        '# ${component.title} in ${value['name']}',
        said,
        'In every other design system: ${textLink(component.title, textPath(slug))}.',
      ]);
    }
  }
}

void renderNotFound() {
  pageFile(
    '404.html',
    root: './',
    slug: '404',
    title: 'Page not found',
    description: 'Find a component, design system or the Stint app in the documentation.',
    // Static hosts serve this same document at the missing URL, at any depth.
    base: '''
      <meta name="robots" content="noindex">
      <script>
        const path = location.pathname.split('/');
        const docs = path.indexOf('docs');
        const root = docs >= 0 ? path.slice(0, docs + 1).join('/') + '/'
          : location.hostname.endsWith('.github.io') ? '/flutter_design_systems/docs/' : '/docs/';
        const base = document.createElement('base');
        base.href = root;
        document.head.append(base);
      </script>''',
    content:
        '''
      <h1>Page not found</h1>
      <p class="lead">This address has no documentation page. Search the directory or return to the component list.</p>
      ${actions(['<a class="primary-link" href="./#components">Browse components</a>', '<a class="second-link" href="stint/">Open Stint</a>'])}
      <noscript><p><a href="$docsUrl">Flutter Design Systems documentation</a></p></noscript>''',
  );
}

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

String lookOptions({String? selected}) {
  String option(MapEntry<String, Json> entry) {
    final look = entry.value;
    final name = escape(look['name']);
    final colours = swatches[entry.key] as Json?;
    String drawn(String attribute, Object? value) =>
        value == null ? '' : ' $attribute="${escape(jsonEncode(value))}"';
    // Flutter's own libraries have no style presets; their palettes are their
    // Stint edition's.
    final appearance = isReference(entry.key)
        ? drawn('data-palettes', colours?['palettes'])
        : '${drawn('data-styles', look['styles'])}${drawn('data-palettes', look['paletteOptions'])}${drawn('data-style-colours', colours?['styles'])}${drawn('data-style-pairs', look['stylePairs'])}';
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

/// The Desktop and Phone frame widths of a component example.
String frameButtons(String label, {required bool desktopPressed}) =>
    '<div class="frame-options" role="group" aria-label="$label">'
    '<button type="button" data-width="1440" aria-pressed="$desktopPressed" title="Use the available preview width"><i class="monitor" aria-hidden="true"></i>Desktop</button>'
    '<button type="button" data-width="390" aria-pressed="false" title="390 px phone frame"><i class="phone" aria-hidden="true"></i>Phone</button>'
    '</div>';

/// A labelled row of one-choice chips, which a script fills: hidden until it does.
String chipRow(String id, String label, String set) =>
    '<div class="prow" hidden><span class="prow-label" id="$id">$label</span>'
    '<div class="chips" role="radiogroup" aria-labelledby="$id" data-set="$set"></div></div>';

/// A segmented one-choice control. Each option is its value, its label and, optionally, an icon
/// class and the language of its label.
String segment(String set, String labelledBy, List<List<String>> options) {
  final buttons = [
    for (final (i, o) in options.indexed)
      '<button type="button" class="opt" role="radio" data-value="${o[0]}" aria-checked="false" tabindex="${i == 0 ? 0 : -1}"'
          '${o.length > 3 ? ' lang="${o[3]}"' : ''}>'
          '${o.length > 2 && o[2].isNotEmpty ? '<i class="${o[2]}" aria-hidden="true"></i>' : ''}'
          '<span class="lbl" data-t="${o[1]}">${o[1]}</span></button>',
  ];
  return '<div class="segc" role="radiogroup" aria-labelledby="$labelledBy" data-set="$set">${buttons.join()}</div>';
}

/// A row of page actions.
String actions(List<String> links) =>
    '<div class="home-actions">${links.join()}</div>';

/// A link that leaves the docs, marked with an arrow.
String external(String href, String text) =>
    '<a href="$href">$text <span aria-hidden="true">↗</span></a>';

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
  String? script,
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
      'inDocs': slug == 'stint' ? '' : ' aria-current="true"',
      'inStint': slug == 'stint' ? ' aria-current="page"' : '',
      'repository': repository,
      'nav': nav(slug, root),
      'favicon': versioned('assets/favicon.svg'),
      'styles': versioned('site.css'),
      'navigation': versioned('navigation.js'),
      'scripts': script == null
          ? ''
          : '<script defer src="$root${versioned(script)}"></script>',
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
  String chips(LookGroup group) => group.looks
      .map(
        (e) =>
            '<button type="button" data-look="${e.key}" data-name="${escape(e.value['name'])}" data-package="${e.value['package']}" data-swatch="${e.value['swatch']}" data-picture="${versioned(picture(e.key))}" aria-pressed="${e.key == start}"><i aria-hidden="true" style="background:${e.value['swatch']}"></i>${escape(e.value['name'])}</button>',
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
      '${numberWord(ours.length)} design systems for Flutter, one package per look, all built on one foundation, ui_core. Try each one’s components side by side, then add it to your app.';
  pageFile(
    'index.html',
    root: './',
    slug: 'home',
    title: 'Documentation',
    description: intro,
    script: 'home.js',
    content:
        '''
      <div class="page-head"><h1>Flutter Design Systems</h1>${pageText('./', textPath('index'))}
      <p class="lead">${numberWord(ours.length)} design systems for Flutter, one package per look, all built on one foundation, <code>ui_core</code>. Start with the look’s app widget and its default palette. Explore its style presets or bring your own colours, in light and dark themes.</p></div>
      ${actions(['<a class="primary-link" href="#components">Browse components <span aria-hidden="true">↓</span></a>', '<a class="second-link" data-follow-look href="stint/">Try Stint <span aria-hidden="true">→</span></a>'])}
      <div id="start" data-start="$start">
        <section class="step" id="looks"><div class="step-head"><h2 data-step="1">Pick one of ${ours.length} looks</h2><a href="looks/">All design systems <span aria-hidden="true">→</span></a></div><div class="picks">$picks</div>${lookSelect('id="start-look" aria-label="Design system"', options, swatchId: 'start-swatch', selected: start)}</section>
        <div class="home-pair">
          <a class="study-card" data-follow-look href="stint/"><img src="${versioned(picture(start))}" width="1200" height="800" alt="Stint’s Today page in $startName"><span><strong>Stint in <span data-start-name>$startName</span></strong><small>A team planner, built in every look</small><i aria-hidden="true">→</i></span></a>
          <div class="steps">
            <section class="step"><h2 data-step="2">Add its package</h2><div class="pub-add"><code>flutter pub add <span data-start-package>$startPackage</span></code><button type="button" class="copy">Copy</button></div></section>
            <section class="step"><h2 data-step="3">Build with its widgets</h2><p data-start-note${setups[start] == null ? '' : ' hidden'}>Start with the look’s app widget as its README shows, then use its components:</p>$setupBlocks<p><a data-start-readme href="https://pub.dev/packages/$startPackage">$startName on pub.dev</a> · <a data-start-page href="looks/$start/">$startName components</a></p></section>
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
        ? 'Explore the controls in $name and the Dart code behind them.'
        : 'Flutter’s own $reference library, <code>$package</code>, shown beside the design systems for comparison. Each component page shows the $reference widget a Flutter developer would reach for, or says that $reference has none.';
    lookText(id);
    pageFile(
      'looks/$id/index.html',
      root: '../../',
      slug: 'looks/$id',
      fixedLook: id,
      script: reference == null ? 'gallery.js' : null,
      title: e.value['name'],
      description:
          'Explore Flutter components and examples in ${e.value['name']}.',
      content:
          '''
      <div class="breadcrumb"><a href="../">Design systems</a> <span aria-hidden="true">/</span> ${escape(group.name)}</div>
      <div class="page-head"><h1>$name</h1>${pageText('../../', textPath('looks', id))}
      <p class="lead">$lead</p>${e.value['note'] == null ? '' : '\n      <p class="look-note">${escape(e.value['note'])}</p>'}</div>
      <div class="look-bar"><div class="look-pick">${lookPicker('look-directory', selected: id)}</div></div>
      ${actions(['<a class="primary-link" data-follow-look href="../../stint/?look=$id">${studyPackages.containsKey(id) ? 'Try Stint' : 'Explore Stint'} <span aria-hidden="true">→</span></a>', '<div class="look-links">${external('https://pub.dev/packages/$package', 'On pub.dev')}${reference == null ? external('$repository/tree/main/packages/$package', 'Source on GitHub') : ''}</div>'])}
      ${reference == null ? lookFacts(id, e.value) : ''}
      <section class="directory-section"><h2>Components in $name</h2>${componentDirectory('../../', look: id)}</section>''',
    );
  }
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
  if (id == 'gloss') {
    final assets = Directory.fromUri(
      site.uri.resolve('study/gloss_ui/assets/'),
    );
    final destination = Directory.fromUri(
      output.uri.resolve('looks/gloss/code/assets/'),
    );
    destination.createSync(recursive: true);
    for (final file in assets.listSync().whereType<File>()) {
      file.copySync(
        File.fromUri(destination.uri.resolve(file.uri.pathSegments.last)).path,
      );
    }
    fontDownloads = '<p>For Instrument, download <a href="code/assets/IBMPlexSans.ttf" download>IBM Plex Sans</a> and its <a href="code/assets/IBMPlexSans-OFL.txt" download>font licence</a>. Declare <code>assets/IBMPlexSans.ttf</code> in your Flutter assets and call <code>await loadPorcelainFonts()</code> before starting the app.</p>';
  }
  final recipeLinks = files.where((file) => file.path.endsWith('.dart')).map((
    file,
  ) {
    final relative = file.path.substring(source.path.length);
    return '<li><a href="code/$relative" download>${escape(relative)}</a></li>';
  }).join();
  final parts = (look['parts'] as Map).entries
      .map(
        (entry) =>
            '<li><a href="https://pub.dev/documentation/$package/latest/${entry.value}"><code>${escape(entry.key)}</code></a></li>',
      )
      .join();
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
      for (final palette in [
        'preset',
        for (final p in look['paletteOptions'] as List) p['id'] as String,
      ])
        '<template data-sample="$style/$palette">${breakImports(escape(presetSamples['$id/$style/$palette']!))}</template>',
  ].join();
  final paletteCode = File.fromUri(source.uri.resolve('palettes.dart'))
      .readAsStringSync();
  // A look with one style has nothing to compare: one app, in its palettes, the first of them its own.
  final presets = (look['styles'] as Map).length > 1;
  final palettes = [
    for (final p in look['paletteOptions'] as List) p['name'] as String,
  ];
  final palettesNote = presets
      ? '$name ships its default palette. These five additional palettes use the package’s public API.'
      : '${palettes.first} is $name’s own palette. The ${numberWord(palettes.length - 1).toLowerCase()} others use the package’s public API.';
  // A picture of every style side by side, by day and by night, where a look has one.
  final picture = look['stylesPicture'] as Map?;
  final stylesPicture = picture == null
      ? ''
      : '<figure class="styles-picture">${[
          for (final (mode, words) in [('day', 'in light mode'), ('night', 'in dark mode')]) '<img src="../../${versioned('assets/${picture[mode]}')}" alt="${escape(picture['alt'] as String)}, $words" width="${picture['width']}" height="${picture['height']}" loading="lazy" decoding="async">',
        ].join()}<figcaption>${escape(picture['caption'] as String)}</figcaption></figure>\n';
  return '''
<section class="look-facts" id="styles"><h2>${presets ? 'Style presets' : 'Palettes'}</h2>
<p>${presets ? 'Compare the same Stint workspace in $name’s default style and a preset. Choose a palette for both, or keep each preset’s own colours.' : 'The Stint workspace in $name. Choose a palette and a brightness.'}</p>
$stylesPicture<div class="rows gallery-rows">${chipRow('label-gallery-style', 'Style', 'preset')}${chipRow('label-gallery-palette', 'Palette', 'palette')}<div class="prow"><span class="prow-label" id="label-brightness">Brightness</span><div>${segment('brightness', 'label-brightness', [
    ['day', 'Light'],
    ['night', 'Dark'],
  ])}</div></div></div>
<div class="preset-pair">${presets ? '<figure><figcaption>Default</figcaption><div class="mini-app" aria-busy="true"><iframe title="Default Stint workspace"></iframe></div></figure>\n' : ''}<figure><figcaption id="preset-name"${presets ? '' : ' hidden'}></figcaption><div class="mini-app" aria-busy="true"><iframe title="${presets ? 'Selected preset in Stint' : 'Stint workspace'}"></iframe></div></figure></div>
<p><a class="second-link" id="gallery-stint" href="../../stint/?look=$id">Open this ${presets ? 'style' : 'palette'} in Stint →</a></p>
<h3>Use this ${presets ? 'preset' : 'palette'}</h3><pre tabindex="0"><code id="preset-code"></code></pre>$sampleTemplates
<details id="style-recipe"><summary>See the selected style’s Dart recipe</summary><pre tabindex="0"><code id="selected-recipe"></code></pre></details>$recipeTemplates
<details><summary>Download the Dart recipes</summary><ul>$recipeLinks</ul>$fontDownloads</details>
${look['corners'] == null ? '' : '<p>${escape(look['corners'])}</p>'}
${presets ? '</section>\n<section class="look-facts" id="palettes"><h2>Palettes</h2><p>' : '<p id="palettes">'}$palettesNote Select a swatch to preview it above.</p>
<div id="palette-swatches" class="swatch-grid"></div>
<details><summary>Copy palette definitions</summary><button type="button" class="copy" data-copy-palette>Copy Dart</button><pre tabindex="0"><code id="all-palette-code">${escape(paletteCode)}</code></pre></details></section>
<section class="look-facts"><h2>More in $name</h2><ul>$parts</ul></section>''';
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
    script: 'stint.js',
    content:
        '''
      <div class="stint-app">
        <div class="stint-bar"><h1>Stint</h1><p class="lead">One team planner, built in every look</p>
          <span class="frame-size" hidden></span><a class="open-preview" href="../examples/?stint=$first" target="_blank" rel="noopener">Open full app <span aria-hidden="true">↗</span></a>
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

/// The Stint page's settings, in one column: the design system, the style and
/// palette, then the app's own settings, each as wide as the column under its
/// name. At 1200 px and wider they sit beside the app and hold the
/// design-system menu; below, they open as a drawer from the Customise button
/// and name the look. Each choice changes the running app in place; the
/// palettes stay hidden until the edition names them.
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
  String toggle(String key, String label) =>
      '<button type="button" class="toggle" data-toggle="$key" aria-pressed="false">$label<i class="box" aria-hidden="true"></i></button>';
  return '<section class="settings" id="settings" aria-labelledby="settings-title">'
      '<div class="s-head"><h2 id="settings-title" tabindex="-1">Customise</h2>'
      '<button type="button" class="drawer-close" aria-label="Close">×</button></div>'
      '<div class="sgroup"><div class="sg-head"><span class="sg-title"><span class="label">Design system</span><span class="look-name"></span></span>'
      '<a id="look-details" href="../looks/$first/">About this look</a></div><div class="ds-slot"></div></div>'
      '<div class="settings-body">'
      '${chips('label-style', 'Style', 'preset')}'
      '${chips('label-palette', 'Palette', 'accent')}'
      '${choice('width', 'Device', [
        ['1440', 'Desktop', 'monitor'],
        ['820', 'Tablet', 'tablet'],
        ['390', 'Phone', 'phone'],
      ])}'
      '${choice('theme', 'Theme', [
        ['day', 'Light'],
        ['night', 'Dark'],
      ])}'
      '${choice('scale', 'Text size', [
        ['1', '100%'],
        ['1.5', '150%'],
        ['2', '200%'],
      ])}'
      '${choice('density', 'Density', [
        ['standard', 'Standard'],
        ['compact', 'Compact'],
      ], '<span class="seg-off" hidden></span>')}'
      '${choice('lang', 'Language', [
        ['en', 'English', '', 'en'],
        ['ar', 'العربية', '', 'ar'],
        ['zh', '简体中文', '', 'zh-Hans'],
        ['es', 'Español', '', 'es'],
      ])}'
      '<div class="sgroup" role="group" aria-labelledby="group-access"><span class="sg-title" id="group-access">Accessibility</span>'
      '<div class="toggles">${[toggle('motion', 'Reduce motion'), toggle('bold', 'Bold text'), toggle('targets', 'Show tap targets'), toggle('reader', 'Show screen reader stops')].join()}</div></div>'
      '<p class="quick-note" id="quick-note" hidden></p>'
      '</div></section>';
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

import 'dart:convert';
import 'dart:io';

import 'readme_looks.dart' show byName, readmeLooks;
import 'version.dart';

/// Flutter's own libraries, shown beside the design systems for comparison.
/// They are named here as well as in looks.json, so that dropping them from
/// looks.json fails this check instead of quietly leaving the site.
const references = {'material': 'Material', 'cupertino': 'Cupertino'};

/// The design systems the site shows, named here as well as in looks.json,
/// so that dropping one from looks.json fails this check too.
const designSystems = [
  'ant',
  'appliance',
  'brutal',
  'carbon',
  'civic',
  'clay',
  'comic',
  'cyberdeck',
  'fluent2',
  'frosted',
  'gloss',
  'hologram',
  'hyper',
  'keycap',
  'lacquer',
  'ledger',
  'liquid_glass',
  'material_expressive',
  'minimal',
  'neumorphism',
  'northern_lights',
  'nothing',
  'one_ui',
  'mac_os_9',
  'pixel_art',
  'polariscope',
  'retro_desktop',
  'sketch',
  'spectrum',
  'streamline',
  'studio',
  'terminal',
  'weui',
  'windows_95',
];

/// Fails when a look the site should show is missing: every design system in
/// looks.json and Flutter's Material and Cupertino, each with its Stint
/// edition, preview theme and an entry in every component. Every design system
/// is in one of the groups of look_groups.json, and the repository's README
/// lists the same groups. No component page says a look lacks a part its
/// package has, and no version the site asks for rules out the one here. Given a built site (`build/site/docs`), it also
/// checks each look's page, its place in the home page's and Stint's groups,
/// its Stint edition and its part of every component page, and that every page
/// loads its scripts, styles and icon with the version of their content and,
/// once the example apps are built, names that build, whose apps share one
/// CanvasKit. Every page but Stint has
/// its text, with the page's own code and links that lead somewhere, and a look
/// whose package carries a skill for coding agents says how to get it.
///
///   dart tool/check_site_looks.dart [built docs directory]
void main(List<String> args) {
  final site = File.fromUri(Platform.script).parent.parent;
  final looks = (jsonDecode(
    File.fromUri(site.uri.resolve('looks.json')).readAsStringSync(),
  ) as Map).cast<String, Map>();
  final problems = <String>[];
  for (final MapEntry(key: id, value: name) in references.entries) {
    if (looks[id]?['reference'] != name) {
      problems.add('looks.json does not list $id as Flutter’s $name library');
    }
  }
  final ours = [
    for (final MapEntry(key: id, value: look) in looks.entries)
      if (look['reference'] == null) id,
  ];
  for (final id in designSystems) {
    if (!ours.contains(id)) problems.add('looks.json does not list $id');
  }
  final groups = (jsonDecode(
    File.fromUri(site.uri.resolve('look_groups.json')).readAsStringSync(),
  ) as Map).cast<String, Map>();
  for (final id in ours) {
    final group = looks[id]!['group'];
    if (!groups.containsKey(group)) {
      problems.add(
        group == null
            ? 'looks.json gives $id no group'
            : 'looks.json puts $id in $group, which look_groups.json does not have',
      );
    }
  }
  final grouped = {
    for (final MapEntry(key: id, value: group) in groups.entries)
      group['name'] as String: [
        for (final look in ours)
          if (looks[look]!['group'] == id) look,
      ]..sort((a, b) => byName(looks[a]!, looks[b]!)),
  };
  for (final MapEntry(key: name, value: members) in grouped.entries) {
    if (members.isEmpty) problems.add('no look is in the group $name');
  }
  for (final id in ours) {
    final styles = looks[id]!['styles'] as Map;
    for (final MapEntry(key: old, value: now)
        in ((looks[id]!['renamedStyles'] as Map?) ?? const {}).entries) {
      if (styles.containsKey(old)) {
        problems.add('looks.json renames $id’s $old, which is a style still');
      }
      if (!styles.containsKey(now)) {
        problems.add(
          'looks.json renames $id’s $old to $now, which is no style',
        );
      }
    }
  }
  problems.addAll(readmeGroups(site.parent, looks, groups));
  final expected = [...ours, ...references.keys];
  final components =
      Directory.fromUri(site.uri.resolve('examples/lib/components/'))
          .listSync()
          .whereType<Directory>()
          .map((d) => d.uri.pathSegments[d.uri.pathSegments.length - 2])
          .toList()
        ..sort();
  for (final id in expected) {
    final package = looks[id]?['package'] as String? ?? '${id}_ui';
    final edition = 'stint_${package.replaceFirst(RegExp(r'_ui$'), '')}';
    for (final path in [
      'study/$package/lib/$edition.dart',
      'examples/lib/$id/theme.dart',
      for (final slug in components)
        'examples/lib/components/$slug/$id/api.json',
    ]) {
      if (!File.fromUri(site.uri.resolve(path)).existsSync()) {
        problems.add('$id: no site/$path');
      }
    }
  }
  if (problems.isEmpty) problems.addAll(wrongGaps(site, looks, components));
  problems.addAll(wrongPins(site));
  if (args.isNotEmpty) {
    final docs = Directory(args.single).absolute.path;
    String read(String path) {
      final file = File('$docs/$path');
      if (file.existsSync()) return file.readAsStringSync();
      problems.add('the build has no $path');
      return '';
    }

    final home = read('index.html');
    final stint = read('stint/index.html');
    final listed = {...grouped, 'Flutter’s own libraries': references.keys};
    final cards = {
      for (final m in RegExp(
        r'<h3 class="look-group">([^<]+)</h3>(.*?)</ul>',
        dotAll: true,
      ).allMatches(home))
        m[1]!: RegExp(r'data-look-id="(\w+)"')
            .allMatches(m[2]!)
            .map((m) => m[1]!),
    };
    final menu = {
      for (final m in RegExp(
        r'<optgroup label="([^"]+)">(.*?)</optgroup>',
        dotAll: true,
      ).allMatches(stint))
        m[1]!: RegExp(r'<option value="(\w+)"')
            .allMatches(m[2]!)
            .map((m) => m[1]!),
    };
    for (final (page, shown) in [('the home page', cards), ('Stint', menu)]) {
      String lists(Map<String, Iterable<String>> groups) =>
          [for (final g in groups.entries) '${g.key}: ${g.value.join(', ')}']
              .join('; ');
      if (lists(shown) != lists(listed)) {
        problems.add('$page lists ${lists(shown)}, not ${lists(listed)}');
      }
    }
    final appearances = {
      for (final script in ['site.js', 'stint.js'])
        script: jsonDecode(
          RegExp(
                r'^const lookAppearances = (\{.*\});$',
                multiLine: true,
              ).firstMatch(read(script))?[1] ??
              '{}',
        ) as Map,
    };
    for (final id in expected) {
      read('looks/$id/index.html');
      for (final MapEntry(key: old, value: now)
          in ((looks[id]!['renamedStyles'] as Map?) ?? const {}).entries) {
        if (!read('presets/$id/$old/index.html').contains("'../$now/'")) {
          problems.add('presets/$id/$old/ does not lead to $now');
        }
      }
      if (!home.contains('href="./looks/$id/"')) {
        problems.add('the home page does not list $id');
      }
      if (!RegExp('<option value="$id"[^>]* data-study="true"')
          .hasMatch(stint)) {
        problems.add('Stint offers no $id edition');
      }
      for (final slug in components) {
        read('$slug/parts/$id.html');
        final carried = [
          for (final m in RegExp(
            r'<option value="(\w+)"[^>]* data-(?:styles|palettes)=',
          ).allMatches(read('$slug/$id/index.html')))
            m[1]!,
        ];
        if (carried.length != 1 || carried.single != id) {
          problems.add(
            '$slug/$id/ carries the colours of ${carried.isEmpty ? 'no look' : carried.join(', ')}, not its own alone',
          );
        }
      }
      for (final MapEntry(key: script, value: all) in appearances.entries) {
        if (!chipColours(id, all[id], looks[id]!)) {
          problems.add('$script has no chip colours for $id');
        }
      }
    }
    problems
      ..addAll(staleAddresses(Directory(docs)))
      ..addAll(wrongEngines(Directory(docs)))
      ..addAll(texts(Directory(docs), expected, components))
      ..addAll(skills(Directory(docs), site, looks));
  }
  if (problems.isNotEmpty) {
    for (final problem in problems.take(40)) {
      stderr.writeln(problem);
    }
    stderr.writeln(
      '${problems.length} missing; expected ${expected.length} looks: ${expected.join(', ')}',
    );
    exitCode = 1;
    return;
  }
  stdout.writeln(
    '${expected.length} looks: ${ours.length} design systems and Flutter’s ${references.values.join(' and ')}, each with its Stint edition and ${components.length} components${args.isEmpty ? '' : ', all in the build'}.',
  );
}

/// The packages of this repository the site asks for in a version that rules
/// out the one they have here: `^0.2.1` takes no 0.3.0. A build on the packages
/// in packages/ doesn't notice, and once they are released the site no longer
/// resolves.
List<String> wrongPins(Directory site) {
  final version = RegExp(r'^version: (\d+)\.(\d+)\.(\d+)', multiLine: true);
  final pin = RegExp(r'^  (\w+): \^(\d+)\.(\d+)\.(\d+)', multiLine: true);
  List<int> numbers(RegExpMatch m, int from) => [
    for (var i = from; i < from + 3; i++) int.parse(m[i]!),
  ];
  final problems = <String>[];
  for (final path in [
    'pubspec.yaml',
    'examples/pubspec.yaml',
    for (final edition in Directory.fromUri(
      site.uri.resolve('study/'),
    ).listSync())
      if (edition is Directory)
        'study/${edition.uri.pathSegments.reversed.elementAt(1)}/pubspec.yaml',
  ]) {
    final asks = File.fromUri(site.uri.resolve(path));
    if (!asks.existsSync()) continue;
    for (final m in pin.allMatches(asks.readAsStringSync())) {
      final package = File.fromUri(
        site.uri.resolve('../packages/${m[1]}/pubspec.yaml'),
      );
      if (!package.existsSync()) continue;
      final here = numbers(version.firstMatch(package.readAsStringSync())!, 1);
      final least = numbers(m, 2);
      // A caret holds the first number that isn't 0, and all before it.
      final held = least.indexWhere((n) => n > 0);
      final next = [for (var i = 0; i < 3; i++) here[i].compareTo(least[i])]
          .indexWhere((order) => order != 0);
      if (next < 0 || (next > held && here[next] > least[next])) continue;
      problems.add(
        'site/$path asks for ${m[1]} ^${least.join('.')}, which rules out '
        'the ${here.join('.')} here',
      );
    }
  }
  return problems;
}

/// The components a look's page says it lacks ("gap" in its api.json) although
/// its package has a part of that name: the component's title, or what three
/// or more of the other looks call theirs. A gap may tell of such a part
/// itself, as when a split view can't be dragged to size, but not deny it.
List<String> wrongGaps(
  Directory site,
  Map<String, Map> looks,
  List<String> components,
) {
  final folder = site.uri.resolve('examples/lib/components/');
  Map read(String path) =>
      jsonDecode(File.fromUri(folder.resolve(path)).readAsStringSync()) as Map;
  // A name's words, less the last one where some looks leave it out: a
  // TreeView is a Tree, a RulerPicker a Ruler, a ComboBox a Combobox.
  String plainName(String name) => name
      .replaceAll(RegExp(r'[^A-Za-z0-9]'), '')
      .toLowerCase()
      .replaceFirst(RegExp(r'(?<=.)(view|picker)$'), '');
  final apis = {
    for (final slug in components)
      slug: {for (final id in looks.keys) id: read('$slug/$id/api.json')},
  };
  // What a look's names begin with, such as Frosted or RetroDesktop.
  final prefixes = <String, String>{};
  for (final id in looks.keys) {
    for (final api in apis.values) {
      if (api[id]!['widget'] case final String widget) {
        final name = widget.replaceFirst(RegExp('^show'), '');
        var prefix = prefixes[id] ?? name;
        while (!name.startsWith(prefix)) {
          prefix = prefix.substring(0, prefix.length - 1);
        }
        prefixes[id] = prefix;
      }
    }
  }
  String bare(String id, String name) => plainName(
    name
        .replaceFirst(RegExp('^show'), '')
        .replaceFirst(prefixes[id] ?? '', '')
        .split('.')
        .first,
  );
  final problems = <String>[];
  final exported = <String, Set<String>>{};
  for (final MapEntry(key: slug, value: api) in apis.entries) {
    final used = <String, int>{};
    for (final MapEntry(key: id, value: config) in api.entries) {
      if (config['widget'] case final String widget) {
        final name = bare(id, widget);
        used[name] = (used[name] ?? 0) + 1;
      }
    }
    final title = plainName(read('$slug/component.json')['title'] as String);
    final names = {
      title,
      for (final MapEntry(key: name, value: count) in used.entries)
        if (count > 2 && name.isNotEmpty) name,
    };
    for (final MapEntry(key: id, value: config) in api.entries) {
      final gap = config['gap'];
      if (gap is! String) continue;
      final package = looks[id]!['package'] as String? ?? '${id}_ui';
      final parts = exported[package] ??= exports(site, package);
      for (final part in parts) {
        if (!part.contains(RegExp('^(?:show)?${prefixes[id] ?? ''}')) ||
            // Flutter's own names mean other things: its Stepper is a list of steps.
            !(references.containsKey(id) ? {title} : names).contains(
              bare(id, part),
            )) {
          continue;
        }
        final words = part
            .replaceFirst(RegExp('^show'), '')
            .replaceFirst(prefixes[id] ?? '', '')
            .replaceAllMapped(RegExp('(?<=[a-z])[A-Z]'), (m) => ' ${m[0]}')
            .toLowerCase();
        final told = RegExp(
          '(no |without (?:a |an )?)?(?:$words|${part.toLowerCase()})\\b',
        );
        final mentions = told.allMatches(gap.toLowerCase());
        if (mentions.isNotEmpty && mentions.every((m) => m[1] == null)) {
          continue;
        }
        problems.add(
          'components/$slug/$id says "$gap", but $package has $part',
        );
      }
    }
  }
  return problems;
}

/// The folder of [package]: the one the site is built on, or the repository's own
/// before the site's packages are resolved.
Uri packageFolder(Directory site, String package) {
  final config = File.fromUri(
    site.uri.resolve('.dart_tool/package_config.json'),
  );
  var root = site.uri.resolve('../packages/$package/');
  if (config.existsSync()) {
    for (final entry
        in (jsonDecode(config.readAsStringSync()) as Map)['packages'] as List) {
      if ((entry as Map)['name'] == package) {
        root = config.uri.resolve('${entry['rootUri']}/');
      }
    }
  }
  return root;
}

/// The public names of [package]: what its library exports from its own files.
Set<String> exports(Directory site, String package) {
  final root = packageFolder(site, package);
  final export = RegExp(r"^export\s+'([^']+)'([^;]*);", multiLine: true);
  final declared = RegExp(
    r'^(?:(?:abstract|base|final|interface|sealed|mixin) )*(?:class|enum|typedef|mixin|extension type) (\w+)'
    r'|^[\w<>?., ]+ (show[A-Z]\w*)[<(]',
    multiLine: true,
  );
  final seen = <Uri, Set<String>>{};
  Set<String> namesOf(Uri library) {
    if (seen[library] case final names?) return names;
    final names = seen[library] = <String>{};
    final file = File.fromUri(library);
    if (!file.existsSync()) return names;
    final text = file.readAsStringSync();
    for (final m in declared.allMatches(text)) {
      final name = m[1] ?? m[2]!;
      if (!name.startsWith('_')) names.add(name);
    }
    for (final m in export.allMatches(text)) {
      final uri = Uri.parse(m[1]!);
      if (uri.hasScheme && !m[1]!.startsWith('package:$package/')) continue;
      final from = namesOf(
        uri.hasScheme
            ? root.resolve('lib/${uri.pathSegments.skip(1).join('/')}')
            : library.resolveUri(uri),
      );
      List<String> listed(String word) => [
        for (final part in RegExp(
          '\\b$word\\s+([\\w\\s,]+?)(?=\\bshow\\b|\\bhide\\b|\$)',
        ).allMatches(m[2]!))
          ...part[1]!.split(',').map((name) => name.trim()),
      ];
      final shown = listed('show'), hidden = listed('hide');
      names.addAll([
        for (final name in from)
          if ((shown.isEmpty || shown.contains(name)) && !hidden.contains(name))
            name,
      ]);
    }
    return names;
  }

  return namesOf(root.resolve('lib/$package.dart'));
}

/// What is wrong with the looks' tables in the repository's README: each of
/// [groups] is a heading with its line and a row for each of its looks, by name.
List<String> readmeGroups(
  Directory repository,
  Map<String, Map> looks,
  Map<String, Map> groups,
) {
  final readme = File.fromUri(repository.uri.resolve('README.md'))
      .readAsStringSync();
  final headings = [
    for (final m in RegExp(
      r'^### (.+)\n\n(.+)$',
      multiLine: true,
    ).allMatches(readme))
      '${m[1]}: ${m[2]}',
  ].join('\n');
  final wanted = [
    for (final group in groups.values) '${group['name']}: ${group['line']}',
  ].join('\n');
  return [
    if (headings != wanted) 'README.md has the groups $headings, not $wanted',
    if (headings == wanted && readmeLooks(readme, looks, groups) != readme) 'README.md does not list the looks as looks.json does: run dart site/tool/readme_looks.dart',
  ];
}

/// What is wrong with the skills for coding agents: a look whose package carries
/// one says on its page, in its text and on the home page how to get it, by its
/// name, and a look whose package has none says nothing of one.
List<String> skills(Directory docs, Directory site, Map<String, Map> looks) {
  final problems = <String>[];
  final command = RegExp(r'dart run skills@ get --skill ([\w-]+)');
  final home = File('${docs.path}/index.html').readAsStringSync();
  for (final MapEntry(key: id, value: look) in looks.entries) {
    final folder = Directory.fromUri(
      packageFolder(site, look['package'] as String).resolve('skills/'),
    );
    final carried = [
      if (look['reference'] == null && folder.existsSync())
        for (final skill in folder.listSync())
          if (File('${skill.path}/SKILL.md').existsSync())
            skill.uri.pathSegments.where((part) => part.isNotEmpty).last,
    ];
    final offered = RegExp('data-look="$id"[^>]* data-skill="([^"]*)"')
        .firstMatch(home)?[1];
    if (look['reference'] == null && offered != carried.join()) {
      problems.add(
        'the home page offers $id the skill "$offered", not "${carried.join()}"',
      );
    }
    for (final path in ['looks/$id/index.html', 'looks/$id.md']) {
      final told = [
        for (final m in command.allMatches(
          File('${docs.path}/$path').readAsStringSync(),
        ))
          m[1]!,
      ];
      if (told.join() != carried.join()) {
        problems.add(
          '$path tells of the skill "${told.join()}", not "${carried.join()}"',
        );
      }
    }
  }
  return problems;
}

/// What is wrong with the pages' texts in [docs]: a page without one, a link to
/// a page of this site that the build does not have, and code that is not the
/// page's own.
List<String> texts(
  Directory docs,
  List<String> looks,
  List<String> components,
) {
  final problems = <String>[];
  final links = RegExp(
    r'https://wenkaifan0720\.github\.io/flutter_design_systems/docs/([\w./-]*[\w/])',
  );
  String read(String path) {
    final file = File('${docs.path}/$path');
    if (!file.existsSync()) {
      problems.add('the build has no $path');
      return '';
    }
    final text = file.readAsStringSync();
    for (final m in links.allMatches(text)) {
      final target = '${docs.path}/${m[1]}';
      if (!File(target).existsSync() &&
          !File('$target/index.html').existsSync()) {
        problems.add('$path links to ${m[1]}, which the build does not have');
      }
    }
    return text;
  }

  final source = RegExp(
    r'<pre[^>]* aria-label="Dart source"><code>(.*?)</code></pre>',
    dotAll: true,
  );
  final block = RegExp(r'```dart\n(.*?)\n```', dotAll: true);
  // A word said twice, and a name in the plural with an ending too many.
  final code = RegExp(r'```.*?```', dotAll: true);
  final slip = RegExp(r'\b([A-Za-z]+) \1\b|\w+[^\WsS]s’s\b');
  for (final file in docs.listSync(recursive: true).whereType<File>()) {
    if (!file.path.endsWith('.md')) continue;
    final slips = {
      for (final m in slip.allMatches(
        file.readAsStringSync().replaceAll(code, ''),
      ))
        m[0]!,
    };
    for (final words in slips) {
      problems.add(
        '${file.path.substring(docs.path.length + 1)} says "$words"',
      );
    }
  }
  final llms = read('llms.txt');
  read('index.md');
  read('looks.md');
  for (final id in looks) {
    if (read('looks/$id.md').isNotEmpty &&
        !llms.contains('/docs/looks/$id.md)') &&
        !references.containsKey(id)) {
      problems.add('llms.txt does not list $id');
    }
  }
  for (final slug in components) {
    if (!llms.contains('/docs/$slug.md)')) {
      problems.add('llms.txt does not list $slug');
    }
    read('$slug.md');
    for (final id in looks) {
      final page = File('${docs.path}/$slug/parts/$id.html');
      if (!page.existsSync()) continue;
      final shown = [
        for (final m in source.allMatches(page.readAsStringSync()))
          plain(m[1]!.replaceAll(RegExp('<[^>]+>'), '')).trim(),
      ];
      final written = [
        for (final m in block.allMatches(read('$slug/$id.md'))) m[1]!.trim(),
      ];
      if (shown.join('\n\n') != written.join('\n\n')) {
        problems.add('$slug/$id.md does not have the code of its page');
      }
    }
  }
  return problems;
}

/// [html] with its character references written out.
String plain(String html) => html
    .replaceAll('&quot;', '"')
    .replaceAll('&#39;', "'")
    .replaceAll('&#47;', '/')
    .replaceAll('&lt;', '<')
    .replaceAll('&gt;', '>')
    .replaceAll('&amp;', '&');

/// The addresses in the pages of [docs] that a browser could answer with a file
/// of an earlier build: a script, a style sheet, an icon or a picture without
/// the version of its content, and a page that doesn't name the build of its
/// previews.
List<String> staleAddresses(Directory docs) {
  final versions = <String, String>{};
  final problems = <String>[];
  void check(String page, Uri from, String address) {
    final target = from.resolve(address.replaceAll('&amp;', '&'));
    if (target.scheme != 'file') return;
    final file = File(target.replace(query: '').toFilePath());
    if (!file.existsSync()) {
      problems.add('$page loads $address, which the build does not have');
    } else if (target.queryParameters['v'] !=
        (versions[file.path] ??= versionOf(file))) {
      problems.add('$page loads $address without the version of its content');
    }
  }

  final loads = RegExp(
    r'<(?:script|img)\b[^>]*? src="([^"]+)"|<link\b[^>]*? href="([^"]+)"',
  );
  final built = [
    'examples',
    'examples-wasm',
  ].any((app) => File('${docs.path}/$app/index.html').existsSync());
  for (final file in docs.listSync(recursive: true).whereType<File>()) {
    final page = file.path.substring(docs.path.length + 1);
    if (page.startsWith(RegExp('(examples(-wasm)?|canvaskit)/'))) continue;
    if (page.endsWith('.css')) {
      for (final m in RegExp(
        r'url\("([^"]+)"\)',
      ).allMatches(file.readAsStringSync())) {
        check(page, file.uri, m[1]!);
      }
    }
    if (!page.endsWith('.html')) continue;
    final text = file.readAsStringSync();
    for (final m in loads.allMatches(text)) {
      check(page, file.uri, m[1] ?? m[2]!);
    }
    if (built && text.contains(' data-build=""')) {
      problems.add('$page does not name the build of its previews');
    }
  }
  return problems;
}

/// The apps of [docs] that don't load the site's one CanvasKit
/// (`docs/canvaskit/<name of its content>/`) or still have a copy of their own.
List<String> wrongEngines(Directory docs) {
  final problems = <String>[];
  for (final app in ['examples', 'examples-wasm']) {
    final index = File('${docs.path}/$app/index.html');
    if (!index.existsSync()) continue;
    final folder = RegExp(r'src="(\w+)/flutter_bootstrap\.js"')
        .firstMatch(index.readAsStringSync())?[1];
    final scripts = '${docs.path}/$app/$folder';
    final engine = RegExp(
      r"'\.\./\.\./(canvaskit/\w+)/'",
    ).firstMatch(File('$scripts/flutter_bootstrap.js').readAsStringSync())?[1];
    if (engine == null || Directory('$scripts/canvaskit').existsSync()) {
      problems.add('docs/$app/ does not share its CanvasKit');
      continue;
    }
    for (final name in [
      'canvaskit',
      'chromium/canvaskit',
      'skwasm',
      'skwasm_heavy',
    ]) {
      for (final end in ['js', 'wasm']) {
        if (!File('${docs.path}/$engine/$name.$end').existsSync()) {
          problems.add(
            'docs/$app/ loads docs/$engine/, which has no $name.$end',
          );
        }
      }
    }
  }
  return problems;
}

/// Whether [appearance], what a script has of [id], names its chip colours in
/// light and dark mode: every style's for a design system, every palette's
/// for Flutter's own libraries.
bool chipColours(String id, Object? appearance, Map look) {
  if (appearance is! Map) return false;
  final reference = references.containsKey(id);
  final drawn = appearance[reference ? 'palettes' : 'styleColours'];
  bool painted(Object? colours) =>
      colours is Map &&
      [
        colours['day'],
        colours['night'],
      ].every((c) => c is List && c.isNotEmpty);
  return reference
      ? drawn is List && drawn.isNotEmpty && drawn.every(painted)
      : drawn is Map &&
            drawn.keys.toSet().containsAll((look['styles'] as Map).keys) &&
            drawn.values.every(painted);
}

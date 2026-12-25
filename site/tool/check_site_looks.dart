import 'dart:convert';
import 'dart:io';

import 'version.dart';

/// Flutter's own libraries, shown beside the design systems for comparison.
/// They are named here as well as in looks.json, so that dropping them from
/// looks.json fails this check instead of quietly leaving the site.
const references = {'material': 'Material', 'cupertino': 'Cupertino'};

/// The design systems the site shows, named here as well as in looks.json,
/// so that dropping one from looks.json fails this check too.
const designSystems = [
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
  'keycap',
  'lacquer',
  'ledger',
  'liquid_glass',
  'material_expressive',
  'minimal',
  'neumorphism',
  'pixel_art',
  'polariscope',
  'retro_desktop',
  'sketch',
  'streamline',
  'studio',
  'terminal',
];

/// Fails when a look the site should show is missing: every design system in
/// looks.json and Flutter's Material and Cupertino, each with its Stint
/// edition, preview theme and an entry in every component. Every design system
/// is in one of the groups of look_groups.json, and the repository's README
/// lists the same groups. Given a built site (`build/site/docs`), it also
/// checks each look's page, its place in the home page's and Stint's groups,
/// its Stint edition and its part of every component page, and that every page
/// loads its scripts, styles and icon with the version of their content and,
/// once the example apps are built, names that build. Every page but Stint has
/// its text, with the page's own code and links that lead somewhere.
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
      ],
  };
  for (final MapEntry(key: name, value: members) in grouped.entries) {
    if (members.isEmpty) problems.add('no look is in the group $name');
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
    for (final id in expected) {
      read('looks/$id/index.html');
      if (!home.contains('href="./looks/$id/"')) {
        problems.add('the home page does not list $id');
      }
      if (!RegExp('<option value="$id"[^>]* data-study="true"')
          .hasMatch(stint)) {
        problems.add('Stint offers no $id edition');
      }
      for (final slug in components) {
        read('$slug/parts/$id.html');
        read('$slug/$id/index.html');
      }
      if (!chipColours(id, stint, looks[id]!)) {
        problems.add('Stint draws no chip colours for $id');
      }
    }
    problems
      ..addAll(staleAddresses(Directory(docs)))
      ..addAll(texts(Directory(docs), expected, components));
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

/// What is wrong with the looks' tables in the repository's README: each of
/// [groups] is a heading with its line and a row for each of its looks.
List<String> readmeGroups(
  Directory repository,
  Map<String, Map> looks,
  Map<String, Map> groups,
) {
  final readme = File.fromUri(repository.uri.resolve('README.md'))
      .readAsStringSync();
  final sections = {
    for (final m in RegExp(
      r'^### (.+)\n+((?:(?!#).*\n)*)',
      multiLine: true,
    ).allMatches(readme))
      m[1]!: m[2]!,
  };
  final names = [for (final group in groups.values) group['name'] as String];
  if (sections.keys.join(', ') != names.join(', ')) {
    return [
      'README.md has the groups ${sections.keys.join(', ')}, not ${names.join(', ')}',
    ];
  }
  final row = RegExp(r'^\| \[`(\w+)`\]', multiLine: true);
  final problems = <String>[];
  for (final MapEntry(key: id, value: group) in groups.entries) {
    final section = sections[group['name']]!;
    if (!section.startsWith('${group['line']}\n')) {
      problems.add(
        'README.md does not say of ${group['name']}: ${group['line']}',
      );
    }
    final listed = row.allMatches(section).map((m) => m[1]).join(', ');
    final members = looks.values
        .where((look) => look['group'] == id)
        .map((look) => look['package'])
        .join(', ');
    if (listed != members) {
      problems.add(
        'README.md lists $listed under ${group['name']}, not $members',
      );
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
  final built = File('${docs.path}/examples/index.html').existsSync();
  for (final file in docs.listSync(recursive: true).whereType<File>()) {
    final page = file.path.substring(docs.path.length + 1);
    if (page.startsWith(RegExp('examples(-wasm)?/'))) continue;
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

/// Whether Stint's design-system select carries [id]'s chip colours, by day
/// and by night: every style's for a design system, every palette's for
/// Flutter's own libraries.
bool chipColours(String id, String stint, Map look) {
  final option = RegExp('<option value="$id"[^>]*>').firstMatch(stint)?[0];
  final reference = references.containsKey(id);
  final attribute = reference ? 'data-palettes' : 'data-style-colours';
  final value = RegExp('$attribute="([^"]*)"').firstMatch(option ?? '')?[1];
  if (value == null) return false;
  final drawn = jsonDecode(plain(value));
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

import 'dart:convert';
import 'dart:io';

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
/// edition, preview theme and an entry in every component. Given a built site
/// (`build/site/docs`), it also checks each look's page, its card on the home
/// page, its Stint edition and its part of every component page.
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
    if (!home.contains('<h3 class="look-group">')) {
      problems.add('the home page has no group for Flutter’s own libraries');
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

/// Whether Stint's design-system select carries [id]'s chip colours, by day
/// and by night: every style's for a design system, every palette's for
/// Flutter's own libraries.
bool chipColours(String id, String stint, Map look) {
  final option = RegExp('<option value="$id"[^>]*>').firstMatch(stint)?[0];
  final reference = references.containsKey(id);
  final attribute = reference ? 'data-palettes' : 'data-style-colours';
  final value = RegExp('$attribute="([^"]*)"').firstMatch(option ?? '')?[1];
  if (value == null) return false;
  final drawn = jsonDecode(
    value
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll('&#47;', '/')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&amp;', '&'),
  );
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

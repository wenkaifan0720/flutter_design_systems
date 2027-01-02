import 'dart:convert';
import 'dart:io';

/// Puts the repository's README in line with looks.json: under each group its
/// looks by name, each row starting with the look's name. A package that has no
/// pages on the site keeps its row as it is, in its place by name.
///
///   dart site/tool/readme_looks.dart
void main() {
  final site = File.fromUri(Platform.script).parent.parent;
  Map<String, Map> read(String path) => (jsonDecode(
    File.fromUri(site.uri.resolve(path)).readAsStringSync(),
  ) as Map).cast<String, Map>();
  final readme = File.fromUri(site.uri.resolve('../README.md'));
  readme.writeAsStringSync(
    readmeLooks(
      readme.readAsStringSync(),
      read('looks.json'),
      read('look_groups.json'),
    ),
  );
}

/// Two entries of looks.json by the names people read, whatever their capitals.
int byName(Map a, Map b) => (a['name'] as String).toLowerCase().compareTo(
  (b['name'] as String).toLowerCase(),
);

/// [readme] with the tables of [groups] as [looks] has them. What a row says of
/// a look stays as it is, and so does the row of a package that isn't in [looks].
String readmeLooks(
  String readme,
  Map<String, Map> looks,
  Map<String, Map> groups,
) {
  final row = RegExp(
    r'^\| ([^|]+) \| (\[`(\w+)`\]\(packages/\w+\) \| .+ \|)$',
    multiLine: true,
  );
  final said = {
    for (final match in row.allMatches(readme)) match[3]!: match[2]!,
  };
  final listed = {for (final look in looks.values) look['package']};
  for (final MapEntry(key: id, value: group) in groups.entries) {
    final members = [
      for (final look in looks.values)
        if (look['group'] == id) look,
    ];
    final table = RegExp(
      '(### ${RegExp.escape(group['name'] as String)}\n\n[^\n]+\n\n\\|[^\n]+\n\\|[- |]+\\|\n)(?:\\|[^\n]+\n)+',
    );
    if (!table.hasMatch(readme)) {
      throw StateError('README.md has no table under ${group['name']}');
    }
    readme = readme.replaceFirstMapped(
      table,
      (match) => [
        match[1]!,
        for (final look in [
          ...members,
          for (final other in row.allMatches(match[0]!))
            if (!listed.contains(other[3]))
              {'name': other[1], 'package': other[3]},
        ]..sort(byName))
          '| ${look['name']} | ${said[look['package']] ?? (throw StateError('README.md has no row for ${look['package']}'))}\n',
      ].join(),
    );
  }
  return readme;
}

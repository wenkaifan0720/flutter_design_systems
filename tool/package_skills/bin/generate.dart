import 'dart:io';

import 'package:package_skills/package_skills.dart';
import 'package:path/path.dart' as p;

/// Writes the skill of each look named, or of every look that has a page:
///
///     dart tool/package_skills/bin/generate.dart frosted
///
/// With --check it writes nothing and fails where a skill is out of date.
Future<void> main(List<String> arguments) async {
  final check = arguments.contains('--check');
  final workspace = Workspace.find(p.dirname(Platform.script.toFilePath()));
  final named = arguments.where((a) => !a.startsWith('-')).toList();
  for (final look in named.isEmpty ? workspace.written : named) {
    final page = LookPage.read(workspace, look);
    final library = await PackageLibrary.open(workspace, page.package);
    final files = await buildSkill(workspace, page, library);
    final folder = skillFolder(workspace, page);
    final stale = staleFiles(folder, files);
    if (check) {
      stale.forEach(stdout.writeln);
      if (stale.isNotEmpty) exitCode = 1;
      continue;
    }
    writeSkill(folder, files);
    final faults = await checkSkill(page, library, files);
    faults.forEach(stderr.writeln);
    if (faults.isNotEmpty) exitCode = 1;
    stdout.writeln(
      '${p.relative(folder.path, from: workspace.root)}: ${files.length} files, '
      '${stale.length} changed, ${faults.length} faults',
    );
  }
}

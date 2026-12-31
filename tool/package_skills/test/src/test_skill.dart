import 'package:flutter_test/flutter_test.dart';
import 'package:package_skills/package_skills.dart';

/// Checks the skill of [look]: that it is what its sources say today, that every
/// name in it exists and that its code compiles.
void testSkill(String look) {
  final workspace = Workspace.find();
  final page = LookPage.read(workspace, look);
  final behind = workspace.docsBehind(page.package);
  late final PackageLibrary library;
  late final Map<String, String> files;
  setUpAll(() async {
    library = await PackageLibrary.open(workspace, page.package);
    // Without the documentation of its release, the skill as it stands.
    files = behind
        ? readSkill(skillFolder(workspace, page))
        : await buildSkill(workspace, page, library);
  });

  test('the skill is up to date', () {
    if (behind) {
      return markTestSkipped(
        'The documentation of this release of ${page.package} comes with '
        'the site.',
      );
    }
    expect(
      staleFiles(skillFolder(workspace, page), files),
      isEmpty,
      reason: 'Run dart tool/package_skills/bin/generate.dart $look',
    );
  });

  test('every name in it exists and its code compiles', () async {
    expect(await checkSkill(page, library, files), isEmpty);
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:package_skills/package_skills.dart';

void main() {
  final workspace = Workspace.find();

  for (final look in workspace.written) {
    group(look, () {
      final page = LookPage.read(workspace, look);
      late final PackageLibrary library;
      late final Map<String, String> files;
      setUpAll(() async {
        library = await PackageLibrary.open(workspace, page.package);
        files = await buildSkill(workspace, page, library);
      });

      test('the skill is up to date', () {
        expect(
          staleFiles(skillFolder(workspace, page), files),
          isEmpty,
          reason: 'Run dart tool/package_skills/bin/generate.dart $look',
        );
      });

      test('every name in it exists and its code compiles', () async {
        expect(await checkSkill(page, library, files), isEmpty);
      }, timeout: const Timeout(Duration(minutes: 5)));
    });
  }

  group('the check finds', () {
    final page = LookPage.read(workspace, 'frosted');
    late final PackageLibrary library;
    setUpAll(() async {
      library = await PackageLibrary.open(workspace, page.package);
    });

    Future<List<String>> faults(String text) =>
        checkSkill(page, library, {'SKILL.md': text});

    test('nothing in text that is right', () async {
      expect(
        await faults(
          'A `FrostedCard` takes `onPressed:`; `FrostedButton.quiet`, '
          '`FrostedListSection(title: …)`, `theme.textTheme.bodySmall`.',
        ),
        isEmpty,
      );
    });

    for (final (what, text, name) in [
      ('a class', 'Use `FrostedThing`.', 'FrostedThing'),
      ('a constructor', 'Use `FrostedButton.loud`.', 'loud'),
      ('a parameter in a call', 'Use `FrostedCard(glow: 2)`.', 'glow'),
      ('a parameter by itself', '`FrostedCard` takes `glow:`.', 'glow'),
      ('a text style', 'Use `theme.textTheme.huge`.', 'huge'),
      (
        'a name in code',
        "```dart\nimport 'package:frosted_ui/frosted_ui.dart';\n"
            'const card = FrostedCard(glow: 2, child: Text(""));\n```',
        'glow',
      ),
      ('a link', 'See [cards](references/cards.md).', 'references/cards.md'),
    ]) {
      test('$what that does not exist', () async {
        final found = await faults(text);
        expect(found, isNotEmpty);
        expect(found.join('\n'), contains(name));
      });
    }
  });
}

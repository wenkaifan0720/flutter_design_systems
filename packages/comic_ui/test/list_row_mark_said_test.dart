// A list row's leading mark that means something (a favourite's heart) says so: an Icon's semanticLabel is read
// first in the row's name, as Material's ListTile reads it, also when the mark keeps its room in a Visibility, and
// then only while it shows; a mark with no label of its own stays out of the name.
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:comic_ui/comic_ui.dart';

import 'support.dart';

Future<void> _pump(
  WidgetTester tester,
  Widget list, {
  double width = 390,
}) async {
  tester.view.physicalSize = Size(width, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    comicApp(
      SingleChildScrollView(
        child: Padding(padding: const EdgeInsets.all(16), child: list),
      ),
      width: width,
    ),
  );
  await tester.pump();
}

const _heart = Icon(ComicGlyphs.heart, semanticLabel: 'Favourite');

// A status of the app's own: shown in the row, read after its words.
class _Shelved extends StatelessWidget {
  const _Shelved();

  @override
  Widget build(BuildContext context) => const Text('On the shelf');
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadComicFonts();
  });

  testWidgets("Material's ListTile reads its leading Icon's label", (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      MaterialApp(
        home: Material(
          child: ListTile(
            leading: _heart,
            title: const Text('Piranesi'),
            subtitle: const Text('Susanna Clarke'),
            onTap: () {},
          ),
        ),
      ),
    );
    expect(find.bySemanticsLabel(RegExp('Favourite')), findsOneWidget);
    semantics.dispose();
  });

  for (final width in [390.0, 1440.0]) {
    testWidgets('a pressing row reads its mark first / $width', (tester) async {
      final semantics = tester.ensureSemantics();
      await _pump(
        tester,
        ComicListSection(
          children: [
            ComicListTile(
              isFirst: true,
              title: const Text('Piranesi'),
              subtitle: const Text('Susanna Clarke'),
              leading: _heart,
              trailing: const ComicTag(Text('Done')),
              onPressed: () {},
            ),
            ComicListTile(
              title: const Text('Stoner'),
              subtitle: const Text('John Williams'),
              trailing: const ComicTag(Text('To read')),
              onPressed: () {},
            ),
          ],
        ),
        width: width,
      );
      expect(
        find.bySemanticsLabel('Favourite, Piranesi, Susanna Clarke, Done'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('Stoner, John Williams, To read'),
        findsOneWidget,
      );
      // Said once, in the row's name.
      expect(find.bySemanticsLabel(RegExp('Favourite')), findsOneWidget);
      semantics.dispose();
    });

    testWidgets(
      "a row with an app's own status reads its mark first / $width",
      (tester) async {
        final semantics = tester.ensureSemantics();
        await _pump(
          tester,
          ComicListTile(
            title: const Text('Piranesi'),
            subtitle: const Text('Susanna Clarke'),
            leading: _heart,
            trailing: const _Shelved(),
            onPressed: () {},
          ),
          width: width,
        );
        expect(
          find.bySemanticsLabel(RegExp('^Favourite, Piranesi, Susanna Clarke')),
          findsOneWidget,
        );
        expect(find.bySemanticsLabel(RegExp('Favourite')), findsOneWidget);
        semantics.dispose();
      },
    );

    testWidgets('a row with an action reads its mark first / $width', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await _pump(
        tester,
        ComicListTile(
          title: const Text('Piranesi'),
          subtitle: const Text('Susanna Clarke'),
          leading: _heart,
          onPressed: () {},
          action: ComicButton(
            size: ComicButtonSize.small,
            onPressed: () {},
            child: const Text('Lend'),
          ),
        ),
        width: width,
      );
      expect(
        find.bySemanticsLabel('Favourite, Piranesi, Susanna Clarke'),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel(RegExp('Favourite')), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('a mark kept in its room speaks while it shows / $width', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await _pump(
        tester,
        ComicListSection(
          children: [
            ComicListTile(
              isFirst: true,
              title: const Text('Piranesi'),
              subtitle: const Text('Susanna Clarke'),
              leading: const Visibility.maintain(child: _heart),
              trailing: const ComicTag(Text('Done')),
              onPressed: () {},
            ),
            ComicListTile(
              title: const Text('Stoner'),
              subtitle: const Text('John Williams'),
              leading: const Visibility.maintain(visible: false, child: _heart),
              trailing: const ComicTag(Text('To read')),
              onPressed: () {},
            ),
          ],
        ),
        width: width,
      );
      expect(
        find.bySemanticsLabel('Favourite, Piranesi, Susanna Clarke, Done'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('Stoner, John Williams, To read'),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel(RegExp('Favourite')), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('a plain row says its mark once / $width', (tester) async {
      final semantics = tester.ensureSemantics();
      await _pump(
        tester,
        const ComicListTile(
          title: Text('Piranesi'),
          subtitle: Text('Susanna Clarke'),
          leading: _heart,
        ),
        width: width,
      );
      expect(find.bySemanticsLabel(RegExp('Favourite')), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('a mark with no label stays out of the name / $width', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await _pump(
        tester,
        ComicListTile(
          title: const Text('Piranesi'),
          subtitle: const Text('Susanna Clarke'),
          leading: const Icon(ComicGlyphs.heart),
          trailing: const ComicTag(Text('Done')),
          onPressed: () {},
        ),
        width: width,
      );
      expect(
        find.bySemanticsLabel('Piranesi, Susanna Clarke, Done'),
        findsOneWidget,
      );
      semantics.dispose();
    });
  }
}

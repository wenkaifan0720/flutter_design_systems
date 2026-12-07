// 2.0 §3: the parts that had no style take one (over their part theme on
// MinimalThemeData.components where the look names one), and each reads the
// slots that apply to what it draws: the style first, then the theme, then
// the look's own.
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';

import 'support/column_host.dart';

const _red = Color(0xFFD03030);

Finder _face(Finder of) => find
    .descendant(
      of: of,
      matching: find.byWidgetPredicate(
        (w) => w.runtimeType.toString() == 'MinimalAnimatedBox',
      ),
    )
    .first;

Decoration? _decoration(WidgetTester tester, Finder of) =>
    (tester.widget(_face(of)) as dynamic).decoration as Decoration?;

void main() {
  group('list tile', () {
    testWidgets('the theme fills the row and inks its title and glyph', (
      tester,
    ) async {
      final theme = MinimalThemeData.standard().copyWith(
        components: const MinimalComponentThemes(
          listTile: MinimalStyle(
            backgroundColor: WidgetStatePropertyAll(_red),
            foregroundColor: WidgetStatePropertyAll(_red),
            iconColor: WidgetStatePropertyAll(_red),
            iconSize: WidgetStatePropertyAll(24),
            minimumSize: WidgetStatePropertyAll(Size.fromHeight(64)),
          ),
        ),
      );
      await tester.pumpWidget(
        columnHost(
          const MinimalListTile(
            title: Text('Inbox'),
            icon: Icon(IconData(0xe000)),
          ),
          theme: theme,
        ),
      );
      final tile = find.byType(MinimalListTile);
      expect((_decoration(tester, tile)! as BoxDecoration).color, _red);
      expect(tester.getSize(tile).height, 64);
      final title = tester.widget<Text>(find.text('Inbox'));
      expect(title.style?.color, _red);
      expect(tester.getSize(find.byType(MinimalIcon)), const Size.square(24));
    });

    testWidgets("the row's style wins; padding and shape draw its face", (
      tester,
    ) async {
      final theme = MinimalThemeData.standard().copyWith(
        components: const MinimalComponentThemes(
          listTile: MinimalStyle(backgroundColor: WidgetStatePropertyAll(_red)),
        ),
      );
      const blue = Color(0xFF3050D0);
      await tester.pumpWidget(
        columnHost(
          MinimalListTile(
            title: const Text('Inbox'),
            onTap: () {},
            style: const MinimalStyle(
              backgroundColor: WidgetStatePropertyAll(blue),
              padding: WidgetStatePropertyAll(
                EdgeInsets.symmetric(horizontal: 30, vertical: 10),
              ),
              borderRadius: WidgetStatePropertyAll(
                BorderRadius.all(Radius.circular(12)),
              ),
            ),
          ),
          theme: theme,
        ),
      );
      final tile = find.byType(MinimalListTile);
      final d = _decoration(tester, tile)! as BoxDecoration;
      expect(d.color, blue);
      expect(d.borderRadius, BorderRadius.circular(12));
      expect(
        tester.getTopLeft(find.text('Inbox')).dx - tester.getTopLeft(tile).dx,
        30,
      );
    });
  });

  MinimalThemeData themed(MinimalComponentThemes c) =>
      MinimalThemeData.standard().copyWith(components: c);

  testWidgets("an app bar's theme fills the band and sets its height", (
    tester,
  ) async {
    await tester.pumpWidget(
      columnHost(
        const MinimalAppBar(title: 'Today'),
        theme: themed(
          const MinimalComponentThemes(
            appBar: MinimalStyle(
              backgroundColor: WidgetStatePropertyAll(_red),
              fixedSize: WidgetStatePropertyAll(Size.fromHeight(64)),
              foregroundColor: WidgetStatePropertyAll(_red),
            ),
          ),
        ),
      ),
    );
    final bar = find.byType(MinimalAppBar);
    expect(tester.getSize(bar).height, 64);
    final band = tester.widget<Container>(
      find.descendant(of: bar, matching: find.byType(Container)).first,
    );
    expect((band.decoration! as BoxDecoration).color, _red);
    expect(tester.widget<Text>(find.text('Today')).style?.color, _red);
  });

  testWidgets("a navigation bar's places take the theme's ink per state", (
    tester,
  ) async {
    const blue = Color(0xFF3050D0);
    await tester.pumpWidget(
      columnHost(
        const MinimalNavigationBar(
          items: [
            MinimalNavItem(Icon(IconData(0xe000)), 'Today'),
            MinimalNavItem(Icon(IconData(0xe001)), 'Habits'),
          ],
          selectedIndex: 0,
        ),
        theme: themed(
          MinimalComponentThemes(
            navigationBar: MinimalStyle(
              backgroundColor: const WidgetStatePropertyAll(_red),
              foregroundColor: WidgetStateProperty.resolveWith(
                (s) => s.contains(WidgetState.selected) ? blue : _red,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(find.text('Today')).style?.color, blue);
    expect(tester.widget<Text>(find.text('Habits')).style?.color, _red);
  });

  testWidgets("a tab bar's theme sets its height and its tabs' ink", (
    tester,
  ) async {
    await tester.pumpWidget(
      columnHost(
        MinimalTabBar(
          tabs: const [Text('Overview'), Text('Notes')],
          selectedIndex: 0,
          onChanged: (_) {},
        ),
        theme: themed(
          const MinimalComponentThemes(
            tabBar: MinimalStyle(
              foregroundColor: WidgetStatePropertyAll(_red),
              minimumSize: WidgetStatePropertyAll(Size.fromHeight(56)),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester.getSize(find.byType(MinimalTabBar)).height,
      greaterThanOrEqualTo(56),
    );
    expect(tester.widget<Text>(find.text('Notes')).style?.color, _red);
  });

  testWidgets("a select row's theme inks the value and holds its height", (
    tester,
  ) async {
    await tester.pumpWidget(
      columnHost(
        MinimalSelect<String>(
          labelText: 'Repeats',
          value: 'd',
          options: const [MinimalSelectOption('d', 'Daily')],
          onChanged: (_) {},
        ),
        theme: themed(
          const MinimalComponentThemes(
            select: MinimalStyle(
              foregroundColor: WidgetStatePropertyAll(_red),
              minimumSize: WidgetStatePropertyAll(Size.fromHeight(60)),
            ),
          ),
        ),
      ),
    );
    expect(tester.widget<Text>(find.text('Daily')).style?.color, _red);
    expect(
      tester.getSize(find.byType(MinimalSelect<String>)).height,
      greaterThanOrEqualTo(60),
    );
  });

  testWidgets("a tag's style fills the pill and inks its words", (
    tester,
  ) async {
    await tester.pumpWidget(
      columnHost(
        const Align(
          alignment: Alignment.topLeft,
          child: MinimalTag(
            Text('Bug'),
            style: MinimalStyle(
              backgroundColor: WidgetStatePropertyAll(_red),
              foregroundColor: WidgetStatePropertyAll(Color(0xFFFFFFFF)),
              minimumSize: WidgetStatePropertyAll(Size(0, 28)),
            ),
          ),
        ),
      ),
    );
    final tag = find.byType(MinimalTag);
    expect(tester.getSize(tag).height, 28);
    expect(
      tester.widget<Text>(find.text('Bug')).style?.color,
      const Color(0xFFFFFFFF),
    );
  });

  testWidgets("a table's theme holds its rows' height and inks its cells", (
    tester,
  ) async {
    await tester.pumpWidget(
      columnHost(
        const MinimalTable(
          columns: [MinimalColumn('Name')],
          rows: [
            MinimalTableRow([MinimalCell('Ada')]),
          ],
        ),
        theme: themed(
          const MinimalComponentThemes(
            table: MinimalStyle(
              foregroundColor: WidgetStatePropertyAll(_red),
              minimumSize: WidgetStatePropertyAll(Size.fromHeight(52)),
            ),
          ),
        ),
      ),
    );
    expect(tester.widget<Text>(find.text('Ada')).style?.color, _red);
    expect(tester.getSize(find.text('Ada')).height, lessThan(52));
    final row = find.ancestor(
      of: find.text('Ada'),
      matching: find.byWidgetPredicate(
        (w) => w is Container && w.constraints?.minHeight == 52,
      ),
    );
    expect(row, findsOneWidget);
  });

  Color? colourOf(Decoration? d) => switch (d) {
    BoxDecoration(:final color) => color,
    ShapeDecoration(:final color) => color,
    _ => null,
  };

  testWidgets("a divider's theme draws its rule and sets its extent", (
    tester,
  ) async {
    await tester.pumpWidget(
      columnHost(
        const MinimalDivider(),
        theme: themed(
          const MinimalComponentThemes(
            divider: MinimalStyle(
              side: WidgetStatePropertyAll(BorderSide(color: _red, width: 2)),
              fixedSize: WidgetStatePropertyAll(Size.fromHeight(24)),
            ),
          ),
        ),
      ),
    );
    final divider = find.byType(MinimalDivider);
    expect(tester.getSize(divider).height, 24);
    final rule = find.descendant(
      of: divider,
      matching: find.byType(ColoredBox),
    );
    expect(tester.widget<ColoredBox>(rule).color, _red);
    expect(tester.getSize(rule).height, 2);
  });

  testWidgets("a breadcrumb's style inks the current step apart", (
    tester,
  ) async {
    const blue = Color(0xFF3050D0);
    await tester.pumpWidget(
      columnHost(
        MinimalBreadcrumb(
          crumbs: [
            MinimalBreadcrumbItem('Habits', onPressed: () {}),
            const MinimalBreadcrumbItem('HAB-4'),
          ],
          style: MinimalStyle(
            foregroundColor: WidgetStateProperty.resolveWith(
              (s) => s.contains(WidgetState.selected) ? blue : _red,
            ),
          ),
        ),
      ),
    );
    expect(tester.widget<Text>(find.text('Habits')).style?.color, _red);
    expect(tester.widget<Text>(find.text('HAB-4')).style?.color, blue);
  });

  testWidgets("a progress bar's theme colours its track and sets its height", (
    tester,
  ) async {
    const blue = Color(0xFF3050D0);
    await tester.pumpWidget(
      columnHost(
        const MinimalLinearProgressIndicator(value: 0.5, semanticLabel: 'Up'),
        theme: themed(
          const MinimalComponentThemes(
            progress: MinimalStyle(
              backgroundColor: WidgetStatePropertyAll(_red),
              foregroundColor: WidgetStatePropertyAll(blue),
              fixedSize: WidgetStatePropertyAll(Size.fromHeight(8)),
            ),
          ),
        ),
      ),
    );
    final bar = find.byType(MinimalLinearProgressIndicator);
    expect(tester.getSize(bar).height, 8);
    final boxes = find.descendant(of: bar, matching: find.byType(ColoredBox));
    expect(tester.widget<ColoredBox>(boxes.first).color, _red);
    expect(
      tester
          .widget<ColoredBox>(
            find.descendant(of: bar, matching: find.byType(ColoredBox)).last,
          )
          .color,
      blue,
    );
  });

  testWidgets("a spinner's theme sets its diameter", (tester) async {
    await tester.pumpWidget(
      columnHost(
        const Align(
          alignment: Alignment.topLeft,
          child: MinimalCircularProgressIndicator(value: 0.4),
        ),
        theme: themed(
          const MinimalComponentThemes(
            spinner: MinimalStyle(
              fixedSize: WidgetStatePropertyAll(Size.square(28)),
            ),
          ),
        ),
      ),
    );
    expect(
      tester.getSize(find.byType(MinimalCircularProgressIndicator)),
      const Size.square(28),
    );
  });

  testWidgets("a skeleton's style fills and sizes the block", (tester) async {
    await tester.pumpWidget(
      columnHost(
        const Align(
          alignment: Alignment.topLeft,
          child: MinimalSkeleton(
            style: MinimalStyle(
              backgroundColor: WidgetStatePropertyAll(_red),
              fixedSize: WidgetStatePropertyAll(Size(40, 20)),
            ),
          ),
        ),
      ),
    );
    final skeleton = find.byType(MinimalSkeleton);
    expect(tester.getSize(skeleton), const Size(40, 20));
    final block = tester.widget<Container>(
      find.descendant(of: skeleton, matching: find.byType(Container)),
    );
    expect(colourOf(block.decoration), _red);
  });

  testWidgets("a meter's style inks the fill while all is well", (
    tester,
  ) async {
    await tester.pumpWidget(
      columnHost(
        const MinimalMeter(
          label: Text('Storage'),
          value: 0.3,
          style: MinimalStyle(
            foregroundColor: WidgetStatePropertyAll(_red),
            textStyle: WidgetStatePropertyAll(TextStyle(fontSize: 18)),
          ),
        ),
      ),
    );
    final meter = find.byType(MinimalMeter);
    expect(
      tester
          .widget<ColoredBox>(
            find.descendant(of: meter, matching: find.byType(ColoredBox)).last,
          )
          .color,
      _red,
    );
    expect(tester.widget<Text>(find.text('Storage')).style?.fontSize, 18);
  });

  testWidgets("a disclosure's theme sets its row and its title's ink", (
    tester,
  ) async {
    await tester.pumpWidget(
      columnHost(
        const MinimalDisclosure(
          title: Text('Advanced'),
          child: Text('Webhooks'),
        ),
        theme: themed(
          const MinimalComponentThemes(
            disclosure: MinimalStyle(
              foregroundColor: WidgetStatePropertyAll(_red),
              minimumSize: WidgetStatePropertyAll(Size.fromHeight(64)),
            ),
          ),
        ),
      ),
    );
    expect(tester.widget<Text>(find.text('Advanced')).style?.color, _red);
    expect(
      tester.getSize(find.byType(MinimalDisclosure)).height,
      greaterThanOrEqualTo(64),
    );
  });

  testWidgets("a pager's theme inks the current page apart", (tester) async {
    const blue = Color(0xFF3050D0);
    await tester.pumpWidget(
      columnHost(
        MinimalPagination(page: 0, pageCount: 3, onPageChanged: (_) {}),
        theme: themed(
          MinimalComponentThemes(
            pagination: MinimalStyle(
              foregroundColor: WidgetStateProperty.resolveWith(
                (s) => s.contains(WidgetState.selected) ? blue : _red,
              ),
            ),
          ),
        ),
      ),
    );
    expect(tester.widget<Text>(find.text('1')).style?.color, blue);
    expect(tester.widget<Text>(find.text('2')).style?.color, _red);
  });

  testWidgets("page dots' style colours the current dot", (tester) async {
    await tester.pumpWidget(
      columnHost(
        MinimalPageDots(
          pageCount: 3,
          page: 1,
          style: MinimalStyle(
            backgroundColor: WidgetStateProperty.resolveWith(
              (s) => s.contains(WidgetState.selected) ? _red : null,
            ),
          ),
        ),
      ),
    );
    final dots = tester
        .widgetList<AnimatedContainer>(find.byType(AnimatedContainer))
        .map((c) => colourOf(c.decoration))
        .toList();
    expect(dots[1], _red);
    expect(dots[0], isNot(_red));
  });

  testWidgets("a step progress's theme inks the current step's name", (
    tester,
  ) async {
    const blue = Color(0xFF3050D0);
    await tester.pumpWidget(
      columnHost(
        const MinimalStepProgress(
          steps: ['Account', 'Plan', 'Pay'],
          current: 1,
        ),
        theme: themed(
          MinimalComponentThemes(
            stepProgress: MinimalStyle(
              foregroundColor: WidgetStateProperty.resolveWith(
                (s) => s.contains(WidgetState.selected)
                    ? blue
                    : s.contains(WidgetState.disabled)
                    ? _red
                    : null,
              ),
            ),
          ),
        ),
      ),
    );
    expect(tester.widget<Text>(find.text('Plan')).style?.color, blue);
    expect(tester.widget<Text>(find.text('Pay')).style?.color, _red);
  });

  testWidgets("a tree's style inks its rows and sizes their glyphs", (
    tester,
  ) async {
    await tester.pumpWidget(
      columnHost(
        MinimalTreeView<String>(
          roots: const ['lib'],
          childrenOf: (_) => const [],
          labelOf: (s) => s,
          iconBuilder: (_, _, _) => const Icon(IconData(0xe000)),
          style: const MinimalStyle(
            foregroundColor: WidgetStatePropertyAll(_red),
            iconSize: WidgetStatePropertyAll(20),
            minimumSize: WidgetStatePropertyAll(Size.fromHeight(56)),
          ),
        ),
      ),
    );
    expect(tester.widget<Text>(find.text('lib')).style?.color, _red);
    expect(tester.getSize(find.byType(MinimalIcon)), const Size.square(20));
    expect(
      tester.getSize(find.byType(MinimalTreeView<String>)).height,
      greaterThanOrEqualTo(56),
    );
  });

  testWidgets("a data table's theme inks its cells and holds its rows", (
    tester,
  ) async {
    await tester.pumpWidget(
      columnHost(
        MinimalDataTable<String>(
          rows: const ['Ada'],
          columns: [MinimalDataColumn<String>('Name', value: (r) => r)],
          selectable: false,
        ),
        theme: themed(
          const MinimalComponentThemes(
            table: MinimalStyle(
              foregroundColor: WidgetStatePropertyAll(_red),
              minimumSize: WidgetStatePropertyAll(Size.fromHeight(52)),
            ),
          ),
        ),
      ),
    );
    expect(tester.widget<Text>(find.text('Ada')).style?.color, _red);
    final row = find.ancestor(
      of: find.text('Ada'),
      matching: find.byWidgetPredicate(
        (w) => w is Container && w.constraints?.minHeight == 52,
      ),
    );
    expect(row, findsOneWidget);
  });

  testWidgets("a status view's theme inks its title and glyph", (tester) async {
    await tester.pumpWidget(
      columnHost(
        const MinimalEmptyState(
          icon: Icon(IconData(0xe000)),
          title: Text('No habits yet'),
        ),
        theme: themed(
          const MinimalComponentThemes(
            statusView: MinimalStyle(
              foregroundColor: WidgetStatePropertyAll(_red),
              iconSize: WidgetStatePropertyAll(32),
            ),
          ),
        ),
      ),
    );
    expect(tester.widget<Text>(find.text('No habits yet')).style?.color, _red);
    expect(tester.getSize(find.byType(MinimalIcon)), const Size.square(32));
  });

  testWidgets("a status icon's style colours and sizes its glyph", (
    tester,
  ) async {
    await tester.pumpWidget(
      columnHost(
        const Align(
          alignment: Alignment.topLeft,
          child: MinimalStatusIcon(
            MinimalTaskStatus.todo,
            style: MinimalStyle(iconSize: WidgetStatePropertyAll(24)),
          ),
        ),
      ),
    );
    expect(
      tester.getSize(find.byType(MinimalStatusIcon)),
      const Size.square(24),
    );
  });

  testWidgets("a badge's style fills it and inks its label and dot", (
    tester,
  ) async {
    await tester.pumpWidget(
      columnHost(
        const Align(
          alignment: Alignment.topLeft,
          child: MinimalStatusBadge(
            Text('Late'),
            style: MinimalStyle(
              backgroundColor: WidgetStatePropertyAll(_red),
              foregroundColor: WidgetStatePropertyAll(Color(0xFFFFFFFF)),
              iconColor: WidgetStatePropertyAll(Color(0xFFFFFFFF)),
            ),
          ),
        ),
      ),
    );
    final badge = find.byType(MinimalStatusBadge);
    final face = tester.widget<Container>(
      find.descendant(of: badge, matching: find.byType(Container)).first,
    );
    expect(colourOf(face.decoration), _red);
    expect(
      tester.widget<Text>(find.text('Late')).style?.color,
      const Color(0xFFFFFFFF),
    );
  });

  testWidgets("a link's theme inks its words; textStyle sets its type", (
    tester,
  ) async {
    await tester.pumpWidget(
      columnHost(
        MinimalLink(
          const Text('Terms'),
          onPressed: () {},
          textStyle: const TextStyle(fontSize: 20),
        ),
        theme: themed(
          const MinimalComponentThemes(
            link: MinimalStyle(foregroundColor: WidgetStatePropertyAll(_red)),
          ),
        ),
      ),
    );
    final words = tester.widget<Text>(find.text('Terms')).style;
    expect(words?.color, _red);
    expect(words?.fontSize, 20);
  });

  testWidgets("an icon tile's style sets its side and fill", (tester) async {
    await tester.pumpWidget(
      columnHost(
        const Align(
          alignment: Alignment.topLeft,
          child: MinimalIconTile(
            Icon(IconData(0xe000)),
            style: MinimalStyle(
              backgroundColor: WidgetStatePropertyAll(_red),
              fixedSize: WidgetStatePropertyAll(Size.square(40)),
            ),
          ),
        ),
      ),
    );
    final tile = find.byType(MinimalIconTile);
    expect(tester.getSize(tile), const Size.square(40));
    expect(
      colourOf(
        tester
            .widget<Container>(
              find.descendant(of: tile, matching: find.byType(Container)),
            )
            .decoration,
      ),
      _red,
    );
  });

  testWidgets("a code block's theme fills its well and inks its code", (
    tester,
  ) async {
    await tester.pumpWidget(
      columnHost(
        const MinimalCodeBlock('dart run', copyable: false),
        theme: themed(
          const MinimalComponentThemes(
            codeBlock: MinimalStyle(
              backgroundColor: WidgetStatePropertyAll(_red),
              foregroundColor: WidgetStatePropertyAll(Color(0xFFFFFFFF)),
            ),
          ),
        ),
      ),
    );
    expect(
      tester.widget<Text>(find.text('dart run')).style?.color,
      const Color(0xFFFFFFFF),
    );
    final well = tester.widget<Container>(
      find
          .descendant(
            of: find.byType(MinimalCodeBlock),
            matching: find.byType(Container),
          )
          .first,
    );
    expect(colourOf(well.decoration), _red);
  });

  testWidgets("a key cap's style inks the key", (tester) async {
    await tester.pumpWidget(
      columnHost(
        Align(
          alignment: Alignment.topLeft,
          child: MinimalKbd.chord(
            'K',
            style: const MinimalStyle(
              foregroundColor: WidgetStatePropertyAll(_red),
            ),
          ),
        ),
      ),
    );
    expect(tester.widget<Text>(find.text('K')).style?.color, _red);
  });

  testWidgets("a stat's theme fills its tile and inks its value", (
    tester,
  ) async {
    await tester.pumpWidget(
      columnHost(
        const MinimalStat(label: 'Streak', value: '12d'),
        theme: themed(
          const MinimalComponentThemes(
            stat: MinimalStyle(
              backgroundColor: WidgetStatePropertyAll(_red),
              foregroundColor: WidgetStatePropertyAll(Color(0xFFFFFFFF)),
            ),
          ),
        ),
      ),
    );
    expect(
      tester.widget<Text>(find.text('12d')).style?.color,
      const Color(0xFFFFFFFF),
    );
    final tile = tester.widget<Container>(
      find
          .descendant(
            of: find.byType(MinimalStat),
            matching: find.byType(Container),
          )
          .first,
    );
    expect(colourOf(tile.decoration), _red);
  });

  testWidgets("a form text field hands its style to the field's box", (
    tester,
  ) async {
    const box = MinimalStyle(backgroundColor: WidgetStatePropertyAll(_red));
    await tester.pumpWidget(columnHost(const MinimalTextFormField(style: box)));
    final field = tester.widget<MinimalTextField>(
      find.byType(MinimalTextField),
    );
    expect(field.style, box);
  });

  testWidgets("a section header's theme inks its label and sets its room", (
    tester,
  ) async {
    await tester.pumpWidget(
      columnHost(
        const MinimalSectionHeader('Morning'),
        theme: themed(
          const MinimalComponentThemes(
            sectionHeader: MinimalStyle(
              foregroundColor: WidgetStatePropertyAll(_red),
              padding: WidgetStatePropertyAll(EdgeInsets.all(20)),
            ),
          ),
        ),
      ),
    );
    expect(tester.widget<Text>(find.text('MORNING')).style?.color, _red);
    expect(
      tester.getTopLeft(find.text('MORNING')).dx -
          tester.getTopLeft(find.byType(MinimalSectionHeader)).dx,
      20,
    );
  });

  testWidgets("a form section's fill and radius frame its rows as a group", (
    tester,
  ) async {
    await tester.pumpWidget(
      columnHost(
        const MinimalFormSection(
          title: 'Schedule',
          children: [MinimalFormRow(label: Text('Remind me'))],
        ),
        theme: themed(
          const MinimalComponentThemes(
            formSection: MinimalStyle(
              backgroundColor: WidgetStatePropertyAll(_red),
              foregroundColor: WidgetStatePropertyAll(_red),
              borderRadius: WidgetStatePropertyAll(
                BorderRadius.all(Radius.circular(12)),
              ),
            ),
          ),
        ),
      ),
    );
    expect(tester.widget<Text>(find.text('SCHEDULE')).style?.color, _red);
    final section = find.byType(MinimalFormSection);
    expect(
      tester
          .widgetList<DecoratedBox>(
            find.descendant(of: section, matching: find.byType(DecoratedBox)),
          )
          .any((d) => colourOf(d.decoration) == _red),
      isTrue,
    );
    expect(
      find.descendant(
        of: section,
        matching: find.byWidgetPredicate(
          (w) => w is ClipRRect || w is ClipPath,
        ),
      ),
      findsOneWidget,
    );
  });

  testWidgets(
    "a form row's style fills it, sets its height and inks its label",
    (tester) async {
      await tester.pumpWidget(
        columnHost(
          const MinimalFormRow(
            label: Text('Remind me'),
            style: MinimalStyle(
              backgroundColor: WidgetStatePropertyAll(_red),
              foregroundColor: WidgetStatePropertyAll(_red),
              minimumSize: WidgetStatePropertyAll(Size.fromHeight(64)),
            ),
          ),
        ),
      );
      final row = find.byType(MinimalFormRow);
      expect(tester.getSize(row).height, 64);
      final face = tester.widget<Container>(
        find
            .descendant(
              of: row,
              matching: find.byWidgetPredicate(
                (w) => w is Container && w.decoration != null,
              ),
            )
            .first,
      );
      expect(colourOf(face.decoration), _red);
      expect(tester.widget<Text>(find.text('Remind me')).style?.color, _red);
    },
  );

  testWidgets("an input row's theme rules it and sets its room", (
    tester,
  ) async {
    await tester.pumpWidget(
      columnHost(
        const MinimalInputRow(labelText: 'Name'),
        theme: themed(
          const MinimalComponentThemes(
            inputRow: MinimalStyle(
              side: WidgetStatePropertyAll(BorderSide(color: _red, width: 2)),
              padding: WidgetStatePropertyAll(
                EdgeInsets.symmetric(vertical: 20),
              ),
            ),
          ),
        ),
      ),
    );
    final row = tester.widget<Container>(
      find
          .descendant(
            of: find.byType(MinimalInputRow),
            matching: find.byWidgetPredicate(
              (w) => w is Container && w.foregroundDecoration != null,
            ),
          )
          .first,
    );
    final rule =
        ((row.foregroundDecoration! as BoxDecoration).border! as Border).bottom;
    expect(rule.color, _red);
    expect(rule.width, 2);
    expect(row.padding, const EdgeInsets.symmetric(vertical: 20));
  });

  testWidgets("a search field's theme fills its box and sets its height", (
    tester,
  ) async {
    await tester.pumpWidget(
      columnHost(
        const MinimalSearchField(),
        theme: themed(
          const MinimalComponentThemes(
            searchField: MinimalStyle(
              backgroundColor: WidgetStatePropertyAll(_red),
              minimumSize: WidgetStatePropertyAll(Size.fromHeight(56)),
            ),
          ),
        ),
      ),
    );
    final field = find.byType(MinimalSearchField);
    expect(colourOf(_decoration(tester, field)), _red);
    expect(tester.getSize(_face(field)).height, 56);
  });

  testWidgets("a search entry's style inks its label and fills its face", (
    tester,
  ) async {
    await tester.pumpWidget(
      columnHost(
        MinimalSearchEntry(
          label: 'Search habits',
          onPressed: () {},
          style: const MinimalStyle(
            backgroundColor: WidgetStatePropertyAll(_red),
            foregroundColor: WidgetStatePropertyAll(_red),
          ),
        ),
      ),
    );
    expect(tester.widget<Text>(find.text('Search habits')).style?.color, _red);
    final face = tester.widget<Container>(
      find
          .descendant(
            of: find.byType(MinimalSearchEntry),
            matching: find.byWidgetPredicate(
              (w) => w is Container && w.decoration != null,
            ),
          )
          .first,
    );
    expect(colourOf(face.decoration), _red);
  });

  testWidgets(
    "a number field's theme fills the box, sizes it, inks the figure",
    (tester) async {
      await tester.pumpWidget(
        columnHost(
          Align(
            alignment: Alignment.topLeft,
            child: MinimalNumberField(
              value: 3,
              min: 0,
              max: 9,
              onChanged: (_) {},
            ),
          ),
          theme: themed(
            const MinimalComponentThemes(
              numberField: MinimalStyle(
                backgroundColor: WidgetStatePropertyAll(_red),
                foregroundColor: WidgetStatePropertyAll(_red),
                fixedSize: WidgetStatePropertyAll(Size.fromHeight(48)),
              ),
            ),
          ),
        ),
      );
      final field = find.byType(MinimalNumberField);
      final box = find
          .descendant(
            of: field,
            matching: find.byWidgetPredicate(
              (w) => w is Container && w.decoration != null,
            ),
          )
          .first;
      expect(colourOf(tester.widget<Container>(box).decoration), _red);
      expect(tester.getSize(box).height, 48);
      final figure = tester
          .widgetList<Text>(
            find.descendant(of: field, matching: find.byType(Text)),
          )
          .last;
      final span = (figure.textSpan! as TextSpan).children!.first as TextSpan;
      expect(span.style?.color, _red);
    },
  );

  testWidgets("a description list's theme frames its rows as a group", (
    tester,
  ) async {
    await tester.pumpWidget(
      columnHost(
        const MinimalDescriptionList(
          properties: [
            MinimalProperty(
              icon: Icon(IconData(0xe000)),
              label: 'Status',
              value: 'Active',
            ),
          ],
        ),
        theme: themed(
          const MinimalComponentThemes(
            descriptionList: MinimalStyle(
              backgroundColor: WidgetStatePropertyAll(_red),
              borderRadius: WidgetStatePropertyAll(
                BorderRadius.all(Radius.circular(10)),
              ),
            ),
          ),
        ),
      ),
    );
    final list = find.byType(MinimalDescriptionList);
    final frame = tester.widget<DecoratedBox>(
      find.descendant(of: list, matching: find.byType(DecoratedBox)).first,
    );
    expect(colourOf(frame.decoration), _red);
    expect(
      find.descendant(of: list, matching: find.byType(ClipRRect)),
      findsOneWidget,
    );
  });

  testWidgets("a property's theme fills its row and inks its value", (
    tester,
  ) async {
    await tester.pumpWidget(
      columnHost(
        const MinimalProperty(
          icon: Icon(IconData(0xe000)),
          label: 'Status',
          value: 'Active',
        ),
        theme: themed(
          const MinimalComponentThemes(
            property: MinimalStyle(
              backgroundColor: WidgetStatePropertyAll(_red),
              foregroundColor: WidgetStatePropertyAll(_red),
              iconSize: WidgetStatePropertyAll(24),
            ),
          ),
        ),
      ),
    );
    final row = find.byType(MinimalProperty);
    final face = tester.widget<Container>(
      find
          .descendant(
            of: row,
            matching: find.byWidgetPredicate(
              (w) => w is Container && w.decoration != null,
            ),
          )
          .first,
    );
    expect(colourOf(face.decoration), _red);
    final value = tester.widget<RichText>(
      find.descendant(
        of: row,
        matching: find.byWidgetPredicate(
          (w) => w is RichText && w.text.toPlainText().contains('Active'),
        ),
      ),
    );
    final span = (value.text as TextSpan).children!.first as TextSpan;
    expect(((span.children ?? [span]).first as TextSpan).style?.color, _red);
    expect(tester.getSize(find.byType(MinimalIcon)), const Size.square(24));
  });

  testWidgets("a property pill's style fills it and inks its label", (
    tester,
  ) async {
    await tester.pumpWidget(
      columnHost(
        Align(
          alignment: Alignment.topLeft,
          child: MinimalPropertyPill(
            icon: const Icon(IconData(0xe000)),
            label: 'Goal',
            onPressed: () {},
            style: const MinimalStyle(
              backgroundColor: WidgetStatePropertyAll(_red),
              foregroundColor: WidgetStatePropertyAll(_red),
            ),
          ),
        ),
      ),
    );
    expect(tester.widget<Text>(find.text('Goal')).style?.color, _red);
    final face = tester.widget<Container>(
      find
          .descendant(
            of: find.byType(MinimalPropertyPill),
            matching: find.byWidgetPredicate(
              (w) => w is Container && w.decoration != null,
            ),
          )
          .first,
    );
    expect(colourOf(face.decoration), _red);
  });

  testWidgets("a meta row's style inks its middle and gives it room", (
    tester,
  ) async {
    await tester.pumpWidget(
      columnHost(
        const MinimalMetaRow(
          middle: Text('Hanna Berg'),
          style: MinimalStyle(
            foregroundColor: WidgetStatePropertyAll(_red),
            padding: WidgetStatePropertyAll(EdgeInsets.all(12)),
          ),
        ),
      ),
    );
    final words = tester.widget<RichText>(
      find.descendant(
        of: find.text('Hanna Berg'),
        matching: find.byType(RichText),
      ),
    );
    expect(words.text.style?.color, _red);
    expect(
      tester.getTopLeft(find.text('Hanna Berg')).dx -
          tester.getTopLeft(find.byType(MinimalMetaRow)).dx,
      12,
    );
  });

  testWidgets("a section's style reaches its header", (tester) async {
    await tester.pumpWidget(
      columnHost(
        const MinimalSection(
          title: 'Last weeks',
          style: MinimalStyle(
            foregroundColor: WidgetStatePropertyAll(_red),
            padding: WidgetStatePropertyAll(EdgeInsets.all(16)),
          ),
          child: SizedBox(height: 10),
        ),
      ),
    );
    expect(tester.widget<Text>(find.text('LAST WEEKS')).style?.color, _red);
    expect(
      tester.getTopLeft(find.text('LAST WEEKS')).dx -
          tester.getTopLeft(find.byType(MinimalSection)).dx,
      16,
    );
  });

  testWidgets("a floating action bar's theme fills its card", (tester) async {
    await tester.pumpWidget(
      columnHost(
        MinimalActionBar(
          label: const Text('Log all'),
          onPressed: () {},
          floating: true,
        ),
        theme: themed(
          const MinimalComponentThemes(
            actionBar: MinimalStyle(
              backgroundColor: WidgetStatePropertyAll(_red),
              minimumSize: WidgetStatePropertyAll(Size.fromHeight(80)),
            ),
          ),
        ),
      ),
    );
    final card = find
        .descendant(
          of: find.byType(MinimalActionBar),
          matching: find.byType(Container),
        )
        .first;
    expect(colourOf(tester.widget<Container>(card).decoration), _red);
    expect(tester.getSize(card).height, 80);
  });

  testWidgets("a filter's theme fills its face and inks its label", (
    tester,
  ) async {
    await tester.pumpWidget(
      columnHost(
        Align(
          alignment: Alignment.topLeft,
          child: MinimalFilter(
            const Text('Open'),
            selected: true,
            onPressed: () {},
          ),
        ),
        theme: themed(
          const MinimalComponentThemes(
            filter: MinimalStyle(
              backgroundColor: WidgetStatePropertyAll(_red),
              foregroundColor: WidgetStatePropertyAll(_red),
            ),
          ),
        ),
      ),
    );
    expect(
      tester
          .widgetList<AnimatedContainer>(
            find.descendant(
              of: find.byType(MinimalFilter),
              matching: find.byType(AnimatedContainer),
            ),
          )
          .any((c) => colourOf(c.decoration) == _red),
      isTrue,
    );
    final words = tester.widget<RichText>(
      find.descendant(of: find.text('Open'), matching: find.byType(RichText)),
    );
    expect(words.text.style?.color, _red);
  });

  testWidgets("a filter bar's style fills its band and sets its inset", (
    tester,
  ) async {
    await tester.pumpWidget(
      columnHost(
        const MinimalFilterBar(
          style: MinimalStyle(
            backgroundColor: WidgetStatePropertyAll(_red),
            padding: WidgetStatePropertyAll(EdgeInsets.all(20)),
          ),
          children: [MinimalFilter(Text('All'))],
        ),
      ),
    );
    final bar = find.byType(MinimalFilterBar);
    final band = tester.widget<Container>(
      find.descendant(of: bar, matching: find.byType(Container)).first,
    );
    expect(colourOf(band.decoration), _red);
    expect(
      tester.getTopLeft(find.byType(MinimalFilter)).dx -
          tester.getTopLeft(bar).dx,
      20,
    );
  });

  testWidgets("a sign-in button hands its style on and sizes its mark", (
    tester,
  ) async {
    const given = MinimalStyle(iconSize: WidgetStatePropertyAll(24));
    await tester.pumpWidget(
      columnHost(MinimalSignInButton('email', onPressed: () {}, style: given)),
    );
    expect(
      tester.widget<MinimalButton>(find.byType(MinimalButton)).style,
      given,
    );
    expect(
      tester.getSize(
        find.descendant(
          of: find.byType(MinimalSignInButton),
          matching: find.byType(MinimalIcon),
        ),
      ),
      const Size.square(24),
    );
  });

  testWidgets("a counter's theme inks its figure", (tester) async {
    await tester.pumpWidget(
      columnHost(
        const Align(alignment: Alignment.topLeft, child: MinimalCounter(12)),
        theme: themed(
          const MinimalComponentThemes(
            counter: MinimalStyle(
              foregroundColor: WidgetStatePropertyAll(_red),
            ),
          ),
        ),
      ),
    );
    expect(tester.widget<Text>(find.text('1')).style?.color, _red);
  });

  testWidgets("a rating's style sizes and inks its stars", (tester) async {
    await tester.pumpWidget(
      columnHost(
        Align(
          alignment: Alignment.topLeft,
          child: MinimalRating(
            value: 3,
            onChanged: (_) {},
            style: const MinimalStyle(
              iconSize: WidgetStatePropertyAll(28),
              iconColor: WidgetStatePropertyAll(_red),
            ),
          ),
        ),
      ),
    );
    final stars = find.descendant(
      of: find.byType(MinimalRating),
      matching: find.byWidgetPredicate(
        (w) =>
            w is CustomPaint &&
            w.painter.runtimeType.toString() == '_StarPainter',
      ),
    );
    expect(tester.getSize(stars.first), const Size.square(28));
    expect(
      (tester.widget<CustomPaint>(stars.first).painter! as dynamic).ink,
      _red,
    );
  });

  testWidgets("an action sheet's theme fills its card and inks its rows", (
    tester,
  ) async {
    await tester.pumpWidget(
      columnHost(
        MinimalActionSheet(
          actions: [
            MinimalActionSheetAction(const Text('Share'), onPressed: () {}),
          ],
        ),
        theme: themed(
          const MinimalComponentThemes(
            actionSheet: MinimalStyle(
              backgroundColor: WidgetStatePropertyAll(_red),
              foregroundColor: WidgetStatePropertyAll(_red),
            ),
          ),
        ),
      ),
    );
    final sheet = find.byType(MinimalActionSheet);
    expect(
      colourOf(
        tester
            .widget<DecoratedBox>(
              find
                  .descendant(of: sheet, matching: find.byType(DecoratedBox))
                  .first,
            )
            .decoration,
      ),
      _red,
    );
    final words = tester.widget<RichText>(
      find.descendant(of: find.text('Share'), matching: find.byType(RichText)),
    );
    expect(words.text.style?.color, _red);
  });

  testWidgets("a bar chart's theme inks the bar read out and sets the height", (
    tester,
  ) async {
    await tester.pumpWidget(
      columnHost(
        const MinimalBarChart([1, 3, 2]),
        theme: themed(
          const MinimalComponentThemes(
            barChart: MinimalStyle(
              backgroundColor: WidgetStateMapper({
                WidgetState.selected: _red,
                WidgetState.any: Color(0xFF00A000),
              }),
              fixedSize: WidgetStatePropertyAll(Size.fromHeight(60)),
            ),
          ),
        ),
      ),
    );
    final bars = tester
        .widgetList<Container>(
          find.descendant(
            of: find.byType(MinimalBarChart),
            matching: find.byWidgetPredicate(
              (w) => w is Container && w.decoration != null,
            ),
          ),
        )
        .toList();
    expect(bars.map((b) => colourOf(b.decoration)), [
      const Color(0xFF00A000),
      _red,
      const Color(0xFF00A000),
    ]);
    expect(
      tester.getSize(find.byType(MinimalBarChart)).height,
      greaterThanOrEqualTo(60),
    );
    expect(tester.getSize(find.byType(MinimalBarChart)).height, lessThan(70));
  });

  testWidgets("a sparkline's theme inks its line and sets its height", (
    tester,
  ) async {
    await tester.pumpWidget(
      columnHost(
        const MinimalSparkline([1, 2, 3]),
        theme: themed(
          const MinimalComponentThemes(
            sparkline: MinimalStyle(
              foregroundColor: WidgetStatePropertyAll(_red),
              fixedSize: WidgetStatePropertyAll(Size.fromHeight(30)),
            ),
          ),
        ),
      ),
    );
    expect(tester.getSize(find.byType(MinimalSparkline)).height, 30);
    final paint = tester.widget<CustomPaint>(
      find.descendant(
        of: find.byType(MinimalSparkline),
        matching: find.byType(CustomPaint),
      ),
    );
    expect((paint.painter! as dynamic).color, _red);
  });

  testWidgets("a line chart's style sets the plot's height and its room", (
    tester,
  ) async {
    Future<double> heightOf(MinimalStyle? style) async {
      await tester.pumpWidget(
        columnHost(
          MinimalLineChart(
            series: const [
              MinimalChartSeries('Runs', [1, 2, 3]),
            ],
            style: style,
          ),
        ),
      );
      return tester.getSize(find.byType(MinimalLineChart)).height;
    }

    final plain = await heightOf(null);
    final tall = await heightOf(
      const MinimalStyle(
        fixedSize: WidgetStatePropertyAll(Size.fromHeight(240)),
        padding: WidgetStatePropertyAll(EdgeInsets.all(10)),
      ),
    );
    expect(tall - plain, 60 + 20);
  });

  testWidgets("a pie chart's theme sets the diameter and inks the figure", (
    tester,
  ) async {
    await tester.pumpWidget(
      columnHost(
        const MinimalPieChart(
          legend: false,
          centerValue: '12',
          slices: [MinimalChartSlice('Work', 3), MinimalChartSlice('Rest', 1)],
        ),
        theme: themed(
          const MinimalComponentThemes(
            pieChart: MinimalStyle(
              foregroundColor: WidgetStatePropertyAll(_red),
              fixedSize: WidgetStatePropertyAll(Size.square(120)),
            ),
          ),
        ),
      ),
    );
    expect(tester.widget<Text>(find.text('12')).style?.color, _red);
    expect(
      tester.getSize(
        find
            .descendant(
              of: find.byType(MinimalPieChart),
              matching: find.byType(CustomPaint),
            )
            .first,
      ),
      const Size.square(120),
    );
  });

  testWidgets("a heatmap's style inks the kept days and rims today", (
    tester,
  ) async {
    const blue = Color(0xFF3050D0);
    await tester.pumpWidget(
      columnHost(
        const MinimalHeatmap(
          levels: [0, 1, 2, 2, 0, 1, 2],
          today: 6,
          style: MinimalStyle(
            backgroundColor: WidgetStatePropertyAll(_red),
            side: WidgetStatePropertyAll(BorderSide(color: blue)),
          ),
        ),
      ),
    );
    final painter = tester
        .widget<CustomPaint>(
          find.descendant(
            of: find.byType(MinimalHeatmap),
            matching: find.byType(CustomPaint),
          ),
        )
        .painter!;
    expect(((painter as dynamic).colors as List<Color>)[2], _red);
    expect((painter as dynamic).ring, blue);
  });

  testWidgets("a segment bar's theme inks the filled segments", (tester) async {
    await tester.pumpWidget(
      columnHost(
        const MinimalSegmentBar(value: 1, total: 2),
        theme: themed(
          const MinimalComponentThemes(
            segmentBar: MinimalStyle(
              backgroundColor: WidgetStateMapper({WidgetState.selected: _red}),
            ),
          ),
        ),
      ),
    );
    final segments = tester
        .widgetList<AnimatedContainer>(find.byType(AnimatedContainer))
        .toList();
    expect(colourOf(segments.first.decoration), _red);
    expect(colourOf(segments.last.decoration), isNot(_red));
  });

  testWidgets("week dots' style inks the kept days and sizes the squares", (
    tester,
  ) async {
    await tester.pumpWidget(
      columnHost(
        const Align(
          alignment: Alignment.topLeft,
          child: MinimalWeekDots(
            completedDays: [true, false, false, false, false, false, false],
            style: MinimalStyle(
              backgroundColor: WidgetStateMapper({WidgetState.selected: _red}),
              fixedSize: WidgetStatePropertyAll(Size.square(10)),
            ),
          ),
        ),
      ),
    );
    final days = tester
        .widgetList<Container>(
          find.descendant(
            of: find.byType(MinimalWeekDots),
            matching: find.byType(Container),
          ),
        )
        .toList();
    expect(colourOf(days.first.decoration), _red);
    expect(colourOf(days[1].decoration), isNot(_red));
    expect(
      tester.getSize(
        find
            .descendant(
              of: find.byType(MinimalWeekDots),
              matching: find.byType(Container),
            )
            .first,
      ),
      const Size.square(10),
    );
  });

  testWidgets("a timeline's style frames its entries as a group", (
    tester,
  ) async {
    await tester.pumpWidget(
      columnHost(
        MinimalTimeline(
          entries: [
            MinimalActivity(
              at: DateTime(2026, 8, 28, 7, 12),
              text: 'Marked done',
            ),
          ],
          style: const MinimalStyle(
            backgroundColor: WidgetStatePropertyAll(_red),
            borderRadius: WidgetStatePropertyAll(
              BorderRadius.all(Radius.circular(8)),
            ),
          ),
        ),
      ),
    );
    final frame = tester.widget<DecoratedBox>(
      find
          .descendant(
            of: find.byType(MinimalTimeline),
            matching: find.byType(DecoratedBox),
          )
          .first,
    );
    expect(colourOf(frame.decoration), _red);
  });

  testWidgets("an activity's theme inks its event and fills its row", (
    tester,
  ) async {
    await tester.pumpWidget(
      columnHost(
        MinimalActivity(at: DateTime(2026, 8, 28, 7, 12), text: 'Marked done'),
        theme: themed(
          const MinimalComponentThemes(
            activity: MinimalStyle(
              backgroundColor: WidgetStatePropertyAll(_red),
              foregroundColor: WidgetStatePropertyAll(_red),
            ),
          ),
        ),
      ),
    );
    final row = find.byType(MinimalActivity);
    final words = tester.widget<RichText>(
      find.descendant(
        of: row,
        matching: find.byWidgetPredicate(
          (w) => w is RichText && w.text.toPlainText().contains('Marked done'),
        ),
      ),
    );
    final spans = <TextSpan>[];
    words.text.visitChildren((span) {
      if (span is TextSpan && span.text == 'Marked done') spans.add(span);
      return true;
    });
    expect(spans.single.style?.color, _red);
    final face = tester.widget<Container>(
      find
          .descendant(
            of: row,
            matching: find.byWidgetPredicate(
              (w) => w is Container && w.decoration != null,
            ),
          )
          .first,
    );
    expect(colourOf(face.decoration), _red);
  });

  testWidgets("an avatar group's style sizes it and fills the overflow disc", (
    tester,
  ) async {
    await tester.pumpWidget(
      columnHost(
        const Align(
          alignment: Alignment.topLeft,
          child: MinimalAvatarGroup(
            ['Hanna Berg', 'Oskar Lind', 'Ines Duarte'],
            max: 1,
            style: MinimalStyle(
              backgroundColor: WidgetStatePropertyAll(_red),
              foregroundColor: WidgetStatePropertyAll(Color(0xFFFFFFFF)),
              fixedSize: WidgetStatePropertyAll(Size.square(32)),
            ),
          ),
        ),
      ),
    );
    expect(tester.getSize(find.byType(MinimalAvatarGroup)).height, 32);
    expect(
      tester.widget<Text>(find.text('+2')).style?.color,
      const Color(0xFFFFFFFF),
    );
    expect(
      tester
          .widgetList<Container>(
            find.descendant(
              of: find.byType(MinimalAvatarGroup),
              matching: find.byType(Container),
            ),
          )
          .any((c) => colourOf(c.decoration) == _red),
      isTrue,
    );
  });

  testWidgets("a palette swatch's style sizes and rims its tile", (
    tester,
  ) async {
    const palette = RawNamedPalette(
      id: 'ember',
      label: 'Ember',
      swatches: [Color(0xFFE5602F), Color(0xFFFFFFFF)],
      darkSwatches: [Color(0xFFFF8A5C), Color(0xFF110F0E)],
    );
    await tester.pumpWidget(
      columnHost(
        const Align(
          alignment: Alignment.topLeft,
          child: MinimalPaletteSwatch(
            palette,
            style: MinimalStyle(
              sideColor: WidgetStatePropertyAll(_red),
              fixedSize: WidgetStatePropertyAll(Size.square(24)),
            ),
          ),
        ),
      ),
    );
    expect(
      tester.getSize(find.byType(MinimalPaletteSwatch)),
      const Size.square(24),
    );
    final tile = tester.widget<DecoratedBox>(
      find
          .descendant(
            of: find.byType(MinimalPaletteSwatch),
            matching: find.byType(DecoratedBox),
          )
          .first,
    );
    expect(
      ((tile.decoration as BoxDecoration).border! as Border).top.color,
      _red,
    );
  });

  testWidgets("a media frame's theme rims it and sets its size", (
    tester,
  ) async {
    await tester.pumpWidget(
      columnHost(
        const MinimalMedia(MinimalPlaceholderImage(MinimalMediaKind.food, 1)),
        theme: themed(
          const MinimalComponentThemes(
            media: MinimalStyle(
              sideColor: WidgetStatePropertyAll(_red),
              fixedSize: WidgetStatePropertyAll(Size.fromHeight(90)),
            ),
          ),
        ),
      ),
    );
    final frame = tester.widget<Container>(
      find
          .descendant(
            of: find.byType(MinimalMedia),
            matching: find.byType(Container),
          )
          .first,
    );
    expect(
      ((frame.foregroundDecoration! as BoxDecoration).border! as Border)
          .top
          .color,
      _red,
    );
    expect(tester.getSize(find.byType(MinimalMedia)).height, 90);
  });

  testWidgets("a date picker's style fills its pills and inks its value", (
    tester,
  ) async {
    await tester.pumpWidget(
      columnHost(
        MinimalDatePicker(
          labelText: 'Due',
          value: DateTime(2026, 8, 28, 9, 30),
          mode: MinimalDatePickerMode.date,
          onChanged: (_) {},
          style: const MinimalStyle(
            backgroundColor: WidgetStatePropertyAll(_red),
            foregroundColor: WidgetStatePropertyAll(_red),
          ),
        ),
      ),
    );
    final picker = find.byType(MinimalDatePicker);
    expect(
      tester
          .widgetList<Container>(
            find.descendant(of: picker, matching: find.byType(Container)),
          )
          .any((c) => colourOf(c.decoration) == _red),
      isTrue,
    );
    final value = tester.widget<Text>(
      find.descendant(
        of: picker,
        matching: find.byWidgetPredicate(
          (w) => w is Text && (w.data ?? '').contains('2026'),
        ),
      ),
    );
    expect(value.style?.color, _red);
  });

  testWidgets("a boxed date picker's theme fills its boxes over the field's", (
    tester,
  ) async {
    await tester.pumpWidget(
      columnHost(
        MinimalDatePicker(
          labelText: 'Due',
          value: DateTime(2026, 8, 28, 9, 30),
          presentation: MinimalDatePickerPresentation.field,
          onChanged: (_) {},
        ),
        theme: themed(
          const MinimalComponentThemes(
            textField: MinimalStyle(
              backgroundColor: WidgetStatePropertyAll(Color(0xFF00FF00)),
            ),
            datePicker: MinimalStyle(
              backgroundColor: WidgetStatePropertyAll(_red),
            ),
          ),
        ),
      ),
    );
    final fills = tester
        .widgetList<Container>(
          find.descendant(
            of: find.byType(MinimalDatePicker),
            matching: find.byType(Container),
          ),
        )
        .map((c) => colourOf(c.decoration))
        .where((c) => c != null)
        .toList();
    expect(fills, isNotEmpty);
    expect(fills.every((c) => c == _red), isTrue);
  });

  testWidgets("a time picker hands its style to the value's pill", (
    tester,
  ) async {
    await tester.pumpWidget(
      columnHost(
        MinimalTimePicker(
          labelText: 'Remind me at',
          value: DateTime(2026, 8, 28, 9, 30),
          onChanged: (_) {},
          style: const MinimalStyle(
            backgroundColor: WidgetStatePropertyAll(_red),
          ),
        ),
      ),
    );
    expect(
      tester
          .widgetList<Container>(
            find.descendant(
              of: find.byType(MinimalTimePicker),
              matching: find.byType(Container),
            ),
          )
          .any((c) => colourOf(c.decoration) == _red),
      isTrue,
    );
  });

  testWidgets("a calendar's theme fills the chosen day and sizes the marks", (
    tester,
  ) async {
    await tester.pumpWidget(
      columnHost(
        MinimalCalendar(
          firstDate: DateTime(2026),
          lastDate: DateTime(2027),
          value: DateTime(2026, 8, 28),
          onChanged: (_) {},
        ),
        theme: themed(
          MinimalComponentThemes(
            calendar: MinimalStyle(
              backgroundColor: WidgetStateProperty.resolveWith(
                (s) => s.contains(WidgetState.selected) ? _red : null,
              ),
              fixedSize: const WidgetStatePropertyAll(Size.square(28)),
            ),
          ),
        ),
      ),
    );
    final marks = tester
        .widgetList<Container>(
          find.descendant(
            of: find.byType(MinimalCalendar),
            matching: find.byWidgetPredicate(
              (w) => w is Container && w.constraints?.maxWidth == 28,
            ),
          ),
        )
        .toList();
    expect(marks.length, greaterThan(27));
    expect(marks.where((c) => colourOf(c.decoration) == _red).length, 1);
  });

  testWidgets("a date range picker's style fills its field and inks its hint", (
    tester,
  ) async {
    await tester.pumpWidget(
      columnHost(
        MinimalDateRangePicker(
          firstDate: DateTime(2026),
          lastDate: DateTime(2027),
          hintText: 'Pick dates',
          onChanged: (_) {},
          style: const MinimalStyle(
            backgroundColor: WidgetStatePropertyAll(_red),
            foregroundColor: WidgetStatePropertyAll(_red),
          ),
        ),
      ),
    );
    expect(tester.widget<Text>(find.text('Pick dates')).style?.color, _red);
    expect(
      tester
          .widgetList<Container>(
            find.descendant(
              of: find.byType(MinimalDateRangePicker),
              matching: find.byType(Container),
            ),
          )
          .any((c) => colourOf(c.decoration) == _red),
      isTrue,
    );
  });

  testWidgets("a carousel's style grounds its frame and sets its height", (
    tester,
  ) async {
    await tester.pumpWidget(
      columnHost(
        const MinimalCarouselView(
          showControls: false,
          style: MinimalStyle(
            backgroundColor: WidgetStatePropertyAll(_red),
            fixedSize: WidgetStatePropertyAll(Size.fromHeight(120)),
          ),
          children: [SizedBox.expand(), SizedBox.expand()],
        ),
      ),
    );
    expect(tester.getSize(find.byType(MinimalCarouselView)).height, 120);
    expect(
      tester
          .widgetList<Container>(
            find.descendant(
              of: find.byType(MinimalCarouselView),
              matching: find.byType(Container),
            ),
          )
          .any((c) => colourOf(c.decoration) == _red),
      isTrue,
    );
  });

  testWidgets("a colour picker's theme rims its area", (tester) async {
    await tester.pumpWidget(
      columnHost(
        MinimalColorPicker(value: const Color(0xFF2563EB), onChanged: (_) {}),
        theme: themed(
          const MinimalComponentThemes(
            colorPicker: MinimalStyle(sideColor: WidgetStatePropertyAll(_red)),
          ),
        ),
      ),
    );
    expect(
      tester
          .widgetList<Container>(
            find.descendant(
              of: find.byType(MinimalColorPicker),
              matching: find.byType(Container),
            ),
          )
          .any(
            (c) => switch (c.foregroundDecoration) {
              BoxDecoration(border: Border(top: BorderSide(color: _red))) =>
                true,
              _ => false,
            },
          ),
      isTrue,
    );
  });

  testWidgets("a composer's theme fills its box and inks its draft", (
    tester,
  ) async {
    await tester.pumpWidget(
      columnHost(
        MinimalComposer(onSend: (_) {}),
        theme: themed(
          const MinimalComponentThemes(
            composer: MinimalStyle(
              backgroundColor: WidgetStatePropertyAll(_red),
              foregroundColor: WidgetStatePropertyAll(_red),
            ),
          ),
        ),
      ),
    );
    final composer = find.byType(MinimalComposer);
    expect(
      tester
          .widgetList<AnimatedContainer>(
            find.descendant(
              of: composer,
              matching: find.byType(AnimatedContainer),
            ),
          )
          .any((c) => colourOf(c.decoration) == _red),
      isTrue,
    );
    expect(
      tester
          .widget<EditableText>(
            find.descendant(of: composer, matching: find.byType(EditableText)),
          )
          .style
          .color,
      _red,
    );
  });

  testWidgets("a composer action's style fills its seat and sizes it", (
    tester,
  ) async {
    await tester.pumpWidget(
      columnHost(
        Align(
          alignment: Alignment.topLeft,
          child: MinimalComposerAction(
            onPressed: () {},
            style: const MinimalStyle(
              backgroundColor: WidgetStatePropertyAll(_red),
              fixedSize: WidgetStatePropertyAll(Size.square(36)),
            ),
          ),
        ),
      ),
    );
    final seat = find.byType(MinimalComposerAction);
    expect(
      tester
          .widgetList<Container>(
            find.descendant(of: seat, matching: find.byType(Container)),
          )
          .any((c) => colourOf(c.decoration) == _red),
      isTrue,
    );
    expect(
      tester
          .widgetList<Container>(
            find.descendant(of: seat, matching: find.byType(Container)),
          )
          .any(
            (c) => c.constraints == BoxConstraints.tight(const Size.square(36)),
          ),
      isTrue,
    );
  });

  testWidgets("a file upload's style sizes its zone and inks its title", (
    tester,
  ) async {
    await tester.pumpWidget(
      columnHost(
        MinimalFileUpload(
          title: 'Drop a CSV here',
          onBrowse: () {},
          style: const MinimalStyle(
            foregroundColor: WidgetStatePropertyAll(_red),
            fixedSize: WidgetStatePropertyAll(Size.fromHeight(160)),
          ),
        ),
      ),
    );
    expect(tester.getSize(find.byType(MinimalFileUpload)).height, 160);
    final title = tester.widget<RichText>(
      find.descendant(
        of: find.byType(MinimalFileUpload),
        matching: find.byWidgetPredicate(
          (w) =>
              w is RichText && w.text.toPlainText().contains('Drop a CSV here'),
        ),
      ),
    );
    expect(title.text.style?.color, _red);
  });

  testWidgets("a resizable's theme colours its divider", (tester) async {
    await tester.pumpWidget(
      columnHost(
        const SizedBox(
          height: 200,
          child: MinimalResizable(
            first: SizedBox.expand(),
            second: SizedBox.expand(),
            handle: true,
          ),
        ),
        theme: themed(
          const MinimalComponentThemes(
            resizable: MinimalStyle(
              sideColor: WidgetStatePropertyAll(_red),
              backgroundColor: WidgetStatePropertyAll(_red),
            ),
          ),
        ),
      ),
    );
    final resizable = find.byType(MinimalResizable);
    expect(
      tester
          .widgetList<ColoredBox>(
            find.descendant(of: resizable, matching: find.byType(ColoredBox)),
          )
          .any((b) => b.color == _red),
      isTrue,
    );
    expect(
      tester
          .widgetList<Container>(
            find.descendant(of: resizable, matching: find.byType(Container)),
          )
          .any((c) => colourOf(c.decoration) == _red),
      isTrue,
    );
  });

  testWidgets("swipe actions' style grounds and inks the revealed squares", (
    tester,
  ) async {
    await tester.pumpWidget(
      columnHost(
        MinimalSwipeActions(
          initiallyOpen: true,
          trailing: [MinimalSwipeAction('Delete', onPressed: () {})],
          style: const MinimalStyle(
            backgroundColor: WidgetStatePropertyAll(_red),
            foregroundColor: WidgetStatePropertyAll(_red),
          ),
          child: const SizedBox(height: 44, child: Text('Row')),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(find.text('Delete')).style?.color, _red);
    expect(
      tester
          .widgetList<DecoratedBox>(
            find.descendant(
              of: find.byType(MinimalSwipeActions),
              matching: find.byType(DecoratedBox),
            ),
          )
          .any((b) => colourOf(b.decoration) == _red),
      isTrue,
    );
  });

  testWidgets("a dismissible's theme grounds and inks what the row uncovers", (
    tester,
  ) async {
    await tester.pumpWidget(
      columnHost(
        SizedBox(
          width: 390,
          child: MinimalDismissible(
            key: const ValueKey('row'),
            label: 'Remove',
            onDismissed: () {},
            child: const SizedBox(height: 44, child: Text('Row')),
          ),
        ),
        theme: themed(
          const MinimalComponentThemes(
            dismissible: MinimalStyle(
              backgroundColor: WidgetStatePropertyAll(_red),
              foregroundColor: WidgetStatePropertyAll(_red),
            ),
          ),
        ),
      ),
    );
    // A short pull from the trailing edge holds the word open.
    final row = tester.getRect(find.byType(MinimalDismissible));
    final gesture = await tester.startGesture(
      row.centerRight - const Offset(20, 0),
    );
    for (var i = 0; i < 8; i++) {
      await gesture.moveBy(const Offset(-10, 0));
      await tester.pump();
    }
    await gesture.up();
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(find.text('Remove')).style?.color, _red);
    expect(
      tester
          .widgetList<ColoredBox>(
            find.descendant(
              of: find.byType(MinimalDismissible),
              matching: find.byType(ColoredBox),
            ),
          )
          .any((b) => b.color == _red),
      isTrue,
    );
  });
}

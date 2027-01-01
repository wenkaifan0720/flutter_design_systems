import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/scroll_edge.dart';
import 'package:liquid_glass_design_ui/src/tone.dart' show GlassStepFill;
import 'package:ui_core/ui_core.dart' show RawChatSide, RawPlatformScope;

import 'scene.dart';

void main() {
  void no(Object? _) {}
  Widget wide(Widget child) => SizedBox(width: 400, child: child);
  Widget tall(Widget child) =>
      wide(Column(mainAxisSize: MainAxisSize.min, children: [child]));

  // What each part measures with a phone's sizes and with a Mac's: its height, or how wide it is too where that doesn't depend on words (0: not compared). A
  // phone's button is as high as its font's line and its padding; the test's font has a line of its size.
  final parts = <String, (Widget, Size, Size)>{
    'a small button': (
      GlassButton(
        onPressed: () {},
        size: GlassButtonSize.small,
        child: const Text('Save'),
      ),
      const Size(0, 25),
      const Size(0, 24),
    ),
    'a medium button': (
      GlassButton(
        onPressed: () {},
        size: GlassButtonSize.medium,
        child: const Text('Save'),
      ),
      const Size(0, 31),
      const Size(0, 28),
    ),
    'a large button': (
      GlassButton(
        onPressed: () {},
        size: GlassButtonSize.large,
        child: const Text('Save'),
      ),
      const Size(0, 47),
      const Size(0, 36),
    ),
    'a round button': (
      GlassButton.round(
        onPressed: () {},
        semanticLabel: 'Add',
        icon: const Icon(CupertinoIcons.plus),
      ),
      const Size(44, 44),
      const Size(36, 36),
    ),
    "a bar's button": (
      GlassButtonGroup(
        items: [
          GlassBarItem(
            icon: const Icon(CupertinoIcons.plus),
            semanticLabel: 'Add',
            onPressed: () {},
          ),
        ],
      ),
      const Size(44, 44),
      const Size(36, 36),
    ),
    'segments': (
      GlassSegmentedControl<int>(
        value: 0,
        onChanged: no,
        children: const {0: Text('One'), 1: Text('Two')},
      ),
      const Size(0, 32),
      const Size(0, 28),
    ),
    'tabs along the top': (
      GlassTabBar.strip(
        tabs: const [
          GlassTab(label: 'One'),
          GlassTab(label: 'Two'),
        ],
        index: 0,
        onChanged: no,
        onShowSidebar: () {},
      ),
      // The test's letters are squares of the names' size, three on each tab.
      const Size(8 + 56 + 2 * (32 + 3 * 17), 44),
      const Size(8 + 46 + 2 * (28 + 3 * 13), 36),
    ),
    'a switch': (
      GlassSwitch(value: true, onChanged: no),
      const Size(63, 28),
      const Size(54, 24),
    ),
    'a stepper': (
      GlassStepper(value: 1, onChanged: no),
      const Size(93, 40),
      // A Mac's is AppKit's: two arrows one over the other.
      const Size(20, 24),
    ),
    'a slider': (
      wide(GlassSlider(value: .5, onChanged: no)),
      const Size(400, 28),
      const Size(400, 20),
    ),
    'a field': (
      wide(const GlassTextField(hintText: 'Name')),
      const Size(400, 48),
      // A Mac's is AppKit's box, as the fields beside it are.
      const Size(400, 24),
    ),
    'a capsule': (
      wide(
        const GlassTextField(
          hintText: 'Name',
          fieldStyle: GlassTextFieldStyle.filled,
        ),
      ),
      const Size(400, 48),
      const Size(400, 28),
    ),
    'a field of glass': (
      wide(
        const GlassTextField(
          hintText: 'Name',
          fieldStyle: GlassTextFieldStyle.glass,
        ),
      ),
      const Size(400, 48),
      const Size(400, 28),
    ),
    'a bordered field': (
      wide(
        const GlassTextField(
          hintText: 'Name',
          fieldStyle: GlassTextFieldStyle.bordered,
        ),
      ),
      const Size(400, 34),
      const Size(400, 24),
    ),
    'a plain field': (
      wide(
        const GlassTextField(
          hintText: 'Name',
          fieldStyle: GlassTextFieldStyle.plain,
        ),
      ),
      const Size(400, 52),
      const Size(400, 32),
    ),
    'a search field': (
      wide(const GlassSearchField()),
      const Size(400, 48),
      const Size(400, 28),
    ),
    'a menu picker': (
      GlassMenuPicker<int>(value: 1, options: const [1, 2], onChanged: no),
      const Size(0, 44),
      const Size(0, 24),
    ),
    'a menu picker of glass': (
      GlassMenuPicker<int>(
        value: 1,
        options: const [1, 2],
        onChanged: no,
        glass: true,
      ),
      const Size(0, 36),
      const Size(0, 28),
    ),
    "a list's row": (
      wide(const GlassListRow(title: Text('Inbox'))),
      const Size(400, 52),
      const Size(400, 32),
    ),
    "a list's row with a second line": (
      wide(const GlassListRow(title: Text('Inbox'), subtitle: Text('Three'))),
      const Size(400, 70.8),
      const Size(400, 40),
    ),
    "a card's row and its header": (
      tall(
        const GlassListSection(
          margin: EdgeInsets.zero,
          header: Text('Today'),
          children: [GlassListRow(title: Text('Inbox'))],
        ),
      ),
      const Size(400, 109.8),
      const Size(400, 86),
    ),
    'a chip': (
      GlassChip(label: const Text('Review'), selected: true, onSelected: no),
      const Size(0, 32),
      const Size(0, 24),
    ),
    'a tag': (
      const GlassTag(label: Text('Review')),
      const Size(110, 21),
      const Size(80, 18),
    ),
    'a key cap': (
      const GlassKeyCap(child: Text('K')),
      const Size(22.1, 22.1),
      const Size(18.7, 18.7),
    ),
    'a message': (
      tall(const GlassChatBubble(side: RawChatSide.outgoing, text: 'Yes')),
      const Size(400, 33),
      const Size(400, 27),
    ),
    'pages': (
      GlassPagination(index: 0, count: 3, onChanged: no),
      const Size(0, 44),
      const Size(0, 36),
    ),
    'a path': (
      GlassBreadcrumb(items: const ['Home', 'Files'], onSelected: no),
      const Size(174.2, 0),
      const Size(136.89, 0),
    ),
    'a day to choose': (
      GlassDatePicker(
        value: DateTime(2027, 3, 14),
        onChanged: no,
        firstDate: DateTime(2027),
        lastDate: DateTime(2028),
      ),
      const Size(0, 34.33),
      const Size(0, 26),
    ),
    'a calendar': (
      SizedBox(
        width: 320,
        child: GlassCalendar(
          value: DateTime(2027, 3, 14),
          onChanged: no,
          firstDate: DateTime(2027),
          lastDate: DateTime(2028),
        ),
      ),
      const Size(320, 360),
      const Size(320, 275.3),
    ),
    'a wheel': (
      wide(GlassPicker(items: const ['S', 'M'], value: 0, onChanged: no)),
      const Size(400, 216),
      const Size(400, 216 * 13 / 17),
    ),
    'a colour well': (
      GlassColorWell(value: const Color(0xFF3366CC), onChanged: no),
      const Size(35.5, 35.5),
      const Size(44, 24),
    ),
    'a card': (
      const GlassCard(child: SizedBox(width: 100, height: 40)),
      const Size(132, 72),
      const Size(124, 64),
    ),
    'a stat': (
      wide(const GlassStat(label: 'Steps', value: '8,412')),
      const Size(400, 88),
      const Size(400, 65),
    ),
    'stars': (
      GlassRating(value: 3, onChanged: no),
      const Size(268, 44),
      const Size(108, 24),
    ),
    'a code': (
      const GlassOtpField(length: 4),
      const Size(200, 79),
      const Size(158.6, 64.8),
    ),
    'a button that parts': (
      GlassFab(
        icon: const Icon(CupertinoIcons.plus),
        semanticLabel: 'New',
        actions: [
          GlassFabAction(
            icon: const Icon(CupertinoIcons.pencil),
            label: 'Note',
            onPressed: () {},
          ),
        ],
      ),
      const Size(56, 116),
      const Size(36, 76),
    ),
    'a button with a menu': (
      GlassSplitButton(
        label: const Text('Send'),
        onPressed: () {},
        items: [GlassMenuItem(label: 'Later', onPressed: () {})],
      ),
      const Size(0, 34),
      const Size(0, 28),
    ),
    'a banner': (
      tall(const GlassBanner(margin: EdgeInsets.zero, message: Text('Saved'))),
      const Size(400, 44),
      const Size(400, 34),
    ),
    'a file being sent': (
      tall(const GlassUploadRow(name: Text('plan.pdf'), progress: .5)),
      const Size(400, 27),
      const Size(400, 25),
    ),
    'steps': (
      wide(const GlassStepProgress(steps: ['Cart', 'Paid'], index: 1)),
      const Size(400, 51),
      const Size(400, 38),
    ),
    'a timeline': (
      wide(
        const GlassTimeline(
          entries: [
            GlassTimelineEntry(title: Text('Sent'), time: Text('9:00')),
          ],
        ),
      ),
      const Size(400, 36),
      const Size(400, 31),
    ),
  };

  Future<Size> measured(
    WidgetTester t,
    Widget part,
    TargetPlatform platform, {
    Widget Function(Widget child)? within,
  }) async {
    final at = GlobalKey();
    final here = KeyedSubtree(key: at, child: part);
    await t.pumpWidget(
      RawPlatformScope(
        key: UniqueKey(),
        platform: platform,
        child: GlassApp(home: Center(child: within?.call(here) ?? here)),
      ),
    );
    await t.pump(const Duration(milliseconds: 400));
    // A button's glass: what a finger reaches is more on a phone.
    return t.getSize(
      part is GlassButton
          ? find.descendant(of: find.byKey(at), matching: find.byType(Glass))
          : find.byKey(at),
    );
  }

  for (final MapEntry(:key, value: (part, touch, desktop)) in parts.entries) {
    testWidgets('$key: a phone has its size, a Mac its own', (t) async {
      await ready(t, size: const Size(800, 600));
      Matcher sized(Size size) => isA<Size>()
          .having(
            (s) => s.height,
            'height',
            size.height == 0
                ? greaterThan(0)
                : moreOrLessEquals(size.height, epsilon: .06),
          )
          .having(
            (s) => s.width,
            'width',
            size.width == 0
                ? greaterThan(0)
                : moreOrLessEquals(size.width, epsilon: .06),
          );
      expect(await measured(t, part, TargetPlatform.iOS), sized(touch));
      expect(await measured(t, part, TargetPlatform.android), sized(touch));
      for (final platform in [
        TargetPlatform.macOS,
        TargetPlatform.windows,
        TargetPlatform.linux,
      ]) {
        expect(await measured(t, part, platform), sized(desktop));
      }
      expect(
        await measured(
          t,
          part,
          TargetPlatform.iOS,
          within: (child) => GlassSizes.desktop(child: child),
        ),
        // A finger's least room stays round a chip there.
        anyOf(sized(desktop), sized(Size(desktop.width, 28))),
        reason: 'GlassSizes.desktop in an app that presents as an iPad',
      );
      expect(
        await measured(
          t,
          part,
          TargetPlatform.macOS,
          within: (child) => GlassSizes.touch(child: child),
        ),
        sized(touch),
        reason: 'GlassSizes.touch on a Mac',
      );
    });
  }

  // In a bar, and in what opens over the page from one.
  testWidgets(
    "a colour picker on a page is a phone's, drawn as a Mac's words are to a phone's",
    (t) async {
      await ready(t, size: const Size(800, 1200));
      Future<double> high(double width, {required bool desk}) async {
        final picker = Align(
          child: SizedBox(
            width: width,
            child: GlassColorPicker(
              value: const Color(0xFF0088FF),
              onChanged: no,
            ),
          ),
        );
        await t.pumpWidget(
          stage(
            desk
                ? GlassSizes.desktop(child: picker)
                : GlassSizes.touch(child: picker),
          ),
        );
        return t.getSize(find.byType(GlassColorPicker)).height;
      }

      final phone = await high(400, desk: false);
      expect(
        await high(400 * 13 / 17, desk: true),
        moreOrLessEquals(phone * 13 / 17, epsilon: .5),
      );
    },
  );

  testWidgets("an app's own words and icons have the sizes round its host", (
    t,
  ) async {
    await ready(t, size: const Size(800, 600));
    for (final (of, words, icon) in [
      (({required Widget child}) => GlassSizes.touch(child: child), 17, 22),
      (({required Widget child}) => GlassSizes.desktop(child: child), 13, 17),
    ]) {
      await t.pumpWidget(
        MediaQuery.fromView(
          view: t.view,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: of(child: const GlassHost(child: Text('Words'))),
          ),
        ),
      );
      final at = t.element(find.text('Words'));
      expect(DefaultTextStyle.of(at).style.fontSize, words);
      expect(IconTheme.of(at).size, icon);
    }
  });

  testWidgets("in a Mac's bar every pane is as high as the keys, 8 apart", (
    t,
  ) async {
    await ready(t, size: const Size(1200, 600));
    const save = ValueKey('save');
    Widget bar(GlassSizes Function({required Widget child}) sizes) => GlassApp(
      home: sizes(
        child: Align(
          alignment: Alignment.topCenter,
          child: GlassNavigationBar(
            title: const Text('Inbox'),
            trailing: [
              GlassButtonGroup(
                items: [
                  GlassBarItem(
                    icon: const Icon(CupertinoIcons.line_horizontal_3_decrease),
                    semanticLabel: 'Filter',
                    selected: true,
                    onPressed: () {},
                  ),
                  GlassBarItem(
                    icon: const Icon(CupertinoIcons.plus),
                    semanticLabel: 'Add',
                    onPressed: () {},
                  ),
                ],
              ),
              GlassSegmentedControl<int>(
                value: 0,
                onChanged: no,
                children: const {0: Text('One'), 1: Text('Longer')},
              ),
              GlassMenuPicker<int>(
                value: 1,
                options: const [1, 2],
                onChanged: no,
                glass: true,
              ),
              GlassButton(
                key: save,
                onPressed: () {},
                child: const Text('Save'),
              ),
              const SizedBox(width: 200, child: GlassSearchField()),
            ],
          ),
        ),
      ),
    );
    final panes = [
      find.byType(GlassButtonGroup),
      find.byType(GlassSegmentedControl<int>),
      find.byType(GlassMenuPicker<int>),
      find.byKey(save),
      find.byType(GlassSearchField),
    ];
    List<Rect> rects() => [for (final pane in panes) t.getRect(pane)];
    await t.pumpWidget(bar(GlassSizes.desktop));
    final desktop = rects();
    for (final (i, pane) in desktop.indexed) {
      expect(pane.height, 36, reason: '${panes[i]}');
      expect(pane.center.dy, desktop.first.center.dy, reason: '${panes[i]}');
      if (i > 0) {
        expect(
          pane.left - desktop[i - 1].right,
          moreOrLessEquals(8, epsilon: .01),
          reason: '${panes[i]}',
        );
      }
    }
    // Two keys on circles of 28, 4 in from the glass's edge and 8 apart.
    expect(desktop.first.width, 72);
    // The widest segment's words have 11.5 beside them.
    final place = desktop[1].width / 2,
        words = t.getSize(find.text('Longer').first);
    expect((place - words.width) / 2, closeTo(11.5, .5));
    await t.pumpWidget(bar(GlassSizes.touch));
    final touch = rects();
    expect(touch.first.height, 44);
    expect(touch[1].left - touch[0].right, moreOrLessEquals(12, epsilon: .01));
  });

  testWidgets("the edge under a bar ends 10 under its glass, a Mac's too", (
    t,
  ) async {
    Future<double> under(
      Size window,
      GlassSizes Function({required Widget child}) sizes,
    ) async {
      await ready(t, size: window);
      await t.pumpWidget(
        GlassApp(
          home: sizes(
            child: Align(
              alignment: Alignment.topCenter,
              child: GlassNavigationBar(
                trailing: [
                  GlassButtonGroup(
                    items: [
                      GlassBarItem(
                        icon: const Icon(CupertinoIcons.plus),
                        semanticLabel: 'Add',
                        onPressed: () {},
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      return t.getRect(find.byType(GlassScrollEdge)).bottom -
          t.getRect(find.byType(GlassButtonGroup)).bottom;
    }

    expect(await under(const Size(400, 800), GlassSizes.touch), 10);
    expect(await under(const Size(400, 800), GlassSizes.desktop), 10);
    expect(await under(const Size(1200, 800), GlassSizes.desktop), 10);
  });

  testWidgets("what opens from a Mac's bar has a page's sizes", (t) async {
    await ready(t, size: const Size(1200, 800));
    await t.pumpWidget(
      GlassApp(
        home: GlassSizes.desktop(
          child: Align(
            alignment: Alignment.topCenter,
            child: GlassNavigationBar(
              title: const Text('Inbox'),
              trailing: [
                GlassPopover(
                  open: true,
                  content: (context) => SizedBox(
                    width: 200,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        GlassSegmentedControl<int>(
                          value: 0,
                          onChanged: no,
                          children: const {0: Text('One'), 1: Text('Two')},
                        ),
                        const GlassTextField(hintText: 'Name'),
                      ],
                    ),
                  ),
                  child: const SizedBox.square(dimension: 36),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(t.getSize(find.byType(GlassSegmentedControl<int>)).height, 28);
    expect(t.getSize(find.byType(GlassTextField)).height, 24);
  });

  testWidgets('what comes over the page has the sizes round it', (t) async {
    await ready(t, size: const Size(1200, 800));
    late BuildContext page;
    Future<void> put(GlassSizes Function({required Widget child}) sizes) =>
        t.pumpWidget(
          GlassApp(
            key: UniqueKey(),
            builder: (context, child) => sizes(child: child!),
            home: Builder(
              builder: (context) {
                page = context;
                return const SizedBox.expand();
              },
            ),
          ),
        );
    Rect glass() => t.getRect(find.byType(Glass).last);
    for (final (sizes, alert, answer, row) in [
      (GlassSizes.touch, 320.0, 48.0, 38.0),
      (GlassSizes.desktop, 260.0, 28.0, 28.0),
    ]) {
      await put(sizes);
      final alerted = showGlassAlert(
        page,
        title: 'Delete?',
        actions: [GlassAlertAction(label: 'Delete', onPressed: () {})],
      );
      await t.pumpAndSettle();
      expect(glass().width, alert);
      expect(
        t.getSize(
          find
              .ancestor(
                of: find.text('Delete'),
                matching: find.byType(GlassStepFill),
              )
              .first,
        ),
        Size(alert - 32, answer),
      );
      await t.tap(find.text('Delete'));
      await t.pumpAndSettle();
      await alerted;
      final asked = showGlassCommandPalette(
        page,
        commands: [
          GlassCommand(label: 'New Album', onPressed: () {}),
          GlassCommand(label: 'New Note', onPressed: () {}),
        ],
      );
      await t.pumpAndSettle();
      expect(
        t.getCenter(find.text('New Note')).dy -
            t.getCenter(find.text('New Album')).dy,
        row,
      );
      await t.sendKeyEvent(LogicalKeyboardKey.escape);
      await t.pumpAndSettle();
      await asked;
    }
  });

  testWidgets('a key that is on is heard so and is in the accent', (t) async {
    await ready(t, size: const Size(800, 600));
    final handle = t.ensureSemantics();
    Widget keys({required bool on}) => stage(
      GlassButtonGroup(
        items: [
          GlassBarItem(
            icon: const Icon(CupertinoIcons.line_horizontal_3_decrease),
            semanticLabel: 'Filter',
            selected: on,
            onPressed: () {},
          ),
          GlassBarItem(
            icon: const Icon(CupertinoIcons.plus),
            semanticLabel: 'Add',
            onPressed: () {},
          ),
        ],
      ),
    );
    Color? ink(IconData icon) =>
        IconTheme.of(t.element(find.byIcon(icon))).color;
    final other = <Color?>[];
    for (final on in [false, true]) {
      await t.pumpWidget(keys(on: on));
      await t.pumpAndSettle();
      expect(
        t.getSemantics(find.bySemanticsLabel('Filter')),
        isSemantics(isButton: true, isSelected: on ? true : null),
      );
      expect(
        ink(CupertinoIcons.line_horizontal_3_decrease),
        on ? const Color(0xFFFFFFFF) : const Color(0xFF000000),
      );
      other.add(ink(CupertinoIcons.plus));
    }
    expect(other, everyElement(const Color(0xFF000000)));
    handle.dispose();
  });

  testWidgets('a capsule for a message is 36 high on a Mac and grows by 16', (
    t,
  ) async {
    await ready(t, size: const Size(800, 600));
    final words = TextEditingController(text: 'One');
    addTearDown(words.dispose);
    await t.pumpWidget(
      stage(
        GlassSizes.desktop(
          child: SizedBox(
            width: 400,
            child: GlassTextField(
              controller: words,
              fieldStyle: GlassTextFieldStyle.filled,
              minLines: 1,
              maxLines: 5,
            ),
          ),
        ),
      ),
    );
    expect(t.getSize(find.byType(GlassTextField)).height, 36);
    words.text = 'One\ntwo\nthree';
    await t.pump();
    expect(t.getSize(find.byType(GlassTextField)).height, 68);
  });

  testWidgets('a pull on a switch follows the pointer at a Mac\'s size', (
    t,
  ) async {
    await ready(t, size: const Size(800, 600));
    var on = false;
    await t.pumpWidget(
      StatefulBuilder(
        builder: (context, set) => stage(
          GlassSizes.desktop(
            child: GlassSwitch(value: on, onChanged: (v) => set(() => on = v)),
          ),
        ),
      ),
    );
    final box = t.getRect(find.byType(GlassSwitch));
    expect(box.size.width, moreOrLessEquals(54, epsilon: .01));
    final finger = await t.startGesture(box.centerLeft + const Offset(16, 0));
    for (var i = 0; i < 8; i++) {
      await finger.moveBy(const Offset(4, 0));
      await t.pump(const Duration(milliseconds: 16));
    }
    await finger.up();
    await t.pumpAndSettle();
    expect(on, isTrue, reason: 'pulled over by 32 points');
  });
}

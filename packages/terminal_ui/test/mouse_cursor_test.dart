// The pointer's cursor is a style slot like the others: on every part that
// takes a press, the part's `style:` gives it first, then its slot in the
// theme, then Terminal's own (a click over what presses, a text cursor over a
// field, the resize arrows over a split view's rule). For each part: its own
// cursor when nothing sets one, the style's, the theme's, and the style's
// over the theme's. A part that takes no press shows its disabled cursor.
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';

const MouseCursor _mine = SystemMouseCursors.help;
const MouseCursor _theirs = SystemMouseCursors.grab;

TermStyle _cursor(MouseCursor cursor) =>
    TermStyle.from(enabledMouseCursor: cursor);

typedef _Case = ({
  String name,
  TermComponentThemes Function(TermStyle style) slot,
  Widget Function(TermStyle? style) build,
  Finder Function() over,
});

/// The cursor a mouse shows over [over] in [part], on [theme].
Future<MouseCursor?> _shown(
  WidgetTester tester,
  TermThemeData theme,
  Widget part,
  Finder Function() over,
) async {
  await tester.pumpWidget(
    TermApp(
      debugShowCheckedModeBanner: false,
      theme: theme,
      home: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: part,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  final mouse = await tester.createGesture(
    kind: PointerDeviceKind.mouse,
    pointer: 1,
  );
  await mouse.addPointer(location: Offset.zero);
  await mouse.moveTo(tester.getCenter(over().first));
  await tester.pump();
  final shown = RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(
    1,
  );
  await mouse.removePointer();
  await tester.pump();
  return shown;
}

List<_Case> _cases() {
  void none() {}
  _Case part(
    String name,
    TermComponentThemes Function(TermStyle style) slot,
    Widget Function(TermStyle? style) build,
    Finder Function() over,
  ) => (name: name, slot: slot, build: build, over: over);
  const destinations = [
    TermNavigationDestination(label: Text('home')),
    TermNavigationDestination(label: Text('runs')),
  ];
  return [
    part(
      'button',
      (s) => TermComponentThemes(button: s),
      (s) => TermButton(label: const Text('rerun'), onPressed: none, style: s),
      () => find.text('rerun'),
    ),
    part(
      'filled button',
      (s) => TermComponentThemes(filledButton: s),
      (s) => TermButton.filled(
        label: const Text('deploy'),
        onPressed: none,
        style: s,
      ),
      () => find.text('deploy'),
    ),
    part(
      'icon button',
      (s) => TermComponentThemes(iconButton: s),
      (s) => TermIconButton(
        glyph: const Text('?'),
        semanticLabel: 'help',
        onPressed: none,
        style: s,
      ),
      () => find.byType(TermIconButton),
    ),
    part(
      'chip',
      (s) => TermComponentThemes(chip: s),
      (s) => TermChip(
        label: const Text('failed'),
        selected: true,
        onSelected: (_) {},
        style: s,
      ),
      () => find.textContaining('failed'),
    ),
    part(
      'toggle group',
      (s) => TermComponentThemes(toggleGroup: s),
      (s) => TermToggleGroup<String>(
        options: const ['list', 'tiles'],
        selected: const {'tiles'},
        labelOf: (v) => v,
        onSelectionChanged: (_) {},
        style: s,
      ),
      () => find.text('list'),
    ),
    part(
      'tab bar',
      (s) => TermComponentThemes(tabBar: s),
      (s) => TermTabBar(
        tabs: const [Text('steps'), Text('log'), Text('env')],
        selectedIndex: 0,
        onTap: (_) {},
        style: s,
      ),
      () => find.text('log'),
    ),
    part(
      'checkbox',
      (s) => TermComponentThemes(checkbox: s),
      (s) => TermCheckbox(
        value: false,
        label: const Text('auto merge'),
        onChanged: (_) {},
        style: s,
      ),
      () => find.text('auto merge'),
    ),
    part(
      'radio',
      (s) => TermComponentThemes(radio: s),
      (s) => RadioGroup<String>(
        groupValue: 'production',
        onChanged: (_) {},
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TermRadio<String>(
              value: 'staging',
              label: const Text('staging'),
              style: s,
            ),
          ],
        ),
      ),
      () => find.text('staging'),
    ),
    part(
      'switch',
      (s) => TermComponentThemes(switchTheme: s),
      (s) => TermSwitch(
        value: true,
        label: const Text('notify'),
        onChanged: (_) {},
        style: s,
      ),
      () => find.text('notify'),
    ),
    part(
      'slider',
      (s) => TermComponentThemes(slider: s),
      (s) => TermSlider(
        semanticLabel: 'share',
        value: 0.4,
        onChanged: (_) {},
        style: s,
      ),
      () => find.byType(TermSlider),
    ),
    part(
      'rating',
      (s) => TermComponentThemes(rating: s),
      (s) => TermRating(
        semanticLabel: 'stars',
        value: 3,
        onChanged: (_) {},
        style: s,
      ),
      () => find.byType(TermRating),
    ),
    part(
      'list tile',
      (s) => TermComponentThemes(listTile: s),
      (s) =>
          TermListTile(title: const Text('atlas-api'), onTap: none, style: s),
      () => find.text('atlas-api'),
    ),
    part(
      'link',
      (s) => TermComponentThemes(link: s),
      (s) => TermLink(label: const Text('the docs'), onPressed: none, style: s),
      () => find.text('the docs'),
    ),
    part(
      'breadcrumb',
      (s) => TermComponentThemes(breadcrumb: s),
      (s) => TermBreadcrumb(
        crumbs: [
          (label: '~', onPressed: none),
          (label: 'atlas-api', onPressed: none),
          (label: '#1482', onPressed: null),
        ],
        style: s,
      ),
      () => find.textContaining('atlas-api', findRichText: true),
    ),
    part(
      'navigation bar',
      (s) => TermComponentThemes(navigationBar: s),
      (s) => TermNavigationBar(
        destinations: destinations,
        selectedIndex: 0,
        onDestinationSelected: (_) {},
        style: s,
      ),
      () => find.textContaining('runs', findRichText: true),
    ),
    part(
      'rail',
      (s) => TermComponentThemes(sideBar: s),
      (s) => SizedBox(
        height: 200,
        child: TermNavigationRail(
          destinations: destinations,
          selectedIndex: 1,
          onDestinationSelected: (_) {},
          style: s,
        ),
      ),
      () => find.descendant(
        of: find.byType(TermNavigationRail),
        matching: find.byWidgetPredicate(
          (w) => w is MouseRegion && w.cursor != MouseCursor.defer,
        ),
      ),
    ),
    part(
      'disclosure',
      (s) => TermComponentThemes(disclosure: s),
      (s) => TermDisclosure(
        title: const Text('environment'),
        style: s,
        child: const Text('NODE_ENV'),
      ),
      () => find.text('environment'),
    ),
    part(
      'split view',
      (s) => TermComponentThemes(splitView: s),
      (s) => SizedBox(
        height: 120,
        child: TermSplitView(
          first: const Text('files'),
          second: const Text('preview'),
          initialFraction: 0.4,
          style: s,
        ),
      ),
      () => find.descendant(
        of: find.byType(TermSplitView),
        matching: find.byWidgetPredicate(
          (w) => w is MouseRegion && w.cursor != MouseCursor.defer,
        ),
      ),
    ),
    part(
      'text field',
      (s) => TermComponentThemes(textField: s),
      (s) => TermTextField(labelText: 'branch', hintText: 'main', style: s),
      () => find.byType(EditableText),
    ),
  ];
}

// The pointer is a desk's: a phone's touch has no cursor.
final _desk = TargetPlatformVariant.only(TargetPlatform.macOS);

void main() {
  for (final c in _cases()) {
    testWidgets(
      '${c.name}: its own, the style\'s, the theme\'s, the style\'s first',
      (tester) async {
        final base = TermThemeData.light();
        final own = await _shown(tester, base, c.build(null), c.over);
        expect(own, isNot(anyOf(_mine, _theirs)), reason: 'its own');
        expect(
          await _shown(tester, base, c.build(_cursor(_mine)), c.over),
          _mine,
          reason: 'style:',
        );
        final themed = base.copyWith(components: c.slot(_cursor(_theirs)));
        expect(
          await _shown(tester, themed, c.build(null), c.over),
          _theirs,
          reason: 'the theme\'s slot',
        );
        expect(
          await _shown(tester, themed, c.build(_cursor(_mine)), c.over),
          _mine,
          reason: 'style: over the theme',
        );
      },
      variant: _desk,
    );
  }

  testWidgets('a part that takes no press: the arrow, or the style\'s', (
    tester,
  ) async {
    final base = TermThemeData.light();
    Finder over() => find.text('rerun');
    expect(
      await _shown(
        tester,
        base,
        const TermButton(label: Text('rerun'), onPressed: null),
        over,
      ),
      SystemMouseCursors.basic,
    );
    expect(
      await _shown(
        tester,
        base,
        TermButton(
          label: const Text('rerun'),
          onPressed: null,
          style: TermStyle.from(
            enabledMouseCursor: _mine,
            disabledMouseCursor: SystemMouseCursors.forbidden,
          ),
        ),
        over,
      ),
      SystemMouseCursors.forbidden,
    );
  }, variant: _desk);
}

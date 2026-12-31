// Each part's style reaches its pixels: drawn with a loud style given to the
// part, and with the same style in the part's theme slot, the part differs
// from itself drawn plain.
import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keycap_ui/keycap_ui.dart';

import 'palette_fixtures.dart';

const _loud = KeycapStyle(
  backgroundColor: WidgetStatePropertyAll(Color(0xFFFF00FF)),
  foregroundColor: WidgetStatePropertyAll(Color(0xFF00C853)),
  sideColor: WidgetStatePropertyAll(Color(0xFFFF6D00)),
  overlayColor: WidgetStatePropertyAll(Color(0xFF00B0FF)),
  side: WidgetStatePropertyAll(BorderSide(color: Color(0xFFFF6D00), width: 3)),
);

const _icon = Icon(IconData(0xe145, fontFamily: 'MaterialIcons'));

const _places = [
  KeycapDestination(icon: _icon, label: Text('Notes')),
  KeycapDestination(icon: _icon, label: Text('Tags')),
];

typedef _Slot = KeycapThemeData Function(KeycapThemeData t, KeycapStyle s);

class _Case {
  const _Case(this.name, this.slot, this.part, {this.open});
  final String name;
  final _Slot slot;
  final Widget Function(KeycapStyle? style) part;
  final Future<void> Function(WidgetTester tester)? open;
}

final _cases = <_Case>[
  _Case(
    'spinner',
    (t, s) => t.copyWith(spinnerStyle: s),
    (s) => KeycapSpinner(value: 0.6, size: 40, style: s),
  ),
  _Case(
    'skeleton',
    (t, s) => t.copyWith(skeletonStyle: s),
    (s) => KeycapSkeleton(width: 180, style: s),
  ),
  _Case(
    'status view',
    (t, s) => t.copyWith(statusViewStyle: s),
    (s) => KeycapStatusView(
      status: KeycapStatus.error,
      title: const Text('Sync failed'),
      style: s,
    ),
  ),
  _Case(
    'empty state',
    (t, s) => t.copyWith(emptyStateStyle: s),
    (s) => KeycapEmptyState(
      icon: _icon,
      title: const Text('No notes yet'),
      style: s,
    ),
  ),
  _Case(
    'divider',
    (t, s) => t.copyWith(dividerStyle: s),
    (s) => SizedBox(width: 200, child: KeycapDivider(style: s)),
  ),
  _Case(
    'menu',
    (t, s) => t.copyWith(menuStyle: s),
    (s) => KeycapMenu(
      entries: [RawMenuEntry(label: 'Rename', onPressed: () {})],
      builder: (context, anchor) =>
          KeycapButton(onPressed: anchor.toggle, child: const Text('More')),
      style: s,
    ),
    open: (tester) => tester.tap(find.text('More')),
  ),
  _Case(
    'context menu',
    (t, s) => t.copyWith(contextMenuStyle: s),
    (s) => KeycapContextMenu(
      entries: [RawMenuEntry(label: 'Pin', onPressed: () {})],
      style: s,
      child: const SizedBox(width: 200, height: 48, child: Text('Row')),
    ),
    open: (tester) => tester.longPress(find.text('Row')),
  ),
  _Case(
    'menu bar',
    (t, s) => t.copyWith(menuBarStyle: s),
    (s) => KeycapMenuBar(
      menus: [
        RawMenuEntry(
          label: 'File',
          children: [RawMenuEntry(label: 'New', onPressed: () {})],
        ),
      ],
      style: s,
    ),
  ),
  _Case(
    'command palette',
    (t, s) => t.copyWith(commandPaletteStyle: s),
    (s) => SizedBox(
      width: 400,
      height: 300,
      child: KeycapCommandPalette(
        commands: [RawCommand(label: 'New note', onPressed: () {})],
        style: s,
      ),
    ),
  ),
  _Case(
    'breadcrumb',
    (t, s) => t.copyWith(breadcrumbStyle: s),
    (s) => KeycapBreadcrumb(
      crumbs: [
        KeycapCrumb(const Text('Folders'), onPressed: () {}),
        const KeycapCrumb(Text('Seeds')),
      ],
      style: s,
    ),
  ),
  _Case(
    'pagination',
    (t, s) => t.copyWith(paginationStyle: s),
    (s) => KeycapPagination(
      page: 2,
      pageCount: 6,
      onPageChanged: (_) {},
      style: s,
    ),
  ),
  _Case(
    'step progress',
    (t, s) => t.copyWith(stepProgressStyle: s),
    (s) => KeycapStepProgress(
      steps: const [Text('Format'), Text('Contents'), Text('Share')],
      currentStep: 1,
      style: s,
    ),
  ),
  _Case(
    'page dots',
    (t, s) => t.copyWith(pageDotsStyle: s),
    (s) => KeycapPageDots(pageCount: 4, page: 1, style: s),
  ),
  _Case(
    'toolbar',
    (t, s) => t.copyWith(toolbarStyle: s),
    (s) => KeycapToolbar(
      semanticLabel: 'Formatting',
      style: s,
      children: [KeycapButton(onPressed: () {}, child: const Text('Bold'))],
    ),
  ),
  _Case(
    'shortcut',
    (t, s) => t.copyWith(kbdStyle: s),
    (s) => KeycapShortcut(
      keys: const [Text('Ctrl'), Text('N')],
      semanticLabel: 'Control N',
      style: s,
    ),
  ),
  _Case(
    'kbd',
    (t, s) => t.copyWith(kbdStyle: s),
    (s) => KeycapKbd(const Text('Esc'), style: s),
  ),
  _Case(
    'disclosure',
    (t, s) => t.copyWith(disclosureStyle: s),
    (s) => KeycapDisclosure(
      title: const Text('Advanced export'),
      style: s,
      child: const Text('Options'),
    ),
  ),
  _Case(
    'timeline',
    (t, s) => t.copyWith(timelineStyle: s),
    (s) => KeycapTimeline(
      entries: const [
        KeycapTimelineEntry(title: Text('Created')),
        KeycapTimelineEntry(
          title: Text('Synced'),
          state: KeycapTimelineState.current,
        ),
      ],
      style: s,
    ),
  ),
  _Case(
    'tree',
    (t, s) => t.copyWith(treeStyle: s),
    (s) => KeycapTree<String>(
      controller: _forThisTest(
        RawTreeController<String>(
          roots: const ['Projects', 'Archive'],
          childrenOf: (_) => const [],
        ),
      ),
      labelOf: (n) => n,
      style: s,
    ),
  ),
  _Case(
    'reorderable list',
    (t, s) => t.copyWith(reorderableListStyle: s),
    (s) => KeycapReorderableList<String>(
      items: const ['Garden', 'Kitchen'],
      title: (f) => f,
      onReorder: (_, _) {},
      style: s,
    ),
  ),
  _Case(
    'swipe actions',
    (t, s) => t.copyWith(swipeActionsStyle: s),
    (s) => KeycapSwipeActions(
      endActions: [
        RawSwipeAction(
          label: 'Delete',
          isDestructiveAction: true,
          onPressed: () {},
        ),
      ],
      style: s,
      child: const SizedBox(width: 320, height: 56, child: Text('Row')),
    ),
    open: (tester) => tester.drag(find.text('Row'), const Offset(-200, 0)),
  ),
  _Case(
    'scroll area',
    (t, s) => t.copyWith(scrollAreaStyle: s),
    (s) {
      final scroll = _forThisTest(ScrollController());
      return SizedBox(
        width: 300,
        height: 300,
        child: KeycapScrollArea(
          controller: scroll,
          style: s,
          child: SingleChildScrollView(
            controller: scroll,
            child: const SizedBox(height: 2000, width: 300),
          ),
        ),
      );
    },
    open: (tester) =>
        tester.drag(find.byType(SingleChildScrollView), const Offset(0, -200)),
  ),
  _Case(
    'split view',
    (t, s) => t.copyWith(splitViewStyle: s),
    (s) => SizedBox(
      width: 560,
      height: 300,
      child: KeycapSplitView(
        first: const SizedBox.expand(),
        second: const SizedBox.expand(),
        minFirst: 100,
        minSecond: 100,
        style: s,
      ),
    ),
  ),
  _Case(
    'carousel',
    (t, s) => t.copyWith(carouselStyle: s),
    (s) => SizedBox(
      width: 360,
      child: KeycapCarousel(
        itemCount: 2,
        itemBuilder: (context, i) => const SizedBox.expand(),
        style: s,
      ),
    ),
  ),
  _Case(
    'refresh',
    (t, s) => t.copyWith(refreshStyle: s),
    (s) => SizedBox(
      width: 300,
      height: 400,
      child: KeycapRefresh(
        onRefresh: () => Completer<void>().future,
        style: s,
        child: ListView(
          children: const [SizedBox(height: 56, child: Text('Row'))],
        ),
      ),
    ),
    open: (tester) => tester.drag(find.text('Row'), const Offset(0, 200)),
  ),
  _Case(
    'navigation rail',
    (t, s) => t.copyWith(navigationRailStyle: s),
    (s) => SizedBox(
      height: 400,
      child: KeycapNavigationRail(
        destinations: _places,
        selectedIndex: 0,
        onDestinationSelected: (_) {},
        style: s,
      ),
    ),
  ),
  _Case(
    'side navigation',
    (t, s) => t.copyWith(sideNavigationStyle: s),
    (s) => SizedBox(
      height: 400,
      child: KeycapSideNavigation(
        destinations: _places,
        selectedIndex: 0,
        onDestinationSelected: (_) {},
        style: s,
      ),
    ),
  ),
  _Case(
    'scaffold',
    (t, s) => t.copyWith(navigationStyle: s),
    (s) => SizedBox(
      width: 390,
      height: 500,
      child: KeycapScaffold(
        destinations: _places,
        selectedIndex: 0,
        onDestinationSelected: (_) {},
        style: s,
        body: const SizedBox.expand(),
      ),
    ),
  ),
  _Case(
    'screen',
    (t, s) => t.copyWith(screenStyle: s),
    (s) => SizedBox(
      width: 390,
      height: 400,
      child: KeycapScreen(body: const Text('Body'), style: s),
    ),
  ),
  _Case(
    'page title',
    (t, s) => t.copyWith(pageTitleStyle: s),
    (s) => KeycapPageTitle(const Text('Notes'), style: s),
  ),
  _Case(
    'switch list tile',
    (t, s) => t.copyWith(switchListTileStyle: s),
    (s) => SizedBox(
      width: 320,
      child: KeycapSwitchListTile(
        title: const Text('Check spelling'),
        value: true,
        onChanged: (_) {},
        style: s,
      ),
    ),
  ),
  _Case(
    'avatar group',
    (t, s) => t.copyWith(avatarStyle: s),
    (s) => KeycapAvatarGroup(
      names: const ['Rosa Vidal', 'Tomas Berg', 'Ana Lu'],
      style: s,
    ),
  ),
  _Case(
    'media',
    (t, s) => t.copyWith(mediaStyle: s),
    (s) => SizedBox(
      width: 320,
      child: KeycapMedia(semanticLabel: 'Garden beds', style: s),
    ),
  ),
  _Case(
    'palette swatch',
    (t, s) => t.copyWith(paletteSwatchStyle: s),
    (s) => KeycapPaletteSwatch(testPalettes.first, size: 40, style: s),
  ),
  _Case(
    'drop zone',
    (t, s) => t.copyWith(dropZoneStyle: s),
    (s) => SizedBox(
      width: 360,
      child: KeycapDropZone(
        label: const Text('Drop an image'),
        onPressed: () {},
        style: s,
      ),
    ),
  ),
  _Case(
    'colour picker',
    (t, s) => t.copyWith(colorPickerStyle: s),
    (s) => SizedBox(
      width: 320,
      child: KeycapColorPicker(
        controller: _forThisTest(RawColorController(const Color(0xFF2F59CF))),
        style: s,
      ),
    ),
  ),
  _Case(
    'wheel picker',
    (t, s) => t.copyWith(wheelPickerStyle: s),
    (s) => SizedBox(
      width: 200,
      child: KeycapWheelPicker(
        columns: (_) => [
          RawPickerColumn(
            itemCount: 10,
            itemLabel: (i) => '$i',
            semanticLabel: 'Number',
          ),
        ],
        selection: const [3],
        onChanged: (_) {},
        style: s,
      ),
    ),
  ),
];

Future<ByteData> _shot(
  WidgetTester tester,
  _Case c, {
  KeycapStyle? part,
  KeycapStyle? slot,
}) async {
  final key = GlobalKey();
  final base = KeycapThemeData.light();
  // A fresh tree for each shot: nothing opened before carries over.
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(
    RepaintBoundary(
      key: key,
      child: KeycapApp(
        debugShowCheckedModeBanner: false,
        theme: slot == null ? base : c.slot(base, slot),
        home: Align(
          alignment: Alignment.topLeft,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: c.part(part),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  if (c.open case final open?) {
    await open(tester);
    await tester.pump();
  }
  await tester.pump(const Duration(milliseconds: 400));
  final boundary =
      key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final data = await tester.runAsync(() async {
    final image = await boundary.toImage();
    final bytes = await image.toByteData();
    image.dispose();
    return bytes!;
  });
  return data!;
}

int _differ(ByteData a, ByteData b) {
  var differ = 0;
  final n = a.lengthInBytes ~/ 4;
  for (var i = 0; i < n; i++) {
    for (var k = 0; k < 3; k++) {
      if ((a.getUint8(i * 4 + k) - b.getUint8(i * 4 + k)).abs() > 16) {
        differ++;
        break;
      }
    }
  }
  return differ;
}

/// [made], disposed of when the test is over.
T _forThisTest<T extends ChangeNotifier>(T made) {
  addTearDown(made.dispose);
  return made;
}

void main() {
  setUpAll(keycapLoadFonts);

  for (final c in _cases) {
    testWidgets('${c.name}: its style and its theme slot reach its pixels', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(640, 560);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final plain = await _shot(tester, c);
      final styled = await _shot(tester, c, part: _loud);
      final themed = await _shot(tester, c, slot: _loud);
      expect(tester.takeException(), isNull);
      expect(_differ(plain, styled), greaterThan(20), reason: 'style');
      expect(_differ(plain, themed), greaterThan(20), reason: 'theme slot');
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 2));
    });
  }
}

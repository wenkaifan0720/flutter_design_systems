import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// The dartdoc examples of the glass, the app, the overlays and the rows, as code: each builds, so an example can't drift from the API it
// shows. Names an app would have (Home, Comments, the actions) are stand-ins here.
class Home extends StatelessWidget {
  const Home({super.key});

  @override
  Widget build(BuildContext context) => const Center(child: Text('Home'));
}

class Comments extends StatelessWidget {
  const Comments({super.key});

  @override
  Widget build(BuildContext context) =>
      const SizedBox(height: 200, child: Text('Comments'));
}

Future<void> show(WidgetTester t, Widget home) async {
  await t.pumpWidget(
    WidgetsApp(
      color: const Color(0xFF0088FF),
      pageRouteBuilder: <T>(settings, builder) =>
          GlassPageRoute<T>(settings: settings, builder: builder),
      builder: (context, child) => GlassHost(child: child!),
      home: home,
    ),
  );
  await t.pumpAndSettle();
}

void main() {
  const icon = Icon(IconData(0xe000));
  final ran = <String>[];
  void run(String what) => ran.add(what);
  void sortBy(String way) => run(way);

  testWidgets('the app and the page', (t) async {
    await t.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF0088FF),
        pageRouteBuilder: <T>(settings, builder) =>
            GlassPageRoute<T>(settings: settings, builder: builder),
        builder: (context, child) => GlassHost(child: child!),
        home: const Home(),
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('Home'), findsOneWidget);
    await t.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: GlassScope(
          child: Stack(
            children: [
              Positioned.fill(child: ColoredBox(color: Color(0xFF336699))),
              Center(
                child: Glass(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Text('On glass'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('On glass'), findsOneWidget);
  });

  testWidgets('glass, a toolbar, chips and the button that parts', (t) async {
    final topics = ['Birds', 'Trees', 'Rivers'];
    final chosen = <String>{'Trees'};
    await show(
      t,
      StatefulBuilder(
        builder: (context, setState) => ListView(
          children: [
            const Glass(
              shape: GlassShape.rounded(24),
              tint: Color(0xFF0088FF),
              touch: GlassTouch(),
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('Tinted glass'),
              ),
            ),
            GlassToolbar(
              children: [
                GlassButtonGroup(
                  items: [
                    GlassBarItem(
                      icon: icon,
                      semanticLabel: 'Filter',
                      onPressed: () => run('filter'),
                    ),
                  ],
                ),
                const GlassBarSpacer(),
                const GlassBarStatus(child: Text('Updated just now')),
                const GlassBarSpacer(),
                GlassButtonGroup(
                  items: [
                    GlassBarItem(
                      icon: icon,
                      semanticLabel: 'Compose',
                      onPressed: () => run('compose'),
                    ),
                  ],
                ),
              ],
            ),
            GlassChips(
              children: [
                for (final topic in topics)
                  GlassChip(
                    label: Text(topic),
                    selected: chosen.contains(topic),
                    onSelected: (on) => setState(
                      () => on ? chosen.add(topic) : chosen.remove(topic),
                    ),
                  ),
              ],
            ),
            SizedBox(
              height: 240,
              child: Align(
                alignment: Alignment.bottomRight,
                child: GlassFab(
                  icon: icon,
                  semanticLabel: 'New',
                  actions: [
                    GlassFabAction(
                      icon: icon,
                      label: 'Photo',
                      onPressed: () => run('photo'),
                    ),
                    GlassFabAction(
                      icon: icon,
                      label: 'Note',
                      onPressed: () => run('note'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
    expect(find.text('Updated just now'), findsOneWidget);
    await t.tap(find.text('Birds').first);
    await t.pumpAndSettle();
    expect(chosen, {'Trees', 'Birds'});
  });

  testWidgets('a clock and a play button of glass', (t) async {
    var playing = false;
    const play = IconData(0xe000), pause = IconData(0xe001);
    const title = TextStyle(fontSize: 72, fontWeight: FontWeight.w600);
    await show(
      t,
      StatefulBuilder(
        builder: (context, setState) => GlassGroup(
          child: Column(
            children: [
              const FittedBox(
                fit: BoxFit.scaleDown,
                child: GlassText(
                  '09:41:00',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 120,
                    fontWeight: FontWeight.w600,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              GlassButton.plain(
                semanticLabel: playing ? 'Pause' : 'Play',
                onPressed: () => setState(() => playing = !playing),
                child: GlassSilhouette(
                  value: playing,
                  child: Icon(playing ? pause : play, size: 96),
                ),
              ),
              GlassText(
                playing ? 'Playing' : 'Paused',
                style: title,
                change: GlassShapeChange.fade,
                duration: const Duration(milliseconds: 400),
              ),
            ],
          ),
        ),
      ),
    );
    await t.tap(find.byType(GlassSilhouette));
    await t.pumpAndSettle();
    expect(find.bySemanticsLabel('Pause'), findsOneWidget);
    expect(find.bySemanticsLabel('Playing'), findsOneWidget);
  });

  testWidgets(
    'a popover, a sheet, a menu of rows and a toast out of its button',
    (t) async {
      var popover = false, sheet = false, menu = false;
      await show(
        t,
        StatefulBuilder(
          builder: (context, setState) => GlassSheet(
            open: sheet,
            onOpenChanged: (value) => setState(() => sheet = value),
            heights: const [.5, 1],
            semanticLabel: 'Comments',
            content: (context) => const Comments(),
            child: Column(
              children: [
                GlassPopover(
                  open: popover,
                  onOpenChanged: (value) => setState(() => popover = value),
                  content: (context) => const Padding(
                    padding: EdgeInsets.all(20),
                    child: Text('Saved to Photos'),
                  ),
                  child: GlassButton(
                    onPressed: () => setState(() => popover = true),
                    child: const Text('Details'),
                  ),
                ),
                GlassUnfold(
                  open: menu,
                  onOpenChanged: (value) => setState(() => menu = value),
                  semanticLabel: 'Sort',
                  content: (context) => GlassRows(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final way in ['Name', 'Date', 'Size'])
                          GlassRow(
                            onTap: () => sortBy(way),
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Text(way),
                            ),
                          ),
                      ],
                    ),
                  ),
                  child: const SizedBox.square(dimension: 48, child: icon),
                ),
                GlassToastAnchor(
                  tag: 'archive',
                  child: Builder(
                    builder: (context) => GlassButton(
                      onPressed: () => GlassToaster.show(
                        context,
                        RawToast(
                          message: 'Archived',
                          actionLabel: 'Undo',
                          onAction: () => run('unarchive'),
                        ),
                        from: 'archive',
                      ),
                      child: const Text('Archive'),
                    ),
                  ),
                ),
                GlassButton(
                  onPressed: () => setState(() => sheet = true),
                  child: const Text('Comment'),
                ),
                Glass(
                  shape: const GlassShape.rounded(24),
                  child: GlassRows(
                    child: GlassRow(
                      onTap: () => sortBy('Plain'),
                      child: const Padding(
                        padding: EdgeInsets.all(14),
                        child: Text('Plain'),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      await t.tap(find.text('Details'));
      await t.pumpAndSettle();
      expect(find.text('Saved to Photos'), findsOneWidget);
      await t.sendKeyEvent(LogicalKeyboardKey.escape);
      await t.pumpAndSettle();
      await t.tap(find.text('Archive'));
      await t.pumpAndSettle();
      expect(find.text('Archived'), findsOneWidget);
      await t.tap(find.text('Plain'));
      await t.pumpAndSettle();
      expect(ran, contains('Plain'));
      await t.pump(const Duration(seconds: 5));
      await t.pumpAndSettle();
    },
  );

  testWidgets('a part with settings of its own', (t) async {
    var tab = 0;
    void choose(int index) => tab = index;
    const tabs = [
      GlassTab(label: 'Today', icon: icon),
      GlassTab(label: 'Tasks', icon: icon),
    ];
    await show(
      t,
      Align(
        alignment: Alignment.bottomCenter,
        child: GlassSettings(
          glass: false,
          child: GlassTabBar(index: tab, onChanged: choose, tabs: tabs),
        ),
      ),
    );
    await t.tap(find.text('Tasks').first);
    await t.pumpAndSettle();
    expect(tab, 1);
  });
}

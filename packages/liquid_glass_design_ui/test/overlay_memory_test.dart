@Tags(['alone'])
library;

// Glass that comes and goes leaves nothing behind. Each kind is opened and closed ten times over a page of glass, and the pictures and
// images alive afterwards must be those alive after the first time. The web keeps more of its own, out of sight of these counts.
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
// ignore: implementation_imports
import 'package:liquid_glass_design_ui/src/page.dart' show PageLayer;
// ignore: implementation_imports
import 'package:liquid_glass_design_ui/src/programs.dart'
    show GlassProgram, GlassPrograms;

var _live = 0;

// Counts what is alive, and still tells whoever listened before.
void Function() _count() {
  final made = ui.Image.onCreate,
      gone = ui.Image.onDispose,
      drawn = ui.Picture.onCreate,
      freed = ui.Picture.onDispose;
  ui.Image.onCreate = (i) {
    _live++;
    made?.call(i);
  };
  ui.Image.onDispose = (i) {
    _live--;
    gone?.call(i);
  };
  ui.Picture.onCreate = (p) {
    _live++;
    drawn?.call(p);
  };
  ui.Picture.onDispose = (p) {
    _live--;
    freed?.call(p);
  };
  return () {
    ui.Image.onCreate = made;
    ui.Image.onDispose = gone;
    ui.Picture.onCreate = drawn;
    ui.Picture.onDispose = freed;
  };
}

enum _Kind { inspector, confirmation, alert, sheet, fullSheet, popover, menu }

class _Host extends StatefulWidget {
  const _Host({super.key});

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  _Kind? open;

  void show(_Kind? kind) => setState(() => open = kind);

  @override
  Widget build(BuildContext context) => GlassSheet(
    open: open == _Kind.sheet || open == _Kind.fullSheet,
    onOpenChanged: (o) => show(o ? open : null),
    heights: const [.5, 1],
    content: (context) => const Center(child: Text('A sheet')),
    child: GlassInspector(
      open: open == _Kind.inspector,
      onOpenChanged: (o) => show(o ? _Kind.inspector : null),
      inspector: const Padding(
        padding: EdgeInsets.all(20),
        child: Text('Details'),
      ),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1B5E20), Color(0xFF0D47A1), Color(0xFFBF360C)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Wrap(
            spacing: 16,
            runSpacing: 16,
            alignment: WrapAlignment.center,
            children: [
              // Glass on the page, which each capture draws again.
              for (final name in ['One', 'Two', 'Three'])
                GlassButton(onPressed: () {}, child: Text(name)),
              GlassConfirmationDialog(
                open: open == _Kind.confirmation,
                onOpenChanged: (o) => show(o ? _Kind.confirmation : null),
                title: 'Remove the last place?',
                actions: [
                  GlassAlertAction(
                    label: 'Remove',
                    isDestructiveAction: true,
                    onPressed: () {},
                  ),
                  GlassAlertAction(
                    label: 'Cancel',
                    cancel: true,
                    onPressed: () {},
                  ),
                ],
                child: GlassButton(
                  onPressed: () {},
                  child: const Text('Remove…'),
                ),
              ),
              GlassPopover(
                open: open == _Kind.popover,
                onOpenChanged: (o) => show(o ? _Kind.popover : null),
                content: (context) => const Padding(
                  padding: EdgeInsets.all(20),
                  child: Text('A popover'),
                ),
                child: GlassButton(
                  onPressed: () {},
                  child: const Text('About'),
                ),
              ),
              GlassMenu(
                semanticLabel: 'Sort by',
                items: [
                  for (final name in ['Name', 'Date', 'Size'])
                    GlassMenuItem(label: name, onPressed: () {}),
                ],
                child: const Padding(
                  padding: EdgeInsets.all(12),
                  child: Text('Sort by'),
                ),
              ),
              Builder(
                builder: (context) => GlassButton(
                  onPressed: () => showGlassAlert(
                    context,
                    title: 'Clear the list?',
                    message: 'The places you added are removed.',
                    actions: [
                      GlassAlertAction(
                        label: 'Cancel',
                        cancel: true,
                        onPressed: () {},
                      ),
                      GlassAlertAction(
                        label: 'Clear',
                        isDestructiveAction: true,
                        onPressed: () {},
                      ),
                    ],
                  ),
                  child: const Text('Clear'),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets(
    'each glass that comes and goes, opened and closed ten times, leaves no picture or image alive',
    (t) async {
      t.view
        ..physicalSize = const Size(1000, 700)
        ..devicePixelRatio = 1;
      addTearDown(t.view.reset);
      GlassPrograms.folder = 'shaders';
      await t.runAsync(() => GlassPrograms.bring(GlassProgram.values));
      final host = GlobalKey<_HostState>();
      await t.pumpWidget(
        WidgetsApp(
          color: const Color(0xFF0088FF),
          pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
            settings: settings,
            pageBuilder: (context, _, _) => builder(context),
          ),
          // Nothing moves, so that each opening and closing takes a frame or two; each still captures the page.
          builder: (context, child) => RawMotionScope(
            mode: RawMotionMode.off,
            child: GlassHost(child: GlassScope(child: child!)),
          ),
          home: _Host(key: host),
        ),
      );
      await t.pumpAndSettle();

      Future<void> cycle(_Kind kind) async {
        switch (kind) {
          case _Kind.alert:
            await t.tap(find.text('Clear'));
          case _Kind.menu:
            await t.tap(find.text('Sort by'));
          default:
            host.currentState!.show(kind);
        }
        await t.pumpAndSettle();
        if (kind == _Kind.fullSheet) {
          await t.drag(find.text('A sheet'), const Offset(0, -700));
          await t.pumpAndSettle();
        }
        expect(
          find.text(switch (kind) {
            _Kind.inspector => 'Details',
            _Kind.confirmation => 'Remove the last place?',
            _Kind.alert => 'Clear the list?',
            _Kind.sheet || _Kind.fullSheet => 'A sheet',
            _Kind.popover => 'A popover',
            _Kind.menu => 'Date',
          }),
          findsOneWidget,
          reason: '$kind is open',
        );
        if (kind == _Kind.alert || kind == _Kind.menu) {
          await t.sendKeyEvent(LogicalKeyboardKey.escape);
        } else {
          host.currentState!.show(null);
        }
        await t.pumpAndSettle();
      }

      final restore = _count();
      addTearDown(restore);
      for (final kind in _Kind.values) {
        // The first time makes what is kept for good: programs, the glass's own pictures.
        await cycle(kind);
        final first = _live, captures = PageLayer.captures;
        for (var i = 0; i < 10; i++) {
          await cycle(kind);
        }
        expect(
          PageLayer.captures,
          greaterThan(captures),
          reason: '$kind captured the page',
        );
        expect(
          _live,
          first,
          reason:
              'pictures and images alive after ten times $kind as after one',
        );
      }
    },
  );
}

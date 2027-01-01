# App shell

A design system offers one app shell, on `RawAdaptiveShell.branches`, and paints all of its navigation through it at every
width: a bar along the bottom of a phone, a rail or a sidebar at the start of a wider window, or a header across the
top. The shell gives the destinations their keys (one tab stop, the arrows along them, F6 to the page), their
meaning to a screen reader (tabs in a tab bar, or the navigation menu) and their place; the design system paints each
destination and lays them out. A phone bar built outside the shell loses all three. Each destination keeps its own
stack of pages; a page pushed on one keeps the rail, sidebar or header beside it while the bar steps away
(`hideBarOnPush`, or keep the bar under it as Cupertino's tab scaffold does), and back pops it. Only a page route
counts: a popup over the page (a menu, a select's list, a date picker, a dialog, a sheet) leaves the bar and the
page's footer where they are. Toasts keep clear of the bar, and centre on the page beside a rail or a sidebar.
Navigation that floats over the page (a glass bar) takes `extendBody`: the page runs under the bar, header, rail or
sidebar, and its padding on that side is the navigation's extent, so a list scrolls under it with its ends clear.
A phone held sideways is wide enough for a rail and only 400 high: put the destinations in a scroll view, which the
arrow keys scroll too, and in a `RawNavigationSafeArea`, which keeps them clear of the notch.

```dart
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

class InkAppShell extends StatefulWidget {
  const InkAppShell({
    super.key,
    required this.destinations,
    required this.branches,
  });

  final List<RawNavigationDestination> destinations;

  /// Each destination's first page.
  final List<WidgetBuilder> branches;

  @override
  State<InkAppShell> createState() => _InkAppShellState();
}

class _InkAppShellState extends State<InkAppShell> {
  int _selected = 0;

  @override
  Widget build(BuildContext context) {
    return RawAdaptiveShell.branches(
      destinations: widget.destinations,
      branches: widget.branches,
      selectedIndex: _selected,
      onDestinationSelected: (index) => setState(() => _selected = index),
      // A bar under 600, a rail to 1024, a sidebar from there.
      modeForWidth: (width) =>
          RawNavigationMode.fromWidth(width, sidebar: 1024),
      destinationBuilder: (context, destination, details) {
        final selected = details.states.contains(WidgetState.selected);
        return Padding(
          padding: const EdgeInsets.all(12),
          child: Text(
            destination.label,
            style: TextStyle(
              color: selected
                  ? const Color(0xFF2563EB)
                  : const Color(0xFF334155),
            ),
          ),
        );
      },
      navigationBuilder: (context, details) => switch (details.mode) {
        RawNavigationMode.bar || RawNavigationMode.top => SafeArea(
          child: Row(
            children: [
              for (final destination in details.destinations)
                Expanded(child: destination),
            ],
          ),
        ),
        // On a phone held sideways it scrolls, clear of the notch.
        RawNavigationMode.rail ||
        RawNavigationMode.sidebar => RawNavigationSafeArea(
          child: SizedBox(
            width: details.mode == RawNavigationMode.rail ? 80 : 240,
            child: SafeArea(
              child: SingleChildScrollView(
                primary: false,
                child: Column(children: details.destinations),
              ),
            ),
          ),
        ),
      },
    );
  }
}
```

A destination carries its glyph as a widget, as Material's `NavigationDestination` does, and the shell never draws
it: the design system's `destinationBuilder` does, in an `IconTheme` of its own. An `Icon` from a font, a picture and a pen of
the design system's fit alike. A design system draws its glyphs by role through `RawGlyphs`: the roles parts share (`RawGlyph.search`)
and roles of its own (`RawGlyph('ink.notes')`), each in the `IconTheme`'s size and colour, so an app swaps a few with
`merge`. `RawNavigationDestination.data` carries anything else a destination needs (a badge's count).

```dart
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// Ink's glyphs, drawn with a pen: Ink ships no icon font. [notes] is a role
/// of Ink's own; the lens answers the shared [RawGlyph.search], so a part
/// that asks Ink's glyphs for search draws it too.
abstract final class InkGlyphs {
  static const notes = RawGlyph('ink.notes');

  static const glyphs = RawGlyphs({notes: _notes, RawGlyph.search: _lens});

  static Widget _notes(BuildContext context) => const InkPen(InkStroke.lines);
  static Widget _lens(BuildContext context) => const InkPen(InkStroke.lens);
}

const inkDestinations = [
  RawNavigationDestination(label: 'Notes', icon: InkGlyph(InkGlyphs.notes)),
  RawNavigationDestination(label: 'Search', icon: InkGlyph(RawGlyph.search)),
];

/// One of Ink's glyphs, by role, in the [IconTheme]'s size and colour.
class InkGlyph extends StatelessWidget {
  const InkGlyph(this.glyph, {super.key});

  final RawGlyph glyph;

  @override
  Widget build(BuildContext context) => InkGlyphs.glyphs.build(context, glyph);
}

/// What Ink's pen draws.
enum InkStroke { lines, lens }

/// A pen drawing in the [IconTheme]'s size and colour.
class InkPen extends StatelessWidget {
  const InkPen(this.stroke, {super.key});

  final InkStroke stroke;

  @override
  Widget build(BuildContext context) {
    final icon = IconTheme.of(context);
    final side = icon.size ?? 24;
    return CustomPaint(
      size: Size.square(side),
      painter: _PenPainter(
        stroke,
        icon.color ?? const Color(0xFF000000),
        side / 24,
      ),
    );
  }
}

class _PenPainter extends CustomPainter {
  _PenPainter(this.stroke, this.color, this.scale);

  final InkStroke stroke;
  final Color color;
  final double scale;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(scale);
    final pen = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    switch (stroke) {
      case InkStroke.lines: // Three ruled lines.
        for (final y in [7.0, 12.0, 17.0]) {
          canvas.drawLine(Offset(5, y), Offset(19, y), pen);
        }
      case InkStroke.lens: // A lens and its handle.
        canvas
          ..drawCircle(const Offset(10, 10), 5, pen)
          ..drawLine(const Offset(14, 14), const Offset(19, 19), pen);
    }
  }

  @override
  bool shouldRepaint(_PenPainter oldDelegate) =>
      oldDelegate.stroke != stroke ||
      oldDelegate.color != color ||
      oldDelegate.scale != scale;
}
```

A page pushes onto its own destination's stack with `Navigator.of(context).push`; a page pushed on the app's root
navigator (`Navigator.of(context, rootNavigator: true)`) covers the whole shell, as a full-screen editor does.

A change of destination switches at once, as Material's `NavigationBar` over an `IndexedStack` does. A design system whose
design moves between destinations gives `transitionBuilder` (and `transitionDuration`): it gets each branch's coming
in (`animation`) and going out (`secondaryAnimation`), as a page route's transition does. Both branches are painted
only while it runs, the one going out taking no pointer, focus or screen reader, and reduced motion switches at once.

Toasts come from one `RawToaster` above the app's navigator (in `WidgetsApp.builder`, `MaterialApp.builder`, or the
design system's host there), raised with `RawToaster.of(context).show(RawToast(...))` (or the design system's `show…Toast`) from
anywhere under it, a destination's page included. Being above every destination's navigator, a toast raised on one
destination stays through a switch to another. The shell keeps its bar, header and rail clear of toasts; a design system's
screen keeps its footer clear; an app's own footer wraps it, with its padding, in `RawToasterKeepClear`, and a key
floating on the page's padding takes `edge: RawKeepClearEdge.bottom`. A toast raised into a navigator's overlay
instead lives and dies with that navigator: it goes when its destination is switched away, and it does not know the
bars. While a modal route stands over the page (a dialog, a sheet, a menu that blocks: a route that is not opaque, on
the app's navigator or a destination's), the toasts step aside: they fade out, take no tap, focus or screen reader,
and their time waits, so the modal's question is the only one asked. They come back with the time they had left when
it closes, and one raised meanwhile waits for it; an Undo keeps its action however long the modal stays. A popover
that does not block, and a page pushed over the page, leave them as they are.

A sheet opened over the shell stands on the shell's bar only. A bottom sheet on the root navigator
(`RawBottomSheetRoute`) ends at the top of the bar and covers a page's footer, one kept clear for toasts on the bar
or one at the screen's foot on a pushed page with the bar gone; a side sheet (`RawSideSheetRoute`) runs down to it;
the bar keeps the bottom inset under them, and their barrier covers it, so a tap on the bar closes the sheet. A
keyboard taller than the bar lifts a bottom sheet over it; a key floating with `edge: RawKeepClearEdge.bottom` does
not. A sheet on a destination's own navigator stands above the bar already. A full-screen sheet (`RawSheetRoute`)
and a dialog cover the bar.

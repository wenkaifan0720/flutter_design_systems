import 'package:flutter/widgets.dart';

import 'sizes.dart';
import 'style.dart' show isGlass;
import 'tone.dart' show GlassWords;

/// The colour its child lies on, where the package knows it: a page's, a card's, a column's off glass. A part whose fill lets the ground
/// through on Apple's and is opaque here takes the colour Apple's has there. Not exported.
class Ground extends StatelessWidget {
  /// Says that [child] lies on [color], which may let the ground around it through; null leaves that as it is.
  const Ground({
    super.key,
    required Color? this.color,
    this.lays,
    required this.child,
  }) : _known = true,
       _glass = false;

  /// Says that nobody knows what [child] lies on, as on a page with a picture.
  const Ground.unknown({super.key, this.lays, required this.child})
    : color = null,
      _known = false,
      _glass = false;

  /// Says that [child] lies on glass, whose colour is what is behind it: a fill that lets the ground through on Apple's does so here too.
  const Ground.glass({super.key, required this.child})
    : color = null,
      lays = null,
      _known = false,
      _glass = true;

  final bool _known, _glass;

  /// What it lies on.
  final Color? color;

  /// On a page, the app's page colour, which a page that opens on it lays under itself (see [PageGround]); null anywhere else, as on a card, on
  /// a sheet's glass and on a column, which show through a page that opens on them.
  final Color? lays;

  /// What lies there.
  final Widget child;

  /// What the part at [context] lies on, opaque; null where that isn't known.
  static Color? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_GroundScope>()?.color;

  /// Whether the part at [context] lies on glass, or on a card there that lets it through.
  static bool isGlassAt(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_GroundScope>()?.glass ??
      false;

  /// See [lays].
  static Color? laysAt(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_GroundScope>()?.lays;

  @override
  Widget build(BuildContext context) {
    final around = _known ? of(context) : null;
    return _GroundScope(
      lays: lays,
      glass: _glass || _known && (color?.a ?? 0) < 1 && isGlassAt(context),
      color: switch (color) {
        null => around,
        final color when color.a >= 1 => color,
        final color => around == null ? null : Color.alphaBlend(color, around),
      },
      child: child,
    );
  }
}

/// Lays a page's colour under it, so that it covers the page before it as it comes in: [own], or the app's where it is null. A colour that isn't
/// opaque lays nothing, and neither does one of the app's in a pane of glass, on a card or in a column, where the page opens on what is there.
/// Not exported.
class PageGround extends StatelessWidget {
  /// Lays it under [child].
  const PageGround({super.key, required this.own, required this.child});

  /// The page's own colour.
  final Color? own;

  /// The page.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final app = GlassWords.of(context) == null ? Ground.laysAt(context) : null,
        color = own ?? app;
    return CustomPaint(
      painter: _PageColour(color != null && color.a >= 1 ? color : null),
      // In a layer of its own the page doesn't paint its ground again with what moves on it, and the glass on it needs no new picture of that.
      child: RepaintBoundary(
        child: Ground(color: own, lays: app, child: child),
      ),
    );
  }
}

class _PageColour extends CustomPainter {
  const _PageColour(this.color);

  final Color? color;

  @override
  void paint(Canvas canvas, Size size) {
    if (color case final color?) {
      canvas.drawRect(Offset.zero & size, Paint()..color = color);
    }
  }

  // A finger beside what is on the page finds nothing there, as without it.
  @override
  bool hitTest(Offset position) => false;

  @override
  bool shouldRepaint(_PageColour old) => old.color != color;
}

/// The colour of what holds content on a page with a Mac's sizes ([GlassDevice]), a list's card, a card and a board's: a light grey on a white
/// page, also where the app gives no [GlassHost.pageColor] and so has the white one, white on a page of another colour or with a picture, and
/// in the dark a step lighter than a window's grey. Null with the larger sizes, where each part has its own. Not exported.
Color? macCard(BuildContext context, double dark) => !macSizesAt(context)
    ? null
    : Color.lerp(
        (Ground.of(context) ?? Ground.laysAt(context)) ==
                const Color(0xFFFFFFFF)
            ? const Color(0xFFF7F7F7)
            : const Color(0xFFFFFFFF),
        const Color(0xFF252525),
        dark,
      );

/// [ink] for words, as it looks on what the part at [context] lies on, in a page from right to left: opaque, where the ground is known. Flutter
/// draws the letters of Arabic one by one, and a colour to see through is darker where two of them overlap, at every join; Apple's text has one
/// grey there. Not exported.
Color joinedInk(BuildContext context, Color ink) =>
    ink.a < 1 && Directionality.maybeOf(context) == TextDirection.rtl
    ? switch (Ground.of(context)) {
        final ground? => Color.alphaBlend(ink, ground),
        null => ink,
      }
    : ink;

/// Whether the page is known to be white. Not exported.
bool onWhitePage(BuildContext context) =>
    Ground.of(context) == const Color(0xFFFFFFFF);

/// Whether the page is known, light and not white, as a grouped list's grey is. Not exported.
bool onGreyPage(BuildContext context) => switch (Ground.of(context)) {
  final page? =>
    page != const Color(0xFFFFFFFF) && page.computeLuminance() > .5,
  null => false,
};

/// [Ground] of a sidebar or an inspector: off glass its grey under its cool tint (see GlassLaws.opaque), on glass unknown. Not exported.
class ColumnGround extends StatelessWidget {
  /// Says that [child] lies on a column of [brightness], the platform's when null.
  const ColumnGround({super.key, this.brightness, required this.child});

  /// Light or dark.
  final Brightness? brightness;

  /// What lies on it.
  final Widget child;

  @override
  Widget build(BuildContext context) => isGlass(context)
      ? Ground.glass(child: child)
      : Ground(
          color:
              (brightness ?? MediaQuery.platformBrightnessOf(context)) ==
                  Brightness.dark
              ? const Color(0xFF272B2F)
              : const Color(0xFFE4E9ED),
          child: child,
        );
}

class _GroundScope extends InheritedWidget {
  const _GroundScope({
    required this.color,
    required this.lays,
    required this.glass,
    required super.child,
  });

  final Color? color, lays;
  final bool glass;

  @override
  bool updateShouldNotify(_GroundScope old) =>
      old.color != color || old.lays != lays || old.glass != glass;
}

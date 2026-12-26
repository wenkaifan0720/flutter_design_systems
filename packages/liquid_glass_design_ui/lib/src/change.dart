import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'laws.dart';
import 'needs.dart';
import 'style.dart';

/// What can change about a pane of glass without moving it.
typedef GlassLook = ({
  GlassKind kind,
  bool dark,
  bool dense,
  bool contrast,
  Color? tint,
  GlassFade? fade,
  bool column,
  bool read,
  GlassOptics? optics,
  // How thin a layer of its style's material a large pane is, 0 for all other glass (see GlassPanel).
  double thin,
  // Whether it is glass; when not, a plain fill of the colours of glass with Reduce Transparency (see GlassSettings.glass).
  bool glass,
  // How tinted it is where a GlassSettings says so; null where it is as its page has it.
  double? amount,
});

/// The look of glass at [context]. It takes the page's [GlassStyle.optics] unless they are Apple's, or it has a [tint] of its own, or Reduce
/// Transparency or Increase Contrast is on, which draw glass as Apple's.
///
/// A large pane that words are read on, [panel] of the way or as [GlassPanel] says, is a thin layer of a style's material instead: as light
/// or dark as the page all over, with words in the page's ink. Apple's glass has no such pane.
GlassLook lookOf(
  BuildContext context,
  GlassKind kind,
  Brightness? brightness, [
  Color? tint,
  double? panel,
  GlassFade? fade,
]) {
  final needs = Needs.of(context),
      style = pageStyle(context),
      glass = isGlass(context);
  // A part that isn't glass has the colours of glass with Reduce Transparency. Apple's buttons without glass have faces of their own
  // (.bordered, and .borderedProminent in a colour), which aren't measured yet: until then a button has this one too.
  final dense = needs.dense || !glass,
      material = style.optics != GlassOptics.standard,
      // Glass with a colour of its own is Apple's glass in that colour: a style leaves it as it is.
      styled = !material || dense || needs.contrast || tint != null
          ? null
          : style.optics,
      thin = material ? panel ?? GlassPanel.of(context) : 0.0,
      dark =
          (brightness ?? MediaQuery.platformBrightnessOf(context)) ==
          Brightness.dark;
  return (
    kind: kind,
    dark: dark,
    dense: dense,
    contrast: needs.contrast,
    tint: tint,
    fade: fade,
    column:
        kind == GlassKind.regular &&
        context.dependOnInheritedWidgetOfExactType<ColumnGlass>() != null,
    read:
        kind == GlassKind.regular &&
        context.dependOnInheritedWidgetOfExactType<ReadGlass>() != null,
    optics: styled,
    thin: thin,
    glass: glass,
    amount: settingsAmount(context),
  );
}

/// Glass right under it is a large pane that words are read on: a sheet's, an alert's, a menu's, a popover's, a column's. In a style with a
/// material of its own such a pane is a thin layer of it, [thin] of the way: 1 for a sheet, an alert or a popover, .75 for a menu, which
/// keeps a quarter of the style's own light on its rim. It is as light or dark as the page all over, up to its rim, with its words in the
/// page's ink (see shaders/pane.glsl). What lies on the pane is no pane: its glass ends this for what it holds.
class GlassPanel extends InheritedWidget {
  /// Makes the glass right under [child] a pane, [thin] of the way.
  const GlassPanel({super.key, this.thin = 1, required super.child});

  /// How thin a layer of the material the pane is, from 0 (none: glass as any other) to 1.
  final double thin;

  /// How thin the glass at [context] is as a pane; 0 for none.
  static double of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<GlassPanel>()?.thin ?? 0;

  @override
  bool updateShouldNotify(GlassPanel oldWidget) => oldWidget.thin != thin;
}

/// Regular glass under it is a column's, along a side of the screen: a sidebar's or an inspector's. Apple's column follows the page under
/// it more closely than a bar's does, all the way to white, and its colours stand out more. Not exported: Apple has no such glass for apps.
class ColumnGlass extends InheritedWidget {
  /// Makes the regular glass in [child] a column's.
  const ColumnGlass({super.key, required super.child});

  @override
  bool updateShouldNotify(ColumnGlass oldWidget) => false;
}

/// Glass under it is on its way out of a bar's glass into its own look, [share] of the way: a sidebar of tabs growing out of its strip and
/// going back into it. At 0 it is the bar's glass as it lies at rest, [kind] and [tint] with a bar's frost, no column and no pane; the two
/// looks fade one into the other on the way, so that its colour takes no step where it leaves the bar or comes back to it. Not exported.
class GlassFromBar extends InheritedWidget {
  /// Puts the glass in [child] [share] of the way from the bar's look to its own.
  const GlassFromBar({
    super.key,
    required this.share,
    this.kind = GlassKind.regular,
    this.tint,
    required super.child,
  });

  /// How much of its own look the glass has, 0 to 1.
  final double share;

  /// The bar's kind of glass.
  final GlassKind kind;

  /// The bar's tint, if it has one.
  final Color? tint;

  /// The look of the bar that the glass at [context] comes out of, beside its own [look], and how much of its own it has; null where it comes
  /// out of none, or is all its own.
  static ({GlassLook look, double share})? of(
    BuildContext context,
    GlassLook look,
  ) {
    final from = context.dependOnInheritedWidgetOfExactType<GlassFromBar>();
    if (from == null || from.share >= 1) return null;
    final style = pageStyle(context),
        material = style.optics != GlassOptics.standard;
    return (
      look: (
        kind: from.kind,
        dark: look.dark,
        dense: look.dense,
        contrast: look.contrast,
        tint: from.tint,
        fade: null,
        column: false,
        read: false,
        optics: !material || look.dense || look.contrast || from.tint != null
            ? null
            : barOptics(style.optics),
        thin: 0.0,
        glass: look.glass,
        amount: look.amount,
      ),
      share: math.max(from.share, 0),
    );
  }

  @override
  bool updateShouldNotify(GlassFromBar old) =>
      old.share != share || old.kind != kind || old.tint != tint;
}

/// Regular glass under it is a desktop's menu, whose words are small. In the dark it never gets so light that white words on it are hard to
/// read, whatever the page is (ours: Apple's dark glass follows a white page or a bright photograph up to a middle grey), and it casts the
/// shadow of a Mac's menu. Not exported.
class ReadGlass extends InheritedWidget {
  /// Makes the regular glass in [child] a desktop menu's.
  const ReadGlass({super.key, required super.child});

  @override
  bool updateShouldNotify(ReadGlass oldWidget) => false;
}

/// Turns glass from one look into another.
class GlassChange extends ChangeNotifier {
  /// Starts with nothing to do.
  GlassChange(TickerProvider vsync) {
    _ticker = vsync.createTicker(_tick);
  }

  /// How long it takes, in seconds.
  static const duration = .49;

  /// How light and dark change over: the light one grows like time to the power of 1.62, and goes the same way back.
  static Curve curve({required bool dark}) =>
      dark ? const _Fade().flipped : const _Fade();

  late final Ticker _ticker;
  Duration _last = Duration.zero;
  GlassLook? _to;
  double _time = 0;

  /// What it looked like before; null when nothing changes.
  GlassLook? get before => _before;
  GlassLook? _before;

  /// How much of the new look there is, 0 to 1.
  double get share {
    final from = _before, to = _to;
    if (from == null || to == null) return 1;
    return (from.dark == to.dark ? Curves.easeInOut : curve(dark: to.dark))
        .transform(_time.clamp(0, 1));
  }

  /// Turns [from] into [to], at once if [still]. Halfway back, it goes back from there.
  void go(GlassLook from, GlassLook to, {bool still = false}) {
    if (still) return end();
    _time = _before == to ? 1 - _time : 0;
    _before = from;
    _to = to;
    if (_ticker.isActive) return;
    _last = Duration.zero;
    _ticker.start();
  }

  /// Is done at once.
  void end() {
    _ticker.stop();
    _before = null;
  }

  void _tick(Duration now) {
    _time += (now - _last).inMicroseconds / 1e6 / duration;
    _last = now;
    if (_time >= 1 || _before == _to) end();
    notifyListeners();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }
}

class _Fade extends Curve {
  const _Fade();

  @override
  double transformInternal(double t) => math.pow(t, 1.62).toDouble();
}

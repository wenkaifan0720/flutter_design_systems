import 'dart:ui' show DisplayFeature;

import 'package:flutter/widgets.dart';

import 'bar.dart' show glassScreenText;
import 'glass.dart' show GlassScope, pageAccent, sameGlassPage, withAccent;
import 'needs.dart' show NeedsScope;
import 'sizes.dart' show GlassDevice, GlassDeviceScope, macSizesAt;
import 'style.dart' show settingsAt;

// Where a menu, a popover, a sheet or an alert opens. An app that keeps its tab bar on all of its pages has them on a [Navigator] of their own
// under it, and that navigator's overlay lies under the bar too. As an iPhone's, what opens goes over the bar: into the overlay round everything.
//
// Nothing here is exported.

// The overlay round the page's own; null where that is the only one, or where the one round it lies on another page of glass, as round an app
// that is shown in a part of another one.
OverlayState? _outer(BuildContext context) {
  final own = Overlay.maybeOf(context);
  if (own == null) return null;
  final all = Overlay.maybeOf(own.context, rootOverlay: true);
  return all != null && sameGlassPage(context, all.context) ? all : null;
}

/// Whether what opens over the page at [context] goes in the outermost overlay, and not in that of the page's navigator. Under a route that has
/// come over the page on that navigator it goes back into its own, and so under the route.
bool goesOver(BuildContext context) =>
    _outer(context) != null &&
    ((ModalRoute.isCurrentOf(context) ?? true) || StaysOver._of(context));

/// Whether what has opened in [child] stays in the outermost overlay under a route too: a menu on its way back, as the page that one of its rows
/// has opened comes in.
class StaysOver extends InheritedWidget {
  /// Creates it.
  const StaysOver({super.key, required this.stays, required super.child});

  /// Whether it does.
  final bool stays;

  static bool _of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<StaysOver>()?.stays ?? false;

  @override
  bool updateShouldNotify(StaysOver old) => stays != old.stays;
}

/// The same, as an [OverlayPortal] takes it.
OverlayChildLocation placeOver(BuildContext context) => goesOver(context)
    ? OverlayChildLocation.rootOverlay
    : OverlayChildLocation.nearestOverlay;

/// The overlay in which it opens.
OverlayState overlayOver(BuildContext context) =>
    maybeOverlayOver(context) ?? Overlay.of(context);

/// The same; null where there is none.
OverlayState? maybeOverlayOver(BuildContext context) =>
    goesOver(context) ? _outer(context) : Overlay.maybeOf(context);

// The screen as that overlay has it, where it isn't the page's own: an app may have told its pages of the bar that lies over their foot.
MediaQueryData? _screen(BuildContext context) {
  final found = goesOver(context)
      ? _outer(context)!.context
            .getElementForInheritedWidgetOfExactType<MediaQuery>()
      : null;
  if (found == null) return null;
  context.dependOnInheritedElement(found);
  return (found.widget as MediaQuery).data;
}

/// The safe area of the overlay in which it opens.
EdgeInsets paddingOver(BuildContext context) =>
    _screen(context)?.padding ?? MediaQuery.paddingOf(context);

/// How much of that overlay's foot the system has for itself, a keyboard or none.
double footOver(BuildContext context) =>
    (_screen(context)?.viewPadding ?? MediaQuery.viewPaddingOf(context)).bottom;

/// What a keyboard takes of that overlay.
EdgeInsets insetsOver(BuildContext context) =>
    _screen(context)?.viewInsets ?? MediaQuery.viewInsetsOf(context);

/// How large that overlay's screen is.
Size sizeOver(BuildContext context) =>
    _screen(context)?.size ?? MediaQuery.sizeOf(context);

/// The folds across it.
List<DisplayFeature> foldsOver(BuildContext context) =>
    _screen(context)?.displayFeatures ?? MediaQuery.displayFeaturesOf(context);

/// What [MediaQuery] says to what lies in that overlay, or in one [part] of it: the page's, with the edges of the overlay's screen.
MediaQueryData screenOver(BuildContext context, {Rect? part}) {
  final here = MediaQuery.of(context), there = _screen(context);
  final screen = there == null
      ? here
      : here.copyWith(
          size: there.size,
          padding: there.padding,
          viewPadding: there.viewPadding,
          viewInsets: there.viewInsets,
          displayFeatures: there.displayFeatures,
        );
  return part == null ? screen : screen.removeDisplayFeatures(part);
}

/// What lies in that overlay, [builder]'s, with its screen round it. All else it has from the page that opened it.
class OverScreen extends StatelessWidget {
  /// Creates it.
  const OverScreen({super.key, required this.builder});

  /// Builds it.
  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context) {
    final child = Builder(builder: builder);
    return _outer(context) == null
        ? child
        : MediaQuery(data: screenOver(context), child: child);
  }
}

/// [child], which Flutter lays out in the page's own overlay, drawn over everything where it stands. It takes no finger.
class DrawnOver extends StatefulWidget {
  /// Creates it.
  const DrawnOver({super.key, required this.child});

  /// What is drawn.
  final Widget child;

  @override
  State<DrawnOver> createState() => _DrawnOverState();
}

class _DrawnOverState extends State<DrawnOver> {
  final _over = OverlayPortalController(debugLabel: 'DrawnOver')..show();

  @override
  Widget build(BuildContext context) => _outer(context) == null
      ? widget.child
      : OverlayPortal.overlayChildLayoutBuilder(
          controller: _over,
          overlayLocation: placeOver(context),
          overlayChildBuilder: (context, place) => IgnorePointer(
            child: Transform(
              transform: place.childPaintTransform,
              child: Align(
                alignment: Alignment.topLeft,
                child: SizedBox.fromSize(
                  size: place.childSize,
                  child: widget.child,
                ),
              ),
            ),
          ),
          child: Visibility.maintain(visible: false, child: widget.child),
        );
}

/// What a [GlassHost] gives the parts on it besides its ground, handed on to what opens from there on another page: [look] puts it round that.
class HostLook extends InheritedWidget {
  /// Creates it.
  const HostLook({super.key, required this.look, required super.child});

  /// The host's brightness, accent, style, tint amount, words and icons round something.
  final Widget Function(Widget child) look;

  // Those of the hosts round [context] that aren't round [over] too. An app's own host is round both: what opens has it there, and follows it
  // when it changes.
  static Widget Function(Widget child) _between(
    BuildContext context,
    BuildContext over,
  ) {
    InheritedElement? hostOf(BuildContext context) =>
        context.getElementForInheritedWidgetOfExactType<HostLook>();
    final all = hostOf(over), looks = <Widget Function(Widget child)>[];
    for (var host = hostOf(context); host != null && host != all;) {
      looks.add((host.widget as HostLook).look);
      InheritedElement? next;
      host.visitAncestorElements((above) {
        next = hostOf(above);
        return false;
      });
      host = next;
    }
    return (child) => looks.fold(child, (child, look) => look(child));
  }

  @override
  bool updateShouldNotify(HostLook old) => false;
}

/// Puts what stays in the overlay at [over] for a moment after it has closed at [context] in the look it had there.
Widget Function(Widget child) sameLook(
  BuildContext context,
  BuildContext over,
) {
  final themes = InheritedTheme.capture(from: context, to: over),
      settings = settingsAt(context),
      hosts = HostLook._between(context, over),
      screen = MediaQuery.of(context),
      way = Directionality.of(context),
      desktop = macSizesAt(context),
      accent = pageAccent(context),
      dense = GlassScope.reduceTransparencyOf(context);
  return (child) => MediaQuery(
    data: screen,
    child: Directionality(
      textDirection: way,
      child: hosts(
        withAccent(
          accent,
          NeedsScope(
            dense: dense,
            child: settings(
              themes.wrap(
                desktop
                    ? GlassDeviceScope(
                        device: GlassDevice.desktop,
                        child: child,
                      )
                    : GlassDeviceScope(
                        device: GlassDevice.mobile,
                        child: child,
                      ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// The device of the part at [context]; null where the page at [over] has the same one, for what opens there to follow the app's.
GlassDevice? deviceApart(BuildContext context, BuildContext over) {
  final device = GlassDevice.of(context);
  return device == GlassDevice.of(over) ? null : device;
}

/// The navigator for a dialog that [context] opens, and what puts the dialog in the look, the device, the reading direction and the size of text
/// of the page that opened it, where that has them from further in than the navigator; and in that of a [GlassHost] round a part of the page.
(NavigatorState, Widget Function(Widget dialog)) navigatorOver(
  BuildContext context,
) {
  final own = Navigator.of(context),
      all = goesOver(context)
          ? Navigator.of(context, rootNavigator: true)
          : own;
  if (all == own || !sameGlassPage(context, all.context)) {
    final device = deviceApart(context, own.context),
        hosts = HostLook._between(context, own.context);
    return (
      own,
      (dialog) => GlassDeviceScope(device: device, child: hosts(dialog)),
    );
  }
  final themes = InheritedTheme.capture(from: own.context, to: all.context),
      settings = settingsAt(context),
          // The page's navigator may be in a part with a device of its own, which [themes] has.
          device =
          deviceApart(context, all.context) ??
          deviceApart(context, own.context),
      way = Directionality.of(context),
      hosts = HostLook._between(context, all.context),
      light = MediaQuery.platformBrightnessOf(context),
      // Where the page has the app's, what opens follows the app as it turns dark.
      apart = light == MediaQuery.platformBrightnessOf(all.context)
          ? null
          : light,
      text = glassScreenText(context);
  return (
    all,
    (dialog) => themes.wrap(
      Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: text, platformBrightness: apart),
          child: Directionality(
            textDirection: way,
            child: settings(
              GlassDeviceScope(device: device, child: hosts(dialog)),
            ),
          ),
        ),
      ),
    ),
  );
}

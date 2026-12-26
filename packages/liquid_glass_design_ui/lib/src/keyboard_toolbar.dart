import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'bar.dart'
    show GlassBarPlace, GlassToolbar, KeyboardRowScope, glassBarHeight;
import 'keyboard_ride.dart';
import 'run.dart' show Moves;
import 'sizes.dart';

/// Buttons over the keyboard while a field in [child] is typed in, as SwiftUI's `ToolbarItemGroup(placement: .keyboard)` and UIKit's
/// input accessory view: [items] stand in a row of glass 48 points high on the keyboard's top, 16 from the sides, and ride with it, up from
/// the foot of the screen and down again. On a phone on its side the row is as low as a bar at the top, 44, and on an iPad too, there 20 from the
/// sides.
///
/// [items] are what a [GlassToolbar] takes: [GlassButtonGroup]s, words on glass and [GlassBarSpacer]s. The row is there while a field
/// inside [child] has the focus, from one field to the next; a field elsewhere has none. With a keyboard of keys attached, where no keyboard
/// comes up, the row stands at the foot of the screen over its safe area, as on iOS. With a Mac's sizes there is no row, as macOS puts these
/// buttons in the Touch Bar.
///
/// Meanwhile [child] has the row's room as part of the keyboard's, in [MediaQueryData.viewInsets]: a page that keeps clear of the keyboard
/// keeps clear of the row too.
///
/// Done is the app's own button, as on iOS:
///
/// ```dart
/// GlassKeyboardToolbar(
///   items: [
///     GlassButtonGroup(items: [bold, italic, list]),
///     const GlassBarSpacer(),
///     GlassButtonGroup(
///       items: [
///         GlassBarItem(
///           icon: const Icon(Symbols.keyboard_hide),
///           semanticLabel: 'Done',
///           onPressed: () => FocusManager.instance.primaryFocus?.unfocus(),
///         ),
///       ],
///     ),
///   ],
///   child: form,
/// )
/// ```
class GlassKeyboardToolbar extends StatefulWidget {
  /// Creates a row of buttons over the keyboard for the fields in [child].
  const GlassKeyboardToolbar({
    super.key,
    required this.items,
    required this.child,
    this.semanticLabel,
  });

  /// Its groups, words and spacers, in reading order.
  final List<Widget> items;

  /// What holds the fields: a form or a page.
  final Widget child;

  /// What a screen reader calls the row.
  final String? semanticLabel;

  @override
  State<GlassKeyboardToolbar> createState() => _GlassKeyboardToolbarState();
}

class _GlassKeyboardToolbarState extends State<GlassKeyboardToolbar>
    with SingleTickerProviderStateMixin {
  final _scope = FocusNode(
    debugLabel: 'GlassKeyboardToolbar',
    canRequestFocus: false,
    skipTraversal: true,
  );
  final _ride = KeyboardRide();
  late final Ticker _ticker = createTicker(_tick);
  Duration _last = Duration.zero;
  bool _typing = false, _other = false;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addListener(_focus);
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_focus);
    _ticker.dispose();
    _scope.dispose();
    super.dispose();
  }

  // Whether the focus is in a field inside the child, or in one elsewhere.
  void _focus() {
    final node = FocusManager.instance.primaryFocus;
    final field =
        node?.context?.findAncestorWidgetOfExactType<EditableText>() != null;
    final typing = field && _scope.hasFocus, other = field && !typing;
    if (typing != _typing || other != _other) {
      setState(() {
        _typing = typing;
        _other = other;
      });
    }
  }

  void _tick(Duration now) {
    final dt = (now - _last).inMicroseconds / 1e6;
    _last = now;
    _ride.step(dt.clamp(0, .1));
    if (_ride.still) _ticker.stop();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final child = Focus(
      focusNode: _scope,
      includeSemantics: false,
      child: widget.child,
    );
    final media = MediaQuery.of(context);
    // With a Mac's sizes none. The child keeps its place in the tree whether the row is there or not, so that its fields keep their state.
    if (GlassSizes.isDesktopOf(context)) {
      return Stack(
        children: [MediaQuery(data: media, child: child)],
      );
    }
    final keyboard = media.viewInsets.bottom,
        moves = Moves.of(context) != Moves.none,
            // A phone on its side.
            low =
            media.size.width > media.size.height &&
            media.size.shortestSide < 600,
        high = low ? GlassBarPlace.top.height : glassBarHeight(context);
    // It rides on the keyboard while it is there for a field inside, and down with it once the field lets go. A field elsewhere takes the
    // keyboard without it.
    if (_other) {
      _ride.follow(0, moves: false);
    } else {
      _ride.follow(_typing || _ride.x > 0 ? keyboard : 0, moves: moves);
    }
    if (!_ride.still && !_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    }
    final shown = _typing || _ride.x > 0;
    // On the keyboard; while a field is typed in never under the foot of the screen's safe area, where it stands with no keyboard (a keyboard
    // of keys attached). Going, it rides down with the keyboard and out.
    final under = _typing
            ? (_ride.x > media.padding.bottom ? _ride.x : media.padding.bottom)
            : _ride.x,
        room = under + high;
    return Stack(
      children: [
        MediaQuery(
          data: shown
              ? media.copyWith(
                  viewInsets: media.viewInsets.copyWith(
                    bottom: room > keyboard ? room : keyboard,
                  ),
                  padding: media.padding.copyWith(
                    bottom: (media.padding.bottom - room).clamp(
                      0,
                      double.infinity,
                    ),
                  ),
                )
              : media,
          child: child,
        ),
        if (shown)
          Positioned(
            left: 0,
            right: 0,
            bottom: under,
            child: MediaQuery.removePadding(
              context: context,
              removeBottom: true,
              // Part of the field typed in: a tap on the row keeps its keyboard, and the keys go from field to field past it, as an
              // iPad's keyboard of keys does. A screen reader still finds its buttons.
              child: TextFieldTapRegion(
                child: ExcludeFocus(
                  child: KeyboardRowScope(
                    low: low,
                    child: GlassToolbar(
                      semanticLabel: widget.semanticLabel,
                      children: widget.items,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

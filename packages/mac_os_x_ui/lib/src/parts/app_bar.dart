import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../paint/canvas.dart';
import '../paint/gel.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'bar_surface.dart';
import 'common.dart';
import 'icon.dart';
import 'icon_button.dart';
import 'menu.dart';

/// The bar at the top of a page that fills the screen, on a phone: with its title
/// in the middle, a back button and actions, and behind the status bar too.
///
/// A window on a desktop has a title bar of its own: see [MacOsXWindow].
///
/// ```dart
/// MacOsXAppBar(
///   title: const Text('Today'),
///   actions: [
///     MacOsXIconButton(
///       semanticLabel: 'New task',
///       onPressed: add,
///       child: const MacOsXIcon(MacOsXIcons.add),
///     ),
///   ],
/// )
/// ```
///
/// {@category Navigation}
class MacOsXAppBar extends StatelessWidget {
  /// A bar with [title].
  const MacOsXAppBar({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.actions = const [],
    this.automaticallyImplyLeading = true,
    this.style,
  });

  /// The title of the page.
  final Widget title;

  /// A note below the title, such as what somebody is doing.
  final Widget? subtitle;

  /// Something at the start, instead of the back button, such as a
  /// [MacOsXAppBarMenu].
  final Widget? leading;

  /// Buttons at the end, usually [MacOsXIconButton]s.
  final List<Widget> actions;

  /// Whether it has a back button when there is a page to go back to.
  final bool automaticallyImplyLeading;

  /// Its style, over [MacOsXThemeData.appBarStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor` and `textStyle`.
  final MacOsXStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = MacOsXTheme.of(context);
    final c = theme.colors;
    final touched = MacOsXTheme.isTouched(context);
    final look = RawStyleOf([style, theme.appBarStyle], const {});
    final words = theme.textTheme.title.merge(look.textStyle);
    final note = theme.textTheme.caption;
    final under = subtitle;
    final back =
        leading ??
        (automaticallyImplyLeading && (ModalRoute.canPopOf(context) ?? false)
            ? MacOsXIconButton(
                semanticLabel: RawWidgetsLocalizations.of(context)
                    .backButtonTooltip,
                onPressed: () => Navigator.maybePop(context),
                child: const MacOsXIcon(MacOsXIcons.back),
              )
            : null);
    final name = Semantics(
      container: true,
      header: true,
      child: macOsXLabel(
        title,
        style: words.copyWith(shadows: macOsXCut(c)),
        color: look.foregroundColor ?? c.text,
        textAlign: TextAlign.center,
      ),
    );
    return MacOsXBarSurface(
      isTop: true,
      color: look.backgroundColor,
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: math.max(
            touched ? 44 : 32,
            macOsXLineOf(context, words) +
                (under == null ? 0 : macOsXLineOf(context, note)) +
                6,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: NavigationToolbar(
              middleSpacing: 8,
              leading: back == null
                  ? null
                  : Center(widthFactor: 1, child: back),
              middle: under == null
                  ? name
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        name,
                        macOsXLabel(
                          under,
                          style: note,
                          color: c.secondaryText,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
              trailing: actions.isEmpty
                  ? null
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: touched ? 2 : 6,
                      children: actions,
                    ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('actions', actions.length))
      ..add(
        FlagProperty(
          'automaticallyImplyLeading',
          value: automaticallyImplyLeading,
          ifFalse: 'no back button',
        ),
      )
      ..add(
        DiagnosticsProperty<MacOsXStyle>('style', style, defaultValue: null),
      );
  }
}

/// The picture of an app at the start of its [MacOsXAppBar], which opens a menu
/// with everything that has no place of its own on a phone.
///
/// ```dart
/// MacOsXAppBar(
///   leading: MacOsXAppBarMenu(
///     icon: const MacOsXIcon(MacOsXIcons.clock),
///     semanticLabel: 'Menu',
///     entries: [
///       MacOsXMenuEntry(label: 'People', onPressed: openPeople),
///       MacOsXMenuEntry(label: 'Settings…', onPressed: openSettings),
///     ],
///   ),
///   title: const Text('Today'),
/// )
/// ```
///
/// {@category Navigation}
class MacOsXAppBarMenu extends StatelessWidget {
  /// A menu with [entries] below [icon].
  const MacOsXAppBarMenu({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.entries,
  });

  /// The picture.
  final Widget icon;

  /// The name for a screen reader.
  final String semanticLabel;

  /// The rows of the menu, in order.
  final List<MacOsXMenuEntry> entries;

  static const List<Color> _blue = [Color(0xFF4A86D8), Color(0xFF2B61B9)];

  @override
  Widget build(BuildContext context) {
    final focus = MacOsXTheme.of(context).colors.focus;
    final touched = MacOsXTheme.isTouched(context);
    return MacOsXMenu(
      entries: entries,
      semanticLabel: semanticLabel,
      builder: (context, anchor) => RawButton(
        onPressed: anchor.toggle,
        semanticLabel: semanticLabel,
        excludeSemantics: true,
        mouseCursor: SystemMouseCursors.basic,
        builder: (context, states, _) => MacOsXPaint(
          minSize: touched ? const Size(40, 44) : const Size(30, 32),
          painter: (canvas) {
            final Size(:width, :height) = canvas.size;
            if (anchor.isOpen) {
              canvas.blend(
                0,
                5,
                width,
                height - 5,
                _blue,
                corners: const BorderRadius.vertical(top: Radius.circular(5)),
              );
            }
            if (states.contains(WidgetState.focused)) {
              canvas.ring(
                3,
                5,
                width - 6,
                height - 10,
                MacOsXRing(focus, radius: 5),
              );
            }
          },
          child: MacOsXMiddle(
            child: SizedBox.square(
              dimension: touched ? 26 : 20,
              child: FittedBox(child: icon),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(IntProperty('entries', entries.length));
  }
}

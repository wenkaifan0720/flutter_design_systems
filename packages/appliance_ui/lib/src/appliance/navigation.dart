/// Navigation: [ApplianceAppBar], [ApplianceNavigationBar] for a phone,
/// [ApplianceNavigationRail] for a tablet, [ApplianceSideNavigation] for a
/// desktop, [ApplianceScaffold], which picks one of them by the width, and
/// [ApplianceScreen] for a page.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'actions.dart';
import 'button.dart';
import 'material.dart';
import 'shared/slot.dart';
import 'shared/window.dart';
import 'theme.dart';

Color _none(Color c) => c.withValues(alpha: 0);

/// The largest width of a page's content.
const double _pageWidth = 1200;

/// A bar at the top of a page, with a [title], a back button when [onBack] is
/// given and buttons at its end. It is 56 high, with the status bar above.
///
/// ```dart
/// ApplianceAppBar(title: const Text('Basket'), onBack: () => Navigator.pop(context), actions: [ApplianceIconButton(icon: const Icon(LucideIcons.search), semanticLabel: 'Search', onPressed: () {})])
/// ```
class ApplianceAppBar extends StatelessWidget {
  /// A bar at the top of a page.
  const ApplianceAppBar({
    super.key,
    this.title,
    this.onBack,
    this.leading,
    this.actions = const [],
    this.bottom,
    this.style,
  });

  /// The title: a [Text] or any widget, as a logo or a search field.
  final Widget? title;

  /// Called by the back button; null shows no back button.
  final VoidCallback? onBack;

  /// A widget at the start in place of the back button.
  final Widget? leading;

  /// The buttons at the end, as [ApplianceIconButton]s.
  final List<Widget> actions;

  /// A widget below the title, as a search field or a segmented button.
  final Widget? bottom;

  /// Its style, over [ApplianceThemeData.appBarStyle]; `foregroundColor` and
  /// `textStyle` are for the title.
  ///
  /// Doesn't use `sideColor`, `shape`, `borderRadius`, `corners`, `depth` and
  /// `shadows`.
  final ApplianceStyle? style;

  /// The height of the row with the title.
  static const double height = 56;

  // The bar's keys: 40 square, the way back's size, so a key the app puts
  // at the bar's end stands as the one at its start does.
  static const RawStyle _barKey = RawStyle(
    minimumSize: WidgetStatePropertyAll(Size.square(40)),
  );

  /// The back button, for a bar of your own.
  ///
  /// ```dart
  /// ApplianceAppBar.backKey(context, () => Navigator.pop(context))
  /// ```
  static Widget backKey(BuildContext context, VoidCallback onBack) =>
      ApplianceIconButton(
        icon: ApplianceTheme.of(context).glyphs.build(context, RawGlyph.back),
        semanticLabel: RawWidgetsLocalizations.of(context).backButtonTooltip,
        onPressed: onBack,
        style: _barKey,
      );

  /// The close button of a sheet, for a bar of your own.
  ///
  /// ```dart
  /// ApplianceAppBar.closeKey(context, () => Navigator.pop(context))
  /// ```
  static Widget closeKey(BuildContext context, VoidCallback onClose) =>
      ApplianceIconButton(
        icon: ApplianceTheme.of(context).glyphs.build(context, RawGlyph.close),
        semanticLabel: RawWidgetsLocalizations.of(context).closeButtonLabel,
        onPressed: onClose,
        style: _barKey,
      );

  /// The button that leaves the page, by [RawRoutePresentation]: a back button
  /// on a page, a close button on a sheet and none on the first page of a
  /// destination. [key] is for the button.
  ///
  /// ```dart
  /// ApplianceAppBar(title: const Text('Order'), leading: ApplianceAppBar.autoLeading(context, key: const ValueKey('back')))
  /// ```
  static Widget? autoLeading(BuildContext context, {Key? key}) {
    final presentation = RawRoutePresentation.of(context);
    if (presentation == RawRoutePresentation.root) return null;
    void leave() => Navigator.of(context).maybePop();
    return KeyedSubtree(
      key: key,
      child: presentation == RawRoutePresentation.sheet
          ? closeKey(context, leave)
          : backKey(context, leave),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final layered = RawStyleOf([style, theme.appBarStyle], const {});
    final media = MediaQuery.of(context);
    final margin = ApplianceSpacing.pageMargin(media.size.width);
    final start = onBack != null ? backKey(context, onBack!) : leading;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: ApplianceHousing(
        seam: AxisDirection.down,
        color: layered.backgroundColor,
        child: Padding(
          padding:
              layered.padding(Directionality.of(context)) ??
              EdgeInsets.fromLTRB(
                margin,
                media.padding.top,
                margin,
                ApplianceTheme.of(context).moulding.seamWidth,
              ),
          // On an ApplianceScreen's measure: the title starts where the
          // body does, the actions end where it ends.
          child: _onMeasure(
            context,
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: layered.sizeOf(const Size(0, height)).height,
                  child: Row(
                    children: [
                      if (start != null) ...[
                        start,
                        const SizedBox(width: ApplianceSpacing.medium),
                      ],
                      Expanded(
                        child: switch (title) {
                          null => const SizedBox(),
                          final title => Semantics(
                            header: true,
                            child: applianceSlot(
                              title,
                              layered.text(
                                theme.textTheme.heading.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: layered.foregroundColor,
                                ),
                              ),
                              (words, style) => RawCapCenter(
                                capHeightFactor: theme.capHeightFactor,
                                child: Text(
                                  words,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: style,
                                ),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        },
                      ),
                      if (actions.isNotEmpty)
                        // An icon key at the end stands as the way back
                        // does, unless the app's theme sizes its icon keys.
                        ApplianceTheme(
                          data: theme.copyWith(
                            iconButtonStyle:
                                (theme.iconButtonStyle ?? const RawStyle())
                                    .merge(_barKey),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              for (final (i, action) in actions.indexed) ...[
                                if (i > 0)
                                  const SizedBox(width: ApplianceSpacing.small),
                                action,
                              ],
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                if (bottom != null)
                  Padding(
                    padding: const EdgeInsets.only(
                      bottom: ApplianceSpacing.medium,
                    ),
                    child: bottom,
                  ),
              ],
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
      ..add(DiagnosticsProperty<Widget>('title', title, defaultValue: null))
      ..add(FlagProperty('back', value: onBack != null, ifTrue: 'back'))
      ..add(IntProperty('actions', actions.length));
  }
}

/// A destination of the app's navigation.
@immutable
class ApplianceDestination {
  /// A destination with [label] and [icon].
  const ApplianceDestination({
    required this.icon,
    this.selectedIcon,
    required this.label,
    this.badge,
    this.key,
  });

  /// The icon.
  final Widget icon;

  /// The icon when it is selected; null uses [icon].
  final Widget? selectedIcon;

  /// The label: a [Text] or any widget.
  final Widget label;

  /// A small text beside it, as a number of new things; null for none.
  final String? badge;

  /// The key of its button, as for a test.
  final Key? key;
}

void _ignore(int _) {}

/// The label as text, for a screen reader and to measure the width.
String _named(ApplianceDestination d) => applianceTextOf(d.label) ?? '';

// ui_core's destination icon, which Appliance's key never draws: the key
// draws the destination's own glyph.
const Widget _drawnByTheKey = SizedBox.shrink();

/// The surface of a button in the navigation, which stays down when it is
/// selected.
ApplianceSurfaceDecoration _navFace(
  ApplianceThemeData theme,
  Set<WidgetState> states,
  bool current,
  double radius,
) {
  final c = theme.colors;
  final down = current || states.contains(WidgetState.pressed);
  return (down
          ? ApplianceSurfaceDecoration.keyDown(c, radius: radius)
          : ApplianceSurfaceDecoration.key(c, radius: radius))
      .copyWith(
        foreground: current ? c.text : c.textMuted,
        focus: states.contains(WidgetState.focused) ? c.focus : _none(c.focus),
      );
}

/// A small display with a number, as beside a label.
class ApplianceBadge extends StatelessWidget {
  /// A badge with [text].
  const ApplianceBadge(this.text, {super.key, this.style});

  /// The number: a [Text] or any widget.
  final Widget text;

  /// Its style, over [ApplianceThemeData.tagStyle].
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) {
    final look = RawStyleOf([
      style,
      ApplianceTheme.of(context).tagStyle,
    ], const {});
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    return look.constrain(
      ApplianceSurface(
        decoration: applianceWindowDecoration(
          theme,
          look.on(
            ApplianceSurfaceDecoration.well(
              c,
              fill: look.backgroundColor ?? c.display,
              // Two thirds of a key's, and 5 at the most.
              radius: math.min(5, theme.radiusKey * 2 / 3),
            ),
          ),
        ),
        child: applianceWindowFigures(
          theme,
          Padding(
            padding:
                look.padding(Directionality.of(context)) ??
                const EdgeInsets.symmetric(
                  horizontal: ApplianceMetrics.windowInset,
                ),
            child: applianceSlot(
              text,
              look.text(
                theme.textTheme.figure.copyWith(
                  fontSize: 12,
                  height: 16 / 12,
                  color: look.foregroundColor ?? c.onDisplay,
                ),
              ),
              (words, style) => Text(words, style: style),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<Widget>('text', text));
  }
}

// A destination's icon with its count (if any) riding on its top end
// corner, said to a screen reader by the key's own name.
class _BadgedIcon extends StatelessWidget {
  const _BadgedIcon({
    required this.icon,
    required this.size,
    required this.color,
    this.badge,
  });

  /// The icon of the destination.
  final Widget icon;

  /// The size of the icon.
  final double size;

  /// The colour of the icon.
  final Color color;

  /// The number at its corner; null for none.
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final glyph = IconTheme.merge(
      data: IconThemeData(size: size, color: color),
      child: SizedBox.square(
        dimension: size,
        child: Center(child: icon),
      ),
    );
    final count = badge;
    if (count == null) return glyph;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        glyph,
        PositionedDirectional(
          top: -ApplianceSpacing.tight,
          start: size - ApplianceSpacing.tight,
          child: ExcludeSemantics(child: ApplianceBadge(Text(count))),
        ),
      ],
    );
  }
}

/// A navigation bar at the bottom, for a phone: a button with an icon and a
/// label for each destination. The selected one stays down, with its light on.
///
/// ```dart
/// ApplianceNavigationBar(destinations: const [ApplianceDestination(icon: Icon(LucideIcons.house), label: Text('Home')), ApplianceDestination(icon: Icon(LucideIcons.shoppingBasket), label: Text('Basket'))], selectedIndex: index, onSelected: (i) => setState(() => index = i))
/// ```
class ApplianceNavigationBar extends StatelessWidget {
  /// A bar with [destinations].
  const ApplianceNavigationBar({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
    this.trailing,
    this.style,
  }) : _keys = null,
       _group = null;

  // The strip of ApplianceScaffold's shell, round the keys ui_core built.
  const ApplianceNavigationBar._shell({
    required List<Widget> this._keys,
    required this.destinations,
    required Widget Function(Widget keys) this._group,
    this.trailing,
  }) : selectedIndex = 0,
       onSelected = _ignore,
       style = null;

  final List<Widget>? _keys;

  final Widget Function(Widget keys)? _group;

  /// The destinations, in order.
  final List<ApplianceDestination> destinations;

  /// The index of the selected destination.
  final int selectedIndex;

  /// Called with the index of the destination the user pressed.
  final ValueChanged<int> onSelected;

  /// A widget at the end, after the destinations, as a button for the main
  /// action.
  final Widget? trailing;

  /// Its style, over [ApplianceThemeData.navigationStyle].
  ///
  /// Doesn't use `padding`. Also uses `iconSize` and `tapTargetSize`.
  final ApplianceStyle? style;

  /// The height of a button.
  static const double keyHeight = 52;

  @override
  Widget build(BuildContext context) {
    final layers = [style, ApplianceTheme.of(context).navigationStyle];
    final keys = _keys;
    if (keys != null) {
      return _barFrame(
        context,
        keys,
        minWidth: _navigationKeyWidth(context, destinations, layers),
        trailing: trailing,
        group: _group,
      );
    }
    return _barFrame(
      context,
      [
        for (final (i, d) in destinations.indexed)
          RawNavigationItem(
            index: i,
            child: _NavKey(
              destination: d,
              current: i == selectedIndex,
              onPressed: () => onSelected(i),
              layers: layers,
              builder: (context, face, layered) =>
                  _stackedKey(context, d, i == selectedIndex, face, layered),
            ),
          ),
      ],
      minWidth: _navigationKeyWidth(context, destinations, layers),
      trailing: trailing,
      group: (keys) => RawNavigationGroup(
        mode: RawNavigationMode.bar,
        selectedIndex: selectedIndex,
        count: destinations.length,
        child: keys,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('destinations', destinations.length))
      ..add(IntProperty('selectedIndex', selectedIndex));
  }
}

/// The app's main action as a button: with its label in the side navigation,
/// and only with its icon elsewhere.
class _ActKey extends StatelessWidget {
  const _ActKey({required this.action, this.wide = false});

  final ApplianceShellAction action;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final label = action.label;
    final words = applianceTextOf(label);
    void press() => action.onPressed(context);
    if (wide && label != null && words != '') {
      final icon = action.icon;
      return KeyedSubtree(
        key: action.key,
        child: action.accent
            ? ApplianceButton.filled(icon: icon, onPressed: press, child: label)
            : ApplianceButton(icon: icon, onPressed: press, child: label),
      );
    }
    final theme = ApplianceTheme.of(context);
    return KeyedSubtree(
      key: action.key,
      child: RawButton(
        onPressed: press,
        semanticLabel: words,
        excludeSemantics: true,
        builder: (context, states, _) {
          final face = applianceKeyDecoration(
            theme.colors,
            filled: action.accent,
            down: states.contains(WidgetState.pressed),
            focused: states.contains(WidgetState.focused),
            radius: theme.radiusKey,
          );
          return RawTapTargetPadding(
            child: SizedBox(
              width: 64,
              height: ApplianceNavigationBar.keyHeight,
              child: AnimatedApplianceSurface(
                decoration: face,
                child: Center(
                  child: IconTheme.merge(
                    data: IconThemeData(size: 22, color: face.foreground),
                    child: action.icon,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

typedef _KeyContent = Widget Function(
  BuildContext context,
  ApplianceSurfaceDecoration decoration,
  RawStyleOf layered,
);

class _NavKey extends StatelessWidget {
  const _NavKey({
    required this.destination,
    required this.current,
    required this.onPressed,
    required this.layers,
    required this.builder,
  });

  final ApplianceDestination destination;
  final bool current;
  final VoidCallback onPressed;
  final List<ApplianceStyle?> layers;
  final _KeyContent builder;

  @override
  Widget build(BuildContext context) {
    final badge = destination.badge;
    return KeyedSubtree(
      key: destination.key,
      child: RawButton(
        onPressed: onPressed,
        selected: current,
        semanticSelected: current,
        semanticLabel: badge == null
            ? _named(destination)
            : '${_named(destination)}, $badge',
        excludeSemantics: true,
        builder: (context, states, _) =>
            _navKeyPaint(context, states, current, layers, builder),
      ),
    );
  }
}

/// A button of the navigation in [states], round [content].
Widget _navKeyPaint(
  BuildContext context,
  Set<WidgetState> states,
  bool current,
  List<ApplianceStyle?> layers,
  _KeyContent content,
) {
  final theme = ApplianceTheme.of(context);
  final layered = RawStyleOf(layers, {
    ...states,
    if (current) WidgetState.selected,
  });
  final face = layered.on(
    _navFace(theme, states, current, theme.radiusKey),
    colors: theme.colors,
  );
  return applianceTapTarget(
    context,
    layered,
    child: AnimatedApplianceSurface(
      decoration: face,
      child: content(context, face, layered),
    ),
  );
}

TextStyle _navLabel(BuildContext context, RawStyleOf style) => style.text(
  ApplianceTheme.of(context).textTheme.secondary
      .copyWith(fontSize: 12, height: 16 / 12, fontWeight: FontWeight.w500),
);

double _navigationKeyWidth(
  BuildContext context,
  List<ApplianceDestination> destinations,
  List<ApplianceStyle?> layers,
) {
  var width = 48.0;
  for (final states in [
    <WidgetState>{},
    {WidgetState.selected},
  ]) {
    final label = _navLabel(context, RawStyleOf(layers, states));
    // Measured as the keys set their names: at most 1.3x.
    final scaler = MediaQuery.textScalerOf(context)
        .clamp(maxScaleFactor: _navigationTextScale);
    for (final d in destinations) {
      final painter = TextPainter(
        text: TextSpan(text: _named(d), style: label),
        textDirection: Directionality.of(context),
        textScaler: scaler,
      )..layout();
      width = math.max(width, painter.width.ceilToDouble() + 8);
      painter.dispose();
    }
  }
  return width;
}

/// A button of a bar or a rail: the icon above the label, with the light in the
/// corner.
Widget _stackedKey(
  BuildContext context,
  ApplianceDestination d,
  bool current,
  ApplianceSurfaceDecoration decoration,
  RawStyleOf layered, {
  bool rail = false,
}) {
  final name = applianceSlot(
    d.label,
    _navLabel(context, layered).copyWith(color: decoration.foreground),
    (words, style) => Text(words, textAlign: TextAlign.center, style: style),
  );
  // A key's name and badge grow with the text up to 1.3x, as Material's
  // navigation bar labels do, so the name keeps its words whole and the
  // badge stays on its glyph.
  return MediaQuery.withClampedTextScaling(
    maxScaleFactor: _navigationTextScale,
    child: _stackedFace(
      context,
      d,
      current,
      decoration,
      layered,
      name,
      rail: rail,
    ),
  );
}

/// How much the text in a bar or a rail grows with the user's text size at
/// most.
const double _navigationTextScale = 1.3;

Widget _stackedFace(
  BuildContext context,
  ApplianceDestination d,
  bool current,
  ApplianceSurfaceDecoration decoration,
  RawStyleOf layered,
  Widget name, {
  required bool rail,
}) {
  return ConstrainedBox(
    constraints: layered.boxOf(
      BoxConstraints(minHeight: rail ? 60 : ApplianceNavigationBar.keyHeight),
    ),
    child: Stack(
      alignment: Alignment.center,
      children: [
        Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _BadgedIcon(
                icon: current ? d.selectedIcon ?? d.icon : d.icon,
                size: layered.iconSize ?? 20,
                color: decoration.foreground,
                badge: d.badge,
              ),
              const SizedBox(height: ApplianceSpacing.tight),
              if (rail)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: ApplianceSpacing.tight,
                  ),
                  child: name,
                )
              else
                name,
            ],
          ),
        ),
        _cornerLamp(context, current, layered.iconSize ?? 20),
      ],
    ),
  );
}

/// The light of a button of a bar or a rail, in the top corner at the start. A
/// long one becomes smaller, so that it doesn't touch the icon.
Widget _cornerLamp(BuildContext context, bool current, double glyph) {
  final size = ApplianceTheme.of(context).lamp.size - 1;
  final form = ApplianceTheme.of(context).lamp.form;
  final box = applianceLampBox(form, size);
  if (box.width <= box.height) {
    return PositionedDirectional(
      top: ApplianceMetrics.lampInset,
      start: ApplianceMetrics.lampInset,
      child: ApplianceLamp(lit: current, size: size),
    );
  }
  // The glyph is centred: the room before it is as wide as the room after.
  return PositionedDirectional(
    top: ApplianceMetrics.lampInset,
    start: 0,
    end: 0,
    height: size,
    child: Row(
      children: [
        const SizedBox(width: ApplianceMetrics.lampInset),
        Expanded(
          child: LayoutBuilder(
            builder: (context, room) => Align(
              alignment: AlignmentDirectional.centerStart,
              child: ApplianceLamp(
                lit: current,
                size: applianceLampFit(form, size, room.maxWidth),
              ),
            ),
          ),
        ),
        SizedBox(width: glyph + 2 * ApplianceSpacing.tight),
        const Expanded(child: SizedBox()),
        const SizedBox(width: ApplianceMetrics.lampInset),
      ],
    ),
  );
}

/// A button of the side navigation: light, icon, label and badge in a row.
Widget _rowKey(
  BuildContext context,
  ApplianceDestination d,
  bool current,
  ApplianceSurfaceDecoration decoration,
  RawStyleOf layered,
) {
  final theme = ApplianceTheme.of(context);
  return SizedBox(
    height: layered.sizeOf(const Size(0, 44)).height,
    child: Padding(
      padding:
          layered.padding(Directionality.of(context)) ??
          const EdgeInsets.symmetric(horizontal: ApplianceSpacing.medium),
      child: Row(
        children: [
          ApplianceLamp(lit: current),
          const SizedBox(width: ApplianceSpacing.medium),
          IconTheme.merge(
            data: IconThemeData(
              size: layered.iconSize ?? 18,
              color: decoration.foreground,
            ),
            child: current ? d.selectedIcon ?? d.icon : d.icon,
          ),
          const SizedBox(width: ApplianceSpacing.medium),
          Expanded(
            child: applianceSlot(
              d.label,
              layered.text(
                theme.textTheme.body.copyWith(
                  fontSize: 15,
                  fontWeight: current ? FontWeight.w600 : FontWeight.w500,
                  color: decoration.foreground,
                ),
              ),
              (words, style) => RawCapCenter(
                capHeightFactor: theme.capHeightFactor,
                child: Text(
                  words,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: style,
                ),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (d.badge != null)
            ExcludeSemantics(child: ApplianceBadge(Text(d.badge!))),
        ],
      ),
    ),
  );
}

/// The bar for a phone with [keys], and [trailing] at its end.
Widget _barFrame(
  BuildContext context,
  List<Widget> keys, {
  required double minWidth,
  Widget? trailing,
  Widget Function(Widget keys)? group,
}) {
  final bottom = MediaQuery.paddingOf(context).bottom;
  return Semantics(
    container: true,
    explicitChildNodes: true,
    child: ApplianceHousing(
      seam: AxisDirection.up,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          ApplianceSpacing.small,
          ApplianceSpacing.small + 2,
          ApplianceSpacing.small,
          ApplianceSpacing.small + bottom,
        ),
        child: Row(
          children: [
            if (keys.isNotEmpty)
              Expanded(
                child: LayoutBuilder(
                  builder: (context, box) {
                    const gap = ApplianceSpacing.small;
                    final count = ((box.maxWidth + gap) / (minWidth + gap))
                        .floor()
                        .clamp(1, keys.length);
                    final width = math.max(
                      0.0,
                      (box.maxWidth - gap * (count - 1)) / count,
                    );
                    final strip = Wrap(
                      spacing: gap,
                      runSpacing: gap,
                      children: [
                        for (final key in keys)
                          SizedBox(width: width, child: key),
                      ],
                    );
                    // The tab bar round the places alone: the act beside them
                    // is a button of its own.
                    return group?.call(strip) ?? strip;
                  },
                ),
              ),
            if (trailing != null) ...[
              const SizedBox(width: ApplianceSpacing.small),
              trailing,
            ],
          ],
        ),
      ),
    ),
  );
}

/// The rail for a tablet with [keys], and [leading] at its top.
Widget _railFrame(
  BuildContext context,
  List<Widget> keys, {
  required double keyWidth,
  Widget? leading,
}) {
  final media = MediaQuery.of(context);
  final availableWidth = math.max(
    ApplianceNavigationRail.width,
    media.size.width / 3,
  );
  final railWidth = (keyWidth + 2 * ApplianceSpacing.medium + 2).clamp(
    ApplianceNavigationRail.width,
    availableWidth,
  );
  return Semantics(
    container: true,
    explicitChildNodes: true,
    child: SizedBox(
      width: railWidth + RawNavigationSafeArea.widthOf(context),
      child: ApplianceHousing(
        seam: AxisDirection.right,
        child: RawNavigationSafeArea(
          child: Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              ApplianceSpacing.medium,
              media.padding.top + ApplianceSpacing.medium,
              ApplianceSpacing.medium + 2,
              ApplianceSpacing.medium,
            ),
            child: SingleChildScrollView(
              primary: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (leading != null) ...[
                    Center(child: leading),
                    const SizedBox(height: ApplianceSpacing.large),
                  ],
                  for (final (i, k) in keys.indexed) ...[
                    if (i > 0) const SizedBox(height: ApplianceSpacing.small),
                    k,
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// The side navigation for a desktop with [keys], [header] at the top, [legend]
/// above them and [footer] at the bottom.
Widget _sideFrame(
  BuildContext context,
  List<Widget> keys, {
  Widget? header,
  Widget? act,
  Widget? footer,
  String? legend,
}) {
  final theme = ApplianceTheme.of(context);
  final media = MediaQuery.of(context);
  return Semantics(
    container: true,
    explicitChildNodes: true,
    child: SizedBox(
      width:
          ApplianceSideNavigation.width +
          RawNavigationSafeArea.widthOf(context),
      child: ApplianceHousing(
        seam: AxisDirection.right,
        // In a low window the keys scroll between the header and the footer.
        child: RawNavigationSafeArea(
          child: PrimaryScrollController.none(
            child: RawScrollingBody(
              expand: true,
              minChildHeight: 96,
              padding: EdgeInsetsDirectional.fromSTEB(
                ApplianceSpacing.regular,
                media.padding.top +
                    (header == null ? ApplianceSpacing.large : 0),
                ApplianceSpacing.regular + 2,
                ApplianceSpacing.regular,
              ),
              top: header == null && act == null && legend == null
                  ? null
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (header != null) ...[
                          // The brand on the top bar's title line: a band of the
                          // bar's height, a one-line brand's capitals on its middle.
                          ConstrainedBox(
                            constraints: const BoxConstraints(
                              minHeight: ApplianceAppBar.height,
                            ),
                            child: Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: RawCapCenter(
                                capHeightFactor: theme.capHeightFactor,
                                child: header,
                              ),
                            ),
                          ),
                          const SizedBox(height: ApplianceSpacing.medium),
                        ],
                        if (act != null) ...[
                          act,
                          const SizedBox(height: ApplianceSpacing.large),
                        ],
                        if (legend != null)
                          Padding(
                            padding: const EdgeInsetsDirectional.only(
                              start: ApplianceSpacing.tight,
                              bottom: ApplianceSpacing.small,
                            ),
                            child: Semantics(
                              header: true,
                              label: legend,
                              excludeSemantics: true,
                              child: Text(
                                upperCaseFor(
                                  legend,
                                  Localizations.maybeLocaleOf(context),
                                ),
                                style: theme.textTheme.legend,
                              ),
                            ),
                          ),
                      ],
                    ),
              bottom: footer,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, k) in keys.indexed) ...[
                    if (i > 0) const SizedBox(height: ApplianceSpacing.small),
                    k,
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// A navigation rail at the side, for a tablet: a button with an icon and a
/// label for each destination. The selected one stays down, with its light on.
///
/// ```dart
/// ApplianceNavigationRail(destinations: places, selectedIndex: index, onSelected: (i) => setState(() => index = i))
/// ```
class ApplianceNavigationRail extends StatelessWidget {
  /// A rail with [destinations].
  const ApplianceNavigationRail({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
    this.leading,
    this.style,
  }) : _keys = null;

  // The rail of ApplianceScaffold's shell, round the keys ui_core built.
  const ApplianceNavigationRail._shell({
    required List<Widget> this._keys,
    required this.destinations,
    this.leading,
  }) : selectedIndex = 0,
       onSelected = _ignore,
       style = null;

  /// The destinations, in order.
  final List<ApplianceDestination> destinations;

  /// The index of the selected destination.
  final int selectedIndex;

  /// Called with the index of the destination the user pressed.
  final ValueChanged<int> onSelected;

  /// A widget at the top, as a logo.
  final Widget? leading;

  final List<Widget>? _keys;

  /// Its style, over [ApplianceThemeData.navigationStyle].
  ///
  /// Doesn't use `padding`. Also uses `iconSize` and `tapTargetSize`.
  final ApplianceStyle? style;

  /// The width.
  static const double width = 92;

  @override
  Widget build(BuildContext context) {
    final keys = _keys;
    final layers = [style, ApplianceTheme.of(context).navigationStyle];
    final keyWidth = _navigationKeyWidth(context, destinations, layers);
    if (keys != null) {
      return _railFrame(context, keys, keyWidth: keyWidth, leading: leading);
    }
    return RawNavigationGroup(
      mode: RawNavigationMode.rail,
      selectedIndex: selectedIndex,
      count: destinations.length,
      child: _railFrame(
        context,
        [
          for (final (i, d) in destinations.indexed)
            RawNavigationItem(
              index: i,
              child: _NavKey(
                destination: d,
                current: i == selectedIndex,
                onPressed: () => onSelected(i),
                layers: layers,
                builder: (context, face, layered) => _stackedKey(
                  context,
                  d,
                  i == selectedIndex,
                  face,
                  layered,
                  rail: true,
                ),
              ),
            ),
        ],
        keyWidth: keyWidth,
        leading: leading,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('destinations', destinations.length))
      ..add(IntProperty('selectedIndex', selectedIndex));
  }
}

/// A navigation panel at the side, for a desktop: a button with a light, an
/// icon and a label for each destination. The selected one stays down, with its
/// light on.
///
/// ```dart
/// ApplianceSideNavigation(destinations: places, selectedIndex: index, onSelected: (i) => setState(() => index = i), header: const Text('Larder'))
/// ```
class ApplianceSideNavigation extends StatelessWidget {
  /// A side navigation with [destinations].
  const ApplianceSideNavigation({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
    this.header,
    this.footer,
    this.legend,
    this.style,
  }) : _keys = null,
       _act = null;

  // The side panel of ApplianceScaffold's shell, round the keys ui_core
  // built.
  const ApplianceSideNavigation._shell({
    required List<Widget> this._keys,
    this.header,
    this._act,
    this.footer,
    this.legend,
  }) : destinations = const [],
       selectedIndex = 0,
       onSelected = _ignore,
       style = null;

  final List<Widget>? _keys;

  // The app's act under the brand, in ApplianceScaffold's shell.
  final Widget? _act;

  /// The destinations, in order.
  final List<ApplianceDestination> destinations;

  /// The index of the selected destination.
  final int selectedIndex;

  /// Called with the index of the destination the user pressed.
  final ValueChanged<int> onSelected;

  /// A widget at the top, as a logo.
  final Widget? header;

  /// A widget at the bottom.
  final Widget? footer;

  /// A small heading in capitals above the destinations.
  final String? legend;

  /// Its style, over [ApplianceThemeData.navigationStyle].
  ///
  /// Also uses `iconSize` and `tapTargetSize`.
  final ApplianceStyle? style;

  /// The width.
  static const double width = 256;

  @override
  Widget build(BuildContext context) {
    final keys = _keys;
    if (keys != null) {
      return _sideFrame(
        context,
        keys,
        header: header,
        act: _act,
        footer: footer,
        legend: legend,
      );
    }
    final layers = [style, ApplianceTheme.of(context).navigationStyle];
    return RawNavigationGroup(
      mode: RawNavigationMode.sidebar,
      selectedIndex: selectedIndex,
      count: destinations.length,
      child: _sideFrame(
        context,
        [
          for (final (i, d) in destinations.indexed)
            RawNavigationItem(
              index: i,
              child: _NavKey(
                destination: d,
                current: i == selectedIndex,
                onPressed: () => onSelected(i),
                layers: layers,
                builder: (context, face, layered) =>
                    _rowKey(context, d, i == selectedIndex, face, layered),
              ),
            ),
        ],
        header: header,
        footer: footer,
        legend: legend,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('destinations', destinations.length))
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(StringProperty('legend', legend, defaultValue: null));
  }
}

/// The main action of an app, as to add something: a button at the end of the
/// bar on a phone, at the top of the rail on a tablet and at the top of the
/// side navigation on a desktop.
///
/// ```dart
/// ApplianceShellAction(icon: const Icon(LucideIcons.plus), label: const Text('New list'), accent: true, onPressed: (context) {})
/// ```
@immutable
class ApplianceShellAction with Diagnosticable {
  /// An action with [icon] that calls [onPressed].
  const ApplianceShellAction({
    required this.icon,
    required this.onPressed,
    this.label,
    this.accent = false,
    this.key,
  });

  /// The icon.
  final Widget icon;

  /// Called when it is pressed, with a context below the app's navigator.
  final void Function(BuildContext context) onPressed;

  /// The label: a [Text] or any widget. The side navigation shows it, and a
  /// screen reader reads it everywhere.
  final Widget? label;

  /// Whether the button has the accent colour.
  final bool accent;

  /// The key of the button, as for a test.
  final Key? key;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('icon', icon))
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: null))
      ..add(FlagProperty('accent', value: accent, ifTrue: 'accent'));
  }
}

/// The navigation of an app, by the width: an [ApplianceNavigationBar] under
/// 600, an [ApplianceNavigationRail] under 1024 and an
/// [ApplianceSideNavigation] from there on.
///
/// The destinations are one Tab stop with the arrow keys between them, and F6
/// moves between them and the page.
///
/// With [ApplianceScaffold.branches] each destination has a navigator of its
/// own. Each page brings its own [ApplianceScreen].
///
/// ```dart
/// ApplianceScaffold(destinations: places, selectedIndex: index, onSelected: (i) => setState(() => index = i), body: pages[index])
/// ```
class ApplianceScaffold extends StatelessWidget {
  /// Navigation round [body].
  const ApplianceScaffold({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
    required Widget this.body,
    this.header,
    this.railLeading,
    this.sideFooter,
    this.sideLegend,
    this.action,
    this.showNavigation = true,
    this.style,
  }) : branches = null,
       navigatorKeys = null,
       backBehavior = RawBranchBackBehavior.firstDestination;

  /// Navigation in which each destination has a navigator of its own, which
  /// begins with its page in [branches]. A page pushed there keeps the rail or
  /// the side navigation, but hides the bar of a phone. Back closes it, and
  /// from the first page goes where [backBehavior] says.
  ///
  /// ```dart
  /// ApplianceScaffold.branches(destinations: places, selectedIndex: index, onSelected: (i) => setState(() => index = i), branches: [(context) => const ListsPage(), (context) => const BasketPage()])
  /// ```
  const ApplianceScaffold.branches({
    super.key,
    required this.destinations,
    required this.onSelected,
    required List<WidgetBuilder> this.branches,
    this.selectedIndex = 0,
    this.navigatorKeys,
    this.backBehavior = RawBranchBackBehavior.firstDestination,
    this.header,
    this.railLeading,
    this.sideFooter,
    this.sideLegend,
    this.action,
    this.style,
  }) : body = null,
       showNavigation = true;

  /// The destinations, in order.
  final List<ApplianceDestination> destinations;

  /// The index of the selected destination.
  final int selectedIndex;

  /// Called with the index of the destination the user pressed.
  final ValueChanged<int> onSelected;

  /// The page of the selected destination; null with [branches].
  final Widget? body;

  /// The first page of each destination; null with [body].
  final List<WidgetBuilder>? branches;

  /// The keys of the navigators, to push a page from outside; null makes them
  /// inside.
  final List<GlobalKey<NavigatorState>>? navigatorKeys;

  /// Where back goes from the first page of a destination.
  final RawBranchBackBehavior backBehavior;

  /// A widget at the top of the side navigation, as a logo.
  final Widget? header;

  /// A widget at the top of the rail, as a logo.
  final Widget? railLeading;

  /// A widget at the bottom of the side navigation.
  final Widget? sideFooter;

  /// A small heading in capitals above the destinations in the side navigation.
  final String? sideLegend;

  /// The main action of the app; null for none.
  final ApplianceShellAction? action;

  /// Whether the bar of a phone shows; hide it when a page covers the
  /// destination. The rail and the side navigation always show.
  final bool showNavigation;

  /// The style of the bar, the rail and the side navigation, over
  /// [ApplianceThemeData.navigationStyle].
  ///
  /// Also uses `iconSize` and `tapTargetSize`.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final layers = [style, ApplianceTheme.of(context).navigationStyle];
    final act = action;
    final railTop = railLeading;
    final top = header;
    // Appliance's widths: the key strip under 600, a rail to 1024, the side
    // panel wider.
    final mode = width < 600
        ? RawNavigationMode.bar
        : width < 1024
        ? RawNavigationMode.rail
        : RawNavigationMode.sidebar;
    final places = [
      for (final d in destinations)
        RawNavigationDestination(
          label: d.badge == null ? _named(d) : '${_named(d)}, ${d.badge}',
          // The key draws the destination's own glyph (destinationBuilder).
          icon: _drawnByTheKey,
        ),
    ];
    Widget destinationBuilder(
      BuildContext context,
      RawNavigationDestination _,
      RawDestinationDetails details,
    ) {
      final d = destinations[details.index];
      final current = details.states.contains(WidgetState.selected);
      return KeyedSubtree(
        key: d.key,
        child: _navKeyPaint(
          context,
          details.states,
          current,
          layers,
          (context, face, layered) => switch (details.mode) {
            RawNavigationMode.bar || RawNavigationMode.top => _stackedKey(
              context,
              d,
              current,
              face,
              layered,
            ),
            RawNavigationMode.rail => _stackedKey(
              context,
              d,
              current,
              face,
              layered,
              rail: true,
            ),
            RawNavigationMode.sidebar => _rowKey(
              context,
              d,
              current,
              face,
              layered,
            ),
          },
        ),
      );
    }

    Widget navigationBuilder(
      BuildContext context,
      RawNavigationDetails details,
    ) => switch (details.mode) {
      // The shell never asks for places across the top (it keeps
      // Appliance's widths); were it to, the strip would stand for them.
      // Toasts stand above the strip, and drop to the screen's foot while a
      // page covers it.
      RawNavigationMode.bar || RawNavigationMode.top => RawToasterKeepClear(
        child: ApplianceNavigationBar._shell(
          keys: details.destinations,
          destinations: destinations,
          group: details.group,
          trailing: act == null ? null : _ActKey(action: act),
        ),
      ),
      RawNavigationMode.rail => ApplianceNavigationRail._shell(
        destinations: destinations,
        keys: details.destinations,
        leading: act == null
            ? railTop
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (railTop != null) ...[
                    railTop,
                    const SizedBox(height: ApplianceSpacing.medium),
                  ],
                  _ActKey(action: act),
                ],
              ),
      ),
      RawNavigationMode.sidebar => ApplianceSideNavigation._shell(
        keys: details.destinations,
        header: top,
        act: act == null
            ? null
            : Align(
                alignment: AlignmentDirectional.centerStart,
                child: _ActKey(action: act, wide: true),
              ),
        footer: sideFooter,
        legend: sideLegend,
      ),
    };
    final branches = this.branches;
    if (branches != null) {
      return RawAdaptiveShell.branches(
        mode: mode,
        destinations: places,
        selectedIndex: selectedIndex,
        onDestinationSelected: onSelected,
        destinationBuilder: destinationBuilder,
        navigationBuilder: navigationBuilder,
        branches: branches,
        navigatorKeys: navigatorKeys,
        backBehavior: backBehavior,
      );
    }
    return RawAdaptiveShell(
      mode: mode,
      showNavigation: showNavigation,
      destinations: places,
      selectedIndex: selectedIndex,
      onDestinationSelected: onSelected,
      destinationBuilder: destinationBuilder,
      navigationBuilder: navigationBuilder,
      // The body is a semantics container of its own, so a navigator in it
      // (a router's shell) hides only what lies under its page, never the
      // places beside it or below it. Routes under it keep nodes of their
      // own, as the app's navigator's do: otherwise a pushed route's node
      // forms only when a list opens over it, and on the web the focused
      // field's input moves into that node and loses the focus the tap just
      // gave it.
      body: Semantics(container: true, explicitChildNodes: true, child: body),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('destinations', destinations.length))
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(
        DiagnosticsProperty<ApplianceShellAction>(
          'action',
          action,
          defaultValue: null,
        ),
      );
  }
}

/// A page: a [topBar], a [body] that scrolls, and a [footer] that stays at the
/// bottom. The content has space at the sides by the width of the window, and
/// is at most [maxWidth] wide; 640 suits a form or settings.
///
/// Put rows and controls on an [AppliancePanel] or in an [ApplianceListGroup].
///
/// ```dart
/// ApplianceScreen(topBar: const ApplianceAppBar(title: Text('Settings')), body: settings)
/// ```
class ApplianceScreen extends StatelessWidget {
  /// A page with [body].
  const ApplianceScreen({
    super.key,
    required this.body,
    this.topBar,
    this.footer,
    this.scroll = true,
    this.fullBleed = false,
    this.maxWidth = _pageWidth,
    this.scrollController,
  });

  /// The content.
  final Widget body;

  /// The bar at the top, as an [ApplianceAppBar].
  final Widget? topBar;

  /// A widget that stays at the bottom, as a total with a button. Toasts show
  /// above it.
  final Widget? footer;

  /// Whether the content scrolls.
  final bool scroll;

  /// Whether the content takes the whole width, without space at the sides.
  final bool fullBleed;

  /// The largest width of the content, 1200 by default. The title in the bar
  /// and the [footer] keep to it too.
  final double maxWidth;

  /// The controller for scrolling the content.
  final ScrollController? scrollController;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final margin = ApplianceSpacing.pageMargin(media.size.width);
    final bar = topBar;
    final foot = footer;
    final top = bar == null ? media.padding.top : 0.0;
    final bottom = foot == null ? media.padding.bottom : 0.0;
    final Widget page = fullBleed
        ? body
        : Padding(
            padding: EdgeInsets.fromLTRB(
              margin,
              ApplianceSpacing.large + top,
              margin,
              ApplianceSpacing.huge + bottom,
            ),
            child: body,
          );
    final Widget column = fullBleed
        ? page
        : Align(
            alignment: Alignment.topCenter,
            heightFactor: scroll ? 1 : null,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth + 2 * margin),
              child: page,
            ),
          );
    final Widget content = scroll
        ? SingleChildScrollView(
            controller: scrollController,
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: column,
          )
        : column;
    return RawStatusBarScrollToTop(
      child: ApplianceHousing(
        child: Padding(
          padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (bar != null)
                _PageMeasure(maxWidth: fullBleed ? null : maxWidth, child: bar),
              Expanded(child: content),
              if (foot != null)
                _PageMeasure(
                  maxWidth: fullBleed ? null : maxWidth,
                  // Toasts stand above the footer's band (and above a key
                  // strip under it), as over the strip itself.
                  child: RawToasterKeepClear(
                    child: Builder(
                      builder: (context) => ApplianceHousing(
                        seam: AxisDirection.up,
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(
                            margin,
                            ApplianceSpacing.regular,
                            margin,
                            ApplianceSpacing.regular + media.padding.bottom,
                          ),
                          // At the end of the body's measure, not the window's.
                          child: media.size.width >= 600
                              ? _onMeasure(
                                  context,
                                  Align(
                                    alignment: AlignmentDirectional.centerEnd,
                                    child: ConstrainedBox(
                                      constraints: const BoxConstraints(
                                        maxWidth: 400,
                                      ),
                                      child: foot,
                                    ),
                                  ),
                                )
                              : foot,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('scroll', value: scroll, ifTrue: 'scroll'))
      ..add(FlagProperty('fullBleed', value: fullBleed, ifTrue: 'fullBleed'));
  }
}

// The measure an ApplianceScreen holds its body to, for its bar and footer.
class _PageMeasure extends InheritedWidget {
  const _PageMeasure({required this.maxWidth, required super.child});

  // Null: the page is full bleed.
  final double? maxWidth;

  static double? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_PageMeasure>()?.maxWidth;

  @override
  bool updateShouldNotify(_PageMeasure oldWidget) =>
      maxWidth != oldWidget.maxWidth;
}

// [child] held to the measure of the ApplianceScreen round it, centred as
// its body is; as it is outside one.
Widget _onMeasure(BuildContext context, Widget child) {
  final measure = _PageMeasure.of(context);
  if (measure == null) return child;
  return Center(
    heightFactor: 1,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: measure),
      child: child,
    ),
  );
}

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawWidgetsLocalizations;

import '../icons.dart';
import '../localizations.dart';
import '../parts/high_contrast.dart';
import '../parts/windows.dart';
import '../parts/words.dart';
import '../styled.dart';
import '../theme.dart';
import 'icon/icon.dart';
import 'pressable/pressable.dart';
import '../parts/named.dart';

/// The title bar of a window on Windows, for an app that draws its own: its icon and name, what you put beside them,
/// and the window's buttons.
///
/// Flutter can't move or close a window. A plugin such as `window_manager` can: it takes the system's title bar away and
/// has the functions to give to [onMove], [onMinimize], [onMaximize] and [onClose]. Without them there is no such button.
///
/// Put it over the app's pages with [Fluent2App.builder], so that the window can be moved and closed while a dialog is
/// open. The [Overlay] there is for tooltips and for the suggestions of a search field in the bar.
///
/// It is 32 tall, 40 with [tabs], or 48 with a [leading], a [content] or [actions], and turns pale while another window
/// has the focus.
///
/// ```dart
/// Fluent2TitleBar(icon: Fluent2Icon(Fluent2Icons.mail), title: Text('Northwind Mail'), onMove: moveWindow, onMinimize: minimizeWindow, onMaximize: maximizeWindow, onClose: closeWindow)
/// ```
///
/// ```dart
/// Overlay.wrap(child: Column(children: [Fluent2TitleBar(title: Text('Northwind Mail'), onMove: moveWindow), Expanded(child: pages)]))
/// ```
class Fluent2TitleBar extends StatelessWidget {
  /// A title bar with [title].
  const Fluent2TitleBar({
    this.icon,
    this.title,
    this.subtitle,
    this.onBack,
    this.canGoBack = true,
    this.onToggle,
    this.leading,
    this.content,
    this.tabs,
    this.actions = const [],
    this.onMove,
    this.onMinimize,
    this.onMaximize,
    this.maximized = false,
    this.onClose,
    this.onWindowMenu,
    this.style,
    super.key,
  }) : assert(
         tabs == null || (title == null && subtitle == null && content == null),
         'The tabs take the place of a title and a content.',
       );

  /// The app's icon, 16 wide and tall.
  final Widget? icon;

  /// The app's name, or that of what is open in the window. In a narrow window it gives way to [content].
  final Widget? title;

  /// A second, grey text after [title], such as "Preview".
  final Widget? subtitle;

  /// Called when the back button is pressed; null for no such button.
  final VoidCallback? onBack;

  /// Whether there is a page to go back to. If not, the back button is disabled.
  final bool canGoBack;

  /// Called when the menu button is pressed, to open and close a [Fluent2NavigationDrawer]; null for no such button.
  final VoidCallback? onToggle;

  /// Shown before [icon].
  final Widget? leading;

  /// Shown in the middle of the window, such as a [Fluent2SearchBox]. It is at most 580 wide.
  final Widget? content;

  /// The documents that are open in the window, in place of [title] and [content]: a [Fluent2TabView] without a page.
  final Widget? tabs;

  /// Shown before the window's buttons, such as the [Fluent2Avatar] of the account.
  final List<Widget> actions;

  /// Called when a drag begins where the bar is empty or on the title, to move the window.
  final VoidCallback? onMove;

  /// Called when the minimize button is pressed; null for no such button.
  final VoidCallback? onMinimize;

  /// Called when the maximize button is pressed, or the bar is double-clicked; null for no such button. It should make
  /// the window fill the screen, or with [maximized] give it back its size.
  final VoidCallback? onMaximize;

  /// Whether the window fills the screen.
  final bool maximized;

  /// Called when the close button is pressed; null for no such button.
  final VoidCallback? onClose;

  /// Called on a right click or a long press on the bar, to open the window's menu.
  final VoidCallback? onWindowMenu;

  /// Its style, over [Fluent2ComponentThemes.titleBar], around the whole component; see [Fluent2Styled].
  final Fluent2Style? style;

  bool get _tall => leading != null || content != null || actions.isNotEmpty;

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [style, context.fluent2Theme.components.titleBar],
    child: _WindowFocus(builder: _buildPart),
  );

  Widget _buildPart(BuildContext context, bool active) {
    final t = context.fluent2Theme;
    final win = fluent2OnWindows(t) ? Fluent2WinColors.of(t) : null;
    final pale = win?.textFillColorTertiary ?? t.textTertiary;
    final ink = active ? win?.textFillColorPrimary ?? t.textPrimary : pale;
    final second = active
        ? win?.textFillColorSecondary ?? t.textSecondary
        : pale;
    final scaler = MediaQuery.textScalerOf(context);
    final line16 = scaler.scale(Fluent2WinMetrics.titleBarLine);
    final height = tabs != null
        ? math.max(
            Fluent2WinMetrics.titleBarTabs,
            line16 + Fluent2Spacing.m + Fluent2WinMetrics.tabViewTop,
          )
        : math.max(
            _tall ? Fluent2WinMetrics.titleBarTall : Fluent2WinMetrics.titleBar,
            line16 + Fluent2Spacing.l,
          );
    final words = RawWidgetsLocalizations.of(context);

    // What an app puts in it, as pale as the rest in a window without the
    // focus.
    Widget own(Widget child) => Opacity(
      opacity: active ? 1 : .5,
      alwaysIncludeSemantics: true,
      child: Center(widthFactor: 1, child: child),
    );
    Widget? line(Widget? text, Color color, double end) => text == null
        ? null
        : IgnorePointer(
            child: Padding(
              padding: EdgeInsetsDirectional.only(end: end),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                widthFactor: 1,
                child: DefaultTextStyle.merge(
                  style: t.caption1.c(color),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  child: text,
                ),
              ),
            ),
          );

    // The line under the tabs goes on to both ends of the bar.
    Widget lined(Widget part) => tabs == null
        ? part
        : CustomPaint(
            foregroundPainter: _LinePainter(
              win?.cardStrokeColorDefault ?? t.colors.neutralStroke2,
            ),
            child: part,
          );

    final start = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(width: Fluent2WinMetrics.titleBarEdge),
        if (onBack case final back?)
          _BarButton(
            icon: Fluent2Icons.arrowLeft,
            label: words.backButtonTooltip,
            ink: ink,
            onPressed: canGoBack ? back : null,
          ),
        if (onToggle case final toggle?)
          _BarButton(
            icon: Fluent2Icons.navigation,
            label: words.showMenuTooltip,
            ink: ink,
            onPressed: toggle,
          ),
        if (leading case final leading?) own(leading),
        // One button alone has the width of a narrow navigation pane.
        SizedBox(
          width: (onBack == null) == (onToggle == null)
              ? Fluent2WinMetrics.titleBarGap
              : Fluent2WinMetrics.titleBarEdge,
        ),
        if (icon case final icon?)
          IgnorePointer(
            child: Padding(
              padding: const EdgeInsetsDirectional.only(end: Fluent2Spacing.l),
              child: own(
                SizedBox.square(
                  dimension: Fluent2WinMetrics.titleBarGlyph,
                  child: FittedBox(
                    child: fluent2IconSlot(
                      icon,
                      size: Fluent2WinMetrics.titleBarGlyph,
                      color: win?.textFillColorPrimary ?? t.textPrimary,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
    final end = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final action in actions) own(action),
        // Always some room to take hold of the window.
        const SizedBox(width: Fluent2WinMetrics.titleBarHold),
        // Out of Tab's way, as the system's.
        ExcludeFocus(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (onMinimize case final minimize?)
                _WindowButton(
                  glyph: _Glyph.minimize,
                  active: active,
                  onPressed: minimize,
                ),
              if (onMaximize case final maximize?)
                _WindowButton(
                  glyph: maximized ? _Glyph.restore : _Glyph.maximize,
                  active: active,
                  onPressed: maximize,
                ),
              if (onClose case final close?)
                _WindowButton(
                  glyph: _Glyph.close,
                  active: active,
                  onPressed: close,
                ),
            ],
          ),
        ),
      ],
    );
    final title = line(this.title, ink, Fluent2Spacing.s);
    final subtitle = line(this.subtitle, second, Fluent2Spacing.l);
    final content = this.content;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: SizedBox(
        height: height,
        child: ColoredBox(
          color: t.background,
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Under the rest, so that a control in the bar keeps its own
              // presses.
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                onPanStart: switch (onMove) {
                  final move? => (_) => move(),
                  null => null,
                },
                onDoubleTap: onMaximize,
                onSecondaryTap: onWindowMenu,
                onLongPress: onWindowMenu,
              ),
              LayoutBuilder(
                builder: (context, constraints) {
                  final named =
                      content == null ||
                      constraints.maxWidth >= Fluent2WinMetrics.titleBarNarrow;
                  return CustomMultiChildLayout(
                    delegate: _BarLayout(Directionality.of(context)),
                    children: [
                      LayoutId(id: _Slot.start, child: lined(start)),
                      if (title != null && named)
                        LayoutId(id: _Slot.title, child: title),
                      if (subtitle != null && named)
                        LayoutId(id: _Slot.subtitle, child: subtitle),
                      if (content != null)
                        LayoutId(id: _Slot.content, child: own(content)),
                      if (tabs case final tabs?)
                        LayoutId(
                          id: _Slot.tabs,
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: tabs,
                          ),
                        ),
                      LayoutId(id: _Slot.end, child: lined(end)),
                    ],
                  );
                },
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
      ..add(fluent2WidgetProperty('icon', icon, defaultValue: null))
      ..add(fluent2WidgetProperty('title', title, defaultValue: null))
      ..add(fluent2WidgetProperty('subtitle', subtitle, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback?>.has('onBack', onBack))
      ..add(
        FlagProperty('canGoBack', value: canGoBack, ifFalse: 'no page before'),
      )
      ..add(ObjectFlagProperty<VoidCallback?>.has('onToggle', onToggle))
      ..add(fluent2WidgetProperty('leading', leading, defaultValue: null))
      ..add(fluent2WidgetProperty('content', content, defaultValue: null))
      ..add(fluent2WidgetProperty('tabs', tabs, defaultValue: null))
      ..add(
        IterableProperty<Widget>('actions', actions, defaultValue: const []),
      )
      ..add(ObjectFlagProperty<VoidCallback?>.has('onMove', onMove))
      ..add(ObjectFlagProperty<VoidCallback?>.has('onMinimize', onMinimize))
      ..add(ObjectFlagProperty<VoidCallback?>.has('onMaximize', onMaximize))
      ..add(FlagProperty('maximized', value: maximized, ifTrue: 'maximized'))
      ..add(ObjectFlagProperty<VoidCallback?>.has('onClose', onClose))
      ..add(ObjectFlagProperty<VoidCallback?>.has('onWindowMenu', onWindowMenu))
      ..add(
        DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
      );
  }
}

/// A line at the bottom, through which the bar can still be dragged.
class _LinePainter extends CustomPainter {
  const _LinePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawRect(
    Rect.fromLTWH(0, size.height - 1, size.width, 1),
    Paint()..color = color,
  );

  @override
  bool? hitTest(Offset position) => false;

  @override
  bool shouldRepaint(_LinePainter oldDelegate) => color != oldDelegate.color;
}

/// Builds with whether the window has the focus.
class _WindowFocus extends StatefulWidget {
  const _WindowFocus({required this.builder});

  final Widget Function(BuildContext context, bool active) builder;

  @override
  State<_WindowFocus> createState() => _WindowFocusState();
}

class _WindowFocusState extends State<_WindowFocus> {
  late final AppLifecycleListener _life;
  bool _active = _isActive(WidgetsBinding.instance.lifecycleState);

  static bool _isActive(AppLifecycleState? state) =>
      state == null || state == AppLifecycleState.resumed;

  @override
  void initState() {
    super.initState();
    _life = AppLifecycleListener(
      onStateChange: (state) {
        if (_isActive(state) != _active) setState(() => _active = !_active);
      },
    );
  }

  @override
  void dispose() {
    _life.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _active);
}

enum _Slot { start, title, subtitle, content, tabs, end }

/// Lays out the bar: the content in the middle of the window, or as near to it
/// as what stands beside it allows.
class _BarLayout extends MultiChildLayoutDelegate {
  _BarLayout(this.direction);

  final TextDirection direction;

  @override
  void performLayout(Size size) {
    Size lay(_Slot slot, double width) => hasChild(slot)
        ? layoutChild(
            slot,
            BoxConstraints(
              maxWidth: math.max(0, width),
              minHeight: size.height,
              maxHeight: size.height,
            ),
          )
        : Size.zero;
    void put(_Slot slot, double start, double width) {
      if (!hasChild(slot)) return;
      positionChild(
        slot,
        Offset(
          direction == TextDirection.ltr ? start : size.width - start - width,
          0,
        ),
      );
    }

    final end = lay(_Slot.end, size.width).width;
    final start = lay(_Slot.start, size.width - end).width;
    final room = size.width - end - start;
    put(_Slot.tabs, start, lay(_Slot.tabs, room).width);
    // A long title leaves half of the room to the content.
    final words = hasChild(_Slot.content) ? room / 2 : room;
    final title = lay(_Slot.title, words).width;
    final subtitle = lay(_Slot.subtitle, words - title).width;
    final used = start + title + subtitle;
    final content = lay(
      _Slot.content,
      math.min(size.width - end - used, Fluent2WinMetrics.titleBarContent),
    ).width;
    put(_Slot.start, 0, start);
    put(_Slot.title, start, title);
    put(_Slot.subtitle, start + title, subtitle);
    put(
      _Slot.content,
      math.max(
        used,
        math.min((size.width - content) / 2, size.width - end - content),
      ),
      content,
    );
    put(_Slot.end, size.width - end, end);
  }

  @override
  bool shouldRelayout(_BarLayout oldDelegate) =>
      direction != oldDelegate.direction;
}

/// The back button and the menu button.
class _BarButton extends StatelessWidget {
  const _BarButton({
    required this.icon,
    required this.label,
    required this.ink,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final Color ink;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => fluent2Named(
    context,
    label,
    Padding(
      padding: const EdgeInsets.all(Fluent2WinMetrics.titleBarEdge),
      child: Fluent2Pressable(
        onPressed: onPressed,
        semanticLabel: label,
        radius: Fluent2WinMetrics.controlCorner,
        padded: false,
        builder: (context, states) {
          final t = context.fluent2Theme;
          final win = fluent2OnWindows(t) ? Fluent2WinColors.of(t) : null;
          final rest =
              win?.subtleFillColorTransparent ?? t.colors.subtleBackground;
          return fluent2EasedColors(
            [
              states.press.pick(
                rest,
                win?.subtleFillColorSecondary ?? t.colors.subtleBackgroundHover,
                win?.subtleFillColorTertiary ??
                    t.colors.subtleBackgroundPressed,
                rest,
              ),
              states.press.pick(
                ink,
                ink,
                win?.textFillColorSecondary ?? t.textSecondary,
                win?.textFillColorDisabled ??
                    t.colors.neutralForegroundDisabled,
              ),
            ],
            (context, inks) => Container(
              width: Fluent2WinMetrics.titleBarButton,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: inks[0],
                borderRadius: BorderRadius.circular(
                  Fluent2WinMetrics.controlCorner,
                ),
              ),
              child: Icon(
                icon,
                size: Fluent2WinMetrics.titleBarGlyph,
                color: inks[1],
              ),
            ),
          );
        },
      ),
    ),
  );
}

enum _Glyph { minimize, maximize, restore, close }

/// One of the window's own buttons, as tall as the bar.
class _WindowButton extends StatelessWidget {
  const _WindowButton({
    required this.glyph,
    required this.active,
    required this.onPressed,
  });

  final _Glyph glyph;
  final bool active;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final own = Fluent2Localizations.of(context);
    final label = switch (glyph) {
      _Glyph.minimize => own.minimizeWindow,
      _Glyph.maximize => own.maximizeWindow,
      _Glyph.restore => own.restoreWindow,
      _Glyph.close => RawWidgetsLocalizations.of(context).closeButtonLabel,
    };
    return fluent2Named(
      context,
      label,
      Fluent2Pressable(
        onPressed: onPressed,
        semanticLabel: label,
        padded: false,
        builder: (context, states) {
          final t = context.fluent2Theme;
          final win = fluent2OnWindows(t) ? Fluent2WinColors.of(t) : null;
          final ink = win?.textFillColorPrimary ?? t.textPrimary;
          final rest = active
              ? ink
              : win?.textFillColorDisabled ??
                    t.colors.neutralForegroundDisabled;
          // In high contrast it is a button like the others.
          final closes =
              glyph == _Glyph.close &&
              !identical(t.colors, fluent2ContrastColors);
          const red = Fluent2WinMetrics.closeButton;
          const white = Color(0xFFFFFFFF);
          final colors = closes
              ? [
                  states.press.pick(
                    red.withValues(alpha: 0),
                    red,
                    red.withValues(alpha: .9),
                    red.withValues(alpha: 0),
                  ),
                  states.press.pick(
                    rest,
                    white,
                    white.withValues(alpha: .7),
                    rest,
                  ),
                ]
              : [
                  states.press.pick(
                    win?.subtleFillColorTransparent ??
                        t.colors.subtleBackground,
                    win?.subtleFillColorSecondary ??
                        t.colors.subtleBackgroundHover,
                    win?.subtleFillColorTertiary ??
                        t.colors.subtleBackgroundPressed,
                    win?.subtleFillColorTransparent ??
                        t.colors.subtleBackground,
                  ),
                  states.press.pick(rest, ink, ink, rest),
                ];
          return fluent2EasedColors(
            colors,
            (context, inks) => Container(
              width: Fluent2WinMetrics.windowButton,
              color: inks[0],
              alignment: Alignment.center,
              child: CustomPaint(
                size: const Size.square(Fluent2WinMetrics.windowGlyph),
                painter: _GlyphPainter(glyph, inks[1]),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// The signs of Windows' own buttons, 10 wide with lines of 1.
class _GlyphPainter extends CustomPainter {
  const _GlyphPainter(this.glyph, this.color);

  final _Glyph glyph;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final pen = Paint()
      ..color = color
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    switch (glyph) {
      case _Glyph.minimize:
        canvas.drawLine(const Offset(0, 5.5), const Offset(10, 5.5), pen);
      case _Glyph.maximize:
        canvas.drawRRect(
          RRect.fromLTRBR(.5, .5, 9.5, 9.5, const Radius.circular(1.5)),
          pen,
        );
      case _Glyph.restore:
        canvas
          ..drawRRect(
            RRect.fromLTRBR(.5, 2.5, 7.5, 9.5, const Radius.circular(1.5)),
            pen,
          )
          // The window behind it.
          ..drawPath(
            Path()
              ..moveTo(2.5, .5)
              ..lineTo(7, .5)
              ..arcToPoint(
                const Offset(9.5, 3),
                radius: const Radius.circular(2.5),
              )
              ..lineTo(9.5, 7.5),
            pen,
          );
      case _Glyph.close:
        canvas
          ..drawLine(const Offset(.35, .35), const Offset(9.65, 9.65), pen)
          ..drawLine(const Offset(9.65, .35), const Offset(.35, 9.65), pen);
    }
  }

  @override
  bool shouldRepaint(_GlyphPainter oldDelegate) =>
      glyph != oldDelegate.glyph || color != oldDelegate.color;
}

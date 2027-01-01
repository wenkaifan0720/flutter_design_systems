import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../icons.dart';
import '../../localizations.dart';
import '../../parts/cap_label.dart';
import '../../parts/mobile.dart';
import '../../parts/named.dart';
import '../../parts/relief.dart';
import '../../parts/windows.dart';
import '../../parts/words.dart';
import '../../styled.dart';
import '../../theme.dart';
import '../icon/icon.dart';
import '../pressable/cursor.dart';
import '../pressable/pressable.dart';
import '../tooltip/tooltip.dart';
import 'tabs.dart';

/// A tab of a [Fluent2TabView].
///
/// ```dart
/// Fluent2TabViewItem('plan', 'Plan.docx', icon: Fluent2Icon(Fluent2Icons.document))
/// ```
@immutable
class Fluent2TabViewItem<T extends Object> {
  /// The tab of [value], with [label].
  const Fluent2TabViewItem(
    this.value,
    this.label, {
    this.icon,
    this.canClose = true,
    this.canMove = true,
  });

  /// What the tab stands for, such as the id of a document. It has to stay the same while the tab is open.
  final T value;

  /// The label. One that is too long is cut, and a tooltip shows all of it.
  final String label;

  /// An icon before the label.
  final Widget? icon;

  /// Whether the user can close it.
  final bool canClose;

  /// Whether the user can move it.
  final bool canMove;
}

/// The open documents of an app as tabs that the user can close, move and add, over the page of the selected one. For
/// the sections of one page, use a [Fluent2TabList].
///
/// A tab closes with its button, the middle button of the mouse or Ctrl+W, and moves by dragging or with Alt+Shift and an
/// arrow key. Ctrl+Tab goes to the next one. In a [RawDragArea] tabs also move from one of these to another. A browser
/// keeps the keys of its own tabs for itself.
///
/// ```dart
/// Fluent2TabView(tabs: [for (final file in files) Fluent2TabViewItem(file.id, file.name)], selected: open, onChanged: show, onClose: close, onAdd: newFile, child: editor)
/// ```
class Fluent2TabView<T extends Object> extends StatefulWidget {
  /// Tabs over the page [child].
  const Fluent2TabView({
    required this.tabs,
    required this.selected,
    required this.onChanged,
    this.onClose,
    this.onReorder,
    this.onAccept,
    this.onAdd,
    this.equalWidths = true,
    this.leading,
    this.trailing,
    this.semanticLabel,
    this.style,
    this.child,
    super.key,
  });

  /// The tabs in order.
  final List<Fluent2TabViewItem<T>> tabs;

  /// The value of the selected tab; null for none.
  final T? selected;

  /// Called with the value of the tab the user selects; null disables the tabs.
  final ValueChanged<T>? onChanged;

  /// Called when the user closes the tab of `value`; null if none can be closed.
  ///
  /// Take it out of [tabs] and select `next`: the tab that is selected now or, if that is the one to close, its
  /// neighbour. It is null when none is left. To keep the tab, such as after asking whether to save, do nothing.
  final void Function(T value, T? next)? onClose;

  /// Called when the user has moved a tab: remove it at `from`, then insert it at `to`. Null if they stay in their order.
  final void Function(int from, int to)? onReorder;

  /// Called when the tab of `value` is put here from another [Fluent2TabView] in the same [RawDragArea]: take it out
  /// there and insert it at `index` here. Null takes none.
  final void Function(T value, int index)? onAccept;

  /// Called when the button after the tabs is pressed, or Ctrl+T, to open a new tab; null for no such button.
  final VoidCallback? onAdd;

  /// Whether the tabs share the width. When false, each is as wide as its label.
  final bool equalWidths;

  /// Shown before the tabs.
  final Widget? leading;

  /// Shown at the end of the row.
  final Widget? trailing;

  /// The name of the tabs for a screen reader.
  final String? semanticLabel;

  /// Its style, over [Fluent2ComponentThemes.tabView], around the whole component; see [Fluent2Styled].
  final Fluent2Style? style;

  /// The page of the selected tab, which fills the room under the tabs. Null for the tabs alone.
  final Widget? child;

  @override
  State<Fluent2TabView<T>> createState() => _Fluent2TabViewState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<Fluent2TabViewItem<T>>('tabs', tabs))
      ..add(DiagnosticsProperty<T>('selected', selected))
      ..add(ObjectFlagProperty<ValueChanged<T>?>.has('onChanged', onChanged))
      ..add(ObjectFlagProperty.has('onClose', onClose))
      ..add(ObjectFlagProperty.has('onReorder', onReorder))
      ..add(ObjectFlagProperty.has('onAccept', onAccept))
      ..add(ObjectFlagProperty<VoidCallback?>.has('onAdd', onAdd))
      ..add(
        FlagProperty(
          'equalWidths',
          value: equalWidths,
          ifFalse: 'as wide as their labels',
        ),
      )
      ..add(fluent2WidgetProperty('leading', leading, defaultValue: null))
      ..add(fluent2WidgetProperty('trailing', trailing, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
      )
      ..add(fluent2WidgetProperty('child', child, defaultValue: null));
  }
}

class _Fluent2TabViewState<T extends Object> extends State<Fluent2TabView<T>> {
  // The tab under the mouse: the line before it goes too.
  final _hovered = ValueNotifier<T?>(null);

  @override
  void dispose() {
    _hovered.dispose();
    super.dispose();
  }

  int _indexOf(T value) => widget.tabs.indexWhere((tab) => tab.value == value);

  // The identifier of the page of [value].
  String _pageId(T value) =>
      'Fluent2TabView ${shortHash(this)} ${_indexOf(value)}';

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [widget.style, context.fluent2Theme.components.tabView],
    child: Builder(builder: _buildPart),
  );

  Widget _buildPart(BuildContext context) {
    final colors = _TabViewColors.of(context.fluent2Theme);
    final row = CustomPaint(
      painter: _RowPainter(colors),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          ?widget.leading,
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: Fluent2WinMetrics.tabViewTop),
              child: _tabs(context, colors),
            ),
          ),
          ?widget.trailing,
        ],
      ),
    );
    final page = widget.child, selected = widget.selected;
    if (page == null) return row;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        row,
        Expanded(
          child: ColoredBox(
            color: colors.page,
            child: selected == null
                ? page
                : Semantics(
                    container: true,
                    explicitChildNodes: true,
                    role: SemanticsRole.tabPanel,
                    identifier: _pageId(selected),
                    child: page,
                  ),
          ),
        ),
      ],
    );
  }

  Widget _tabs(BuildContext context, _TabViewColors colors) {
    final t = context.fluent2Theme;
    final items = {for (final tab in widget.tabs) tab.value: tab};
    final accept = widget.onAccept;
    return RawTabStrip<T>(
      tabs: [...items.keys],
      selected: widget.selected,
      labelOf: (value) => items[value]!.label,
      onChanged: widget.onChanged,
      onClose: widget.onClose,
      canClose: (value) => items[value]!.canClose,
      onReorder: widget.onReorder,
      canDrag: (value) => items[value]!.canMove,
      onAccept: accept == null
          ? null
          : (drag, index) => accept(drag.taken, index),
      onAdd: widget.onAdd,
      equalWidths: widget.equalWidths,
      // A phone's close button is wider, and the name needs its room too.
      minTabWidth: fluent2OnMobile(t) ? 144 : 100,
      padding: const EdgeInsets.symmetric(
        horizontal: Fluent2WinMetrics.tabViewFoot,
      ),
      trailing: switch (widget.onAdd) {
        final add? => _AddButton(onPressed: add),
        null => null,
      },
      // A finger scrolls them itself.
      scrollButtonBuilder: fluent2OnMobile(t)
          ? null
          : (context, toStart, states) =>
                _ScrollSign(toStart: toStart, states: states),
      mouseCursor: fluent2PressCursor,
      semanticLabel: widget.semanticLabel,
      panelIdOf: widget.child == null ? null : _pageId,
      motion: fluent2OnWindows(t)
          ? const RawMotion.timed(
              duration: Fluent2WinMetrics.fast,
              curve: Fluent2WinMetrics.fastOutSlowIn,
            )
          : const RawMotion.timed(
              duration: Fluent2Motion.normal,
              curve: Fluent2Motion.easyEase,
            ),
      tabBuilder: (context, value, details) {
        final next = _indexOf(value) + 1;
        return _TabFace<T>(
          item: items[value]!,
          details: details,
          colors: colors,
          hovered: _hovered,
          next: next < widget.tabs.length ? widget.tabs[next].value : null,
          keepsWidth: !widget.equalWidths,
        );
      },
    );
  }
}

/// The colours of the tabs: WinUI's, or the web's tokens.
@immutable
class _TabViewColors {
  const _TabViewColors({
    required this.row,
    required this.page,
    required this.line,
    required this.divider,
    required this.hover,
    required this.pressed,
    required this.ink,
    required this.pale,
    required this.palePressed,
    required this.disabled,
  });

  factory _TabViewColors.of(Fluent2ThemeData t) {
    final c = t.colors;
    if (!fluent2OnWindows(t)) {
      return _TabViewColors(
        row: c.neutralBackground3,
        page: c.neutralBackground1,
        line: c.neutralStroke2,
        divider: c.neutralStroke2,
        hover: c.neutralBackground3Hover,
        pressed: c.neutralBackground3Pressed,
        ink: c.neutralForeground1,
        pale: c.neutralForeground2,
        palePressed: c.neutralForeground2Pressed,
        disabled: c.neutralForegroundDisabled,
      );
    }
    final w = Fluent2WinColors.of(t);
    return _TabViewColors(
      row: null,
      page: w.solidBackgroundFillColorTertiary,
      line: w.cardStrokeColorDefault,
      divider: w.dividerStrokeColorDefault,
      hover: w.layerOnMicaBaseAltFillColorSecondary,
      pressed: w.layerOnMicaBaseAltFillColorDefault,
      ink: w.textFillColorPrimary,
      pale: w.textFillColorSecondary,
      palePressed: w.textFillColorTertiary,
      disabled: w.textFillColorDisabled,
    );
  }

  /// Behind the row; null shows what it stands on.
  final Color? row;

  /// The selected tab and the page.
  final Color page;

  /// The line under the tabs and round the selected one.
  final Color line;

  /// The line between two tabs.
  final Color divider;

  final Color hover, pressed, ink, pale, palePressed, disabled;
}

/// The height of a tab: 32, on a phone 44, and more with larger text.
double _tabHeight(BuildContext context) {
  final t = context.fluent2Theme, text = t.caption1;
  return [
    t.density.height(Fluent2WinMetrics.tabViewItem, least: 24),
    if (fluent2OnMobile(t)) 44.0,
    if (Fluent2Layout.padded(context)) Fluent2Layout.hitTargetOf(context),
    MediaQuery.textScalerOf(context).scale(text.fontSize!) * text.height! +
        Fluent2Spacing.m,
  ].reduce(math.max);
}

/// Behind the row: its colour and the line under it.
class _RowPainter extends CustomPainter {
  const _RowPainter(this.colors);

  final _TabViewColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    if (colors.row case final row?) {
      canvas.drawRect(Offset.zero & size, Paint()..color = row);
    }
    canvas.drawRect(
      Rect.fromLTWH(0, size.height - 1, size.width, 1),
      Paint()..color = colors.line,
    );
  }

  // Where the row is empty, a title bar behind it can be dragged.
  @override
  bool? hitTest(Offset position) => false;

  @override
  bool shouldRepaint(_RowPainter oldDelegate) => colors != oldDelegate.colors;
}

/// The selected tab: round at the top, and its bottom runs out into the page.
class _SelectedPainter extends CustomPainter {
  const _SelectedPainter(
    this.colors, {
    required this.corner,
    required this.foot,
  });

  final _TabViewColors colors;

  /// The radius at the top, and where it meets the page.
  final double corner, foot;

  @override
  void paint(Canvas canvas, Size size) {
    final bottom = size.height;
    // It covers the line of the tab before it too.
    const left = -1.0;
    final right = size.width + 1;
    final foot = Radius.circular(this.foot);
    final corner = Radius.circular(
      math.min(this.corner, math.min(bottom - foot.y, (right - left) / 2)),
    );
    final edge = Path()
      ..moveTo(left - foot.x, bottom)
      ..arcToPoint(
        Offset(left, bottom - foot.y),
        radius: foot,
        clockwise: false,
      )
      ..lineTo(left, corner.y)
      ..arcToPoint(Offset(left + corner.x, 0), radius: corner)
      ..lineTo(right - corner.x, 0)
      ..arcToPoint(Offset(right, corner.y), radius: corner)
      ..lineTo(right, bottom - foot.y)
      ..arcToPoint(
        Offset(right + foot.x, bottom),
        radius: foot,
        clockwise: false,
      );
    final shape = Path.from(edge)..close();
    canvas
      ..drawPath(shape, Paint()..color = colors.page)
      ..save()
      ..clipPath(shape)
      // Half of the line is inside.
      ..drawPath(
        edge,
        Paint()
          ..color = colors.line
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_SelectedPainter oldDelegate) =>
      colors != oldDelegate.colors ||
      corner != oldDelegate.corner ||
      foot != oldDelegate.foot;
}

/// What is drawn of a tab.
class _TabFace<T extends Object> extends StatelessWidget {
  const _TabFace({
    required this.item,
    required this.details,
    required this.colors,
    required this.hovered,
    required this.next,
    required this.keepsWidth,
  });

  final Fluent2TabViewItem<T> item;
  final RawTabStripDetails details;
  final _TabViewColors colors;
  final ValueNotifier<T?> hovered;
  final T? next;
  final bool keepsWidth;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final states = details.states, selected = states.selected;
    final inside = fluent2EasedColors([
      selected && states.enabled
          ? colors.ink
          : states.press.pick(
              colors.pale,
              colors.pale,
              colors.palePressed,
              colors.disabled,
            ),
    ], (context, inks) => _inside(context, inks.single));
    if (details.isFeedback) {
      return DecoratedBox(
        decoration: BoxDecoration(
          color: colors.page,
          borderRadius: BorderRadius.circular(t.radiusXLarge),
          border: Border.all(color: fluent2FloatingLine(t, t.shadows.shadow16)),
          boxShadow: t.shadows.shadow16,
        ),
        child: inside,
      );
    }
    final face = MouseRegion(
      opaque: false,
      onEnter: (_) => hovered.value = item.value,
      onExit: (_) {
        if (hovered.value == item.value) hovered.value = null;
      },
      child: Stack(
        fit: StackFit.passthrough,
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: selected
                ? CustomPaint(
                    painter: _SelectedPainter(
                      colors,
                      corner: t.radiusXLarge,
                      // Beside the first tab there is no more room.
                      foot: math.min(
                        t.radiusMedium,
                        Fluent2WinMetrics.tabViewFoot,
                      ),
                    ),
                  )
                : _background(t, states),
          ),
          if (!selected) _divider(),
          // Its place, while the tab goes along with the pointer.
          Opacity(
            opacity: states.contains(WidgetState.dragged) ? .3 : 1,
            child: inside,
          ),
          if (states.focused)
            Positioned.fill(
              child: IgnorePointer(
                child: Fluent2FocusRing(radius: t.radiusXLarge),
              ),
            ),
        ],
      ),
    );
    if (Overlay.maybeOf(context) == null) return face;
    // A finger that rests on a tab picks it up.
    return Fluent2MouseTooltip(
      message: item.label,
      position: Fluent2TooltipPosition.below,
      excludeFromSemantics: true,
      child: face,
    );
  }

  Widget _background(Fluent2ThemeData t, Set<WidgetState> states) {
    final none = colors.hover.withValues(alpha: 0);
    return fluent2EasedColors(
      [states.press.pick(none, colors.hover, colors.pressed, none)],
      (context, fills) => DecoratedBox(
        decoration: BoxDecoration(
          color: fills.single,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(t.radiusXLarge),
          ),
        ),
      ),
    );
  }

  // The line to the next tab, which goes while either is hovered.
  Widget _divider() => PositionedDirectional(
    end: 0,
    top: Fluent2WinMetrics.tabViewLineInset,
    bottom: Fluent2WinMetrics.tabViewLineInset,
    width: 1,
    child: ValueListenableBuilder(
      valueListenable: hovered,
      builder: (context, over, _) =>
          over != null && (over == item.value || over == next)
          ? const SizedBox()
          : ColoredBox(color: colors.divider),
    ),
  );

  Widget _inside(BuildContext context, Color ink) {
    final t = context.fluent2Theme;
    Widget label(TextStyle style) => Text(
      item.label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: style.copyWith(color: ink),
    );
    final text = fluent2CapCentred(
      label(details.states.selected ? t.caption1Strong : t.caption1),
    );
    return SizedBox(
      height: _tabHeight(context),
      child: Padding(
        padding: details.canClose
            ? Fluent2WinMetrics.tabViewClosePadding
            : Fluent2WinMetrics.tabViewPadding,
        child: Row(
          children: [
            if (item.icon case final icon?) ...[
              fluent2IconSlot(
                icon,
                size: Fluent2WinMetrics.tabViewIcon,
                color: ink,
              ),
              const SizedBox(width: Fluent2WinMetrics.tabViewIconGap),
            ],
            Expanded(
              child: !keepsWidth
                  ? text
                  : Stack(
                      alignment: AlignmentDirectional.centerStart,
                      children: [
                        // As wide as when it is selected, so that the others
                        // stay in place.
                        Visibility(
                          visible: false,
                          maintainSize: true,
                          maintainAnimation: true,
                          maintainState: true,
                          child: label(t.caption1Strong),
                        ),
                        text,
                      ],
                    ),
            ),
            if (details.canClose) ...[
              const SizedBox(width: Fluent2WinMetrics.tabViewCloseGap),
              _closeButton(context),
            ],
          ],
        ),
      ),
    );
  }

  Widget _closeButton(BuildContext context) {
    final button = details.buildClose(
      (context, states, _) => Center(
        widthFactor: 1,
        child: _Sign(Fluent2Icons.dismiss12, states: states),
      ),
    );
    if (details.isFeedback) return button;
    final isApple = switch (RawPlatformScope.of(context)) {
      TargetPlatform.iOS || TargetPlatform.macOS => true,
      _ => false,
    };
    final name = Fluent2Localizations.of(context).closeTab;
    final keys = SingleActivator(
      LogicalKeyboardKey.keyW,
      control: !isApple,
      meta: isApple,
    );
    return fluent2Named(
      context,
      // A browser closes its own tab with these keys.
      kIsWeb ? name : '$name (${rawShortcutLabel(context, keys)})',
      button,
      position: Fluent2TooltipPosition.below,
      excludeFromSemantics: true,
    );
  }
}

/// The sign of a button in the row, 32 wide and 24 tall.
class _Sign extends StatelessWidget {
  const _Sign(this.icon, {required this.states, this.isPale = false});

  final IconData icon;
  final Set<WidgetState> states;
  final bool isPale;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme, c = t.colors;
    final w = fluent2OnWindows(t) ? Fluent2WinColors.of(t) : null;
    final ink = isPale
        ? w?.textFillColorSecondary ?? c.neutralForeground2
        : w?.textFillColorPrimary ?? c.neutralForeground1;
    final rest = w?.subtleFillColorTransparent ?? c.subtleBackground;
    return fluent2EasedColors(
      [
        states.press.pick(
          rest,
          w?.subtleFillColorSecondary ?? c.subtleBackgroundHover,
          w?.subtleFillColorTertiary ?? c.subtleBackgroundPressed,
          rest,
        ),
        states.press.pick(
          ink,
          ink,
          w?.textFillColorSecondary ?? c.neutralForeground2Pressed,
          w?.textFillColorDisabled ?? c.neutralForegroundDisabled,
        ),
      ],
      (context, inks) => Container(
        width: Fluent2WinMetrics.tabViewButton.width,
        height: Fluent2WinMetrics.tabViewButton.height,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: inks[0],
          borderRadius: BorderRadius.circular(t.radiusMedium),
        ),
        child: Icon(icon, size: Fluent2WinMetrics.tabViewGlyph, color: inks[1]),
      ),
    );
  }
}

/// The button after the tabs.
class _AddButton extends StatelessWidget {
  const _AddButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final label = Fluent2Localizations.of(context).addTab;
    return Container(
      height: _tabHeight(context),
      alignment: Alignment.center,
      padding: const EdgeInsetsDirectional.only(
        start: Fluent2WinMetrics.tabViewButtonGap,
      ),
      child: fluent2Named(
        context,
        label,
        Fluent2Pressable(
          onPressed: onPressed,
          semanticLabel: label,
          radius: context.fluent2Theme.radiusMedium,
          builder: (context, states) =>
              _Sign(Fluent2Icons.add16, states: states),
        ),
        position: Fluent2TooltipPosition.below,
      ),
    );
  }
}

/// The sign of a button that scrolls the tabs.
class _ScrollSign extends StatelessWidget {
  const _ScrollSign({required this.toStart, required this.states});

  final bool toStart;
  final Set<WidgetState> states;

  @override
  Widget build(BuildContext context) {
    final isLeft = toStart == (Directionality.of(context) == TextDirection.ltr);
    const gap = Fluent2WinMetrics.tabViewButtonGap;
    const edge = Fluent2WinMetrics.tabViewEdge;
    return Container(
      height: _tabHeight(context),
      alignment: Alignment.center,
      padding: EdgeInsetsDirectional.only(
        start: toStart ? edge : gap,
        end: toStart ? gap : edge,
      ),
      child: _Sign(
        isLeft ? Fluent2Icons.chevronLeft16 : Fluent2Icons.chevronRight16,
        states: states,
        isPale: true,
      ),
    );
  }
}

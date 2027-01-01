import '../helpers/slots.dart';

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter/rendering.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../component_themes.dart';
import '../glyphs.dart';
import '../helpers/centred_sheet_route.dart';
import '../helpers/field_room.dart';
import '../helpers/kit_paint.dart';
import '../helpers/sheet_foot.dart';
import '../helpers/sheet_header.dart';
import '../helpers/styled.dart';
import '../localizations.dart';
import '../internal/material_text.dart';
import '../shapes.dart';
import '../theme.dart';
import 'button.dart';
import 'icon_button.dart';

/// A button at the bottom of a sheet. [MinimalSheetAction.cancel] is one that
/// closes the sheet.
///
/// ```dart
/// MinimalSheetAction(Text('Create habit'), onPressed: create, isDefaultAction: true)
/// ```
@immutable
class MinimalSheetAction {
  /// A button labelled [label].
  const MinimalSheetAction(
    this.label, {
    required this.onPressed,
    this.isDefaultAction = false,
  }) : _dismisses = false;

  /// A button labelled [label] that closes the sheet.
  ///
  /// ```dart
  /// MinimalSheetAction.cancel(Text('Cancel'))
  /// ```
  const MinimalSheetAction.cancel(this.label)
    : onPressed = null,
      isDefaultAction = false,
      _dismisses = true;

  /// The label.
  final Widget label;

  /// Called when pressed; null disables it. The sheet stays open unless you
  /// close it.
  final VoidCallback? onPressed;

  /// Whether it is the main button, in the accent colour.
  final bool isDefaultAction;

  final bool _dismisses;
}

/// The buttons at the bottom of a page in a [MinimalSheetPage]: pass it as the
/// `footer` of its [MinimalScaffold]. A [MinimalBottomSheet] has them already.
///
/// ```dart
/// MinimalScaffold(topBar: const MinimalAppBar(title: 'New habit'), footer: MinimalSheetFooter(accessory: MinimalSwitch(value: another, onChanged: setAnother, label: Text('Create another'), showLabel: true), leading: const MinimalSheetAction.cancel(Text('Cancel')), trailing: MinimalSheetAction(Text('Create habit'), onPressed: create, isDefaultAction: true)), body: form)
/// ```
class MinimalSheetFooter extends StatelessWidget {
  /// A row with [accessory], [leading] and [trailing].
  const MinimalSheetFooter({
    super.key,
    this.accessory,
    this.leading,
    this.trailing,
  });

  /// Something at the start, such as a switch.
  final Widget? accessory;

  /// The second button, such as one to cancel.
  final MinimalSheetAction? leading;

  /// The main button.
  final MinimalSheetAction? trailing;

  @override
  Widget build(BuildContext context) {
    final leading = this.leading;
    final trailing = this.trailing;
    Widget action(MinimalSheetAction a) => MinimalButton(
      variant: a.isDefaultAction
          ? MinimalButtonVariant.primary
          : MinimalButtonVariant.secondary,
      onPressed: a._dismisses ? () => rawCloseRoute(context) : a.onPressed,
      child: a.label,
    );
    return _footer(
      accessory: accessory,
      // Two long labels at a large text scale stack, one width, the
      // confirming one on top.
      actions: RawActionBar(
        spacing: MinimalSpacing.s8,
        overflowSpacing: MinimalSpacing.s8,
        children: [
          if (leading != null) action(leading),
          if (trailing != null) action(trailing),
        ],
      ),
    );
  }

  /// [accessory] at the start and [actions] at the end, below each other when
  /// there is no room.
  static Widget _footer({required Widget? accessory, required Widget actions}) {
    if (accessory == null) {
      return Align(alignment: AlignmentDirectional.centerEnd, child: actions);
    }
    return _FooterLine(children: [accessory, actions]);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<MinimalSheetAction>(
          'leading',
          leading,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MinimalSheetAction>(
          'trailing',
          trailing,
          defaultValue: null,
        ),
      );
  }
}

/// A sheet from the bottom of the screen, with a title and up to two buttons.
/// Open it with [showMinimalBottomSheet]. For a whole page in a sheet use a
/// [MinimalSheetPage].
///
/// ```dart
/// MinimalBottomSheet(title: Text('New habit'), subtitle: Text('Habits'), floating: true, trailing: MinimalSheetAction(Text('Create habit'), onPressed: create, isDefaultAction: true), child: form)
/// ```
class MinimalBottomSheet extends StatelessWidget {
  /// A sheet with [child].
  const MinimalBottomSheet({
    super.key,
    this.title,
    this.subtitle,
    required this.child,
    this.safe = false,
    this.floating = false,
    this.closable = true,
    this.leading,
    this.trailing,
    this.accessory,
    this.style,
  }) : _below = 0;

  // The card a route raises: what it holds ends [_below] above the card's own
  // bottom at the least, clear of a phone's home bar.
  const MinimalBottomSheet._raised({
    this.title,
    this.subtitle,
    required this.child,
    this.safe = false,
    this.floating = false,
    this.leading,
    this.trailing,
    this.accessory,
    required this._below,
  }) : closable = true,
       style = null;

  final double _below;

  /// The title.
  final Widget? title;

  /// A text before the title, such as the name of a project.
  final Widget? subtitle;

  /// What it holds.
  final Widget child;

  /// Whether it keeps clear of the bar at the bottom of a phone, for a sheet
  /// that reaches the edge.
  final bool safe;

  /// Whether there is a gap around it. Otherwise it reaches the edges of the
  /// screen.
  final bool floating;

  /// Whether it has a close button.
  final bool closable;

  /// The second button, such as one to cancel.
  final MinimalSheetAction? leading;

  /// The main button.
  final MinimalSheetAction? trailing;

  /// Something at the bottom before the buttons, such as a switch.
  final Widget? accessory;

  /// Its style, over [MinimalComponentThemes.bottomSheet]. `padding` is around
  /// [child].
  ///
  /// Doesn't use `foregroundColor`, `textStyle`, `iconSize`, `overlayColor` and
  /// `tapTargetSize`.
  final MinimalStyle? style;

  /// The shape of a sheet with [style]. When [floating] is false, only its top
  /// corners are round.
  static OutlinedBorder shapeOf(
    MinimalThemeData t, {
    required bool floating,
    MinimalStyle? style,
  }) {
    final so = RawStyleOf([style, t.components.bottomSheet], const {});
    // A style's own corners: all four on a floating card, the top two on a
    // drawer, whose foot stands square on the screen's edge.
    final held = so.heldCorners(t, RawCorner.large);
    if (held != null) {
      return t.shapeScheme.corners.borderOf(
        floating
            ? held
            : RawCorners(topStart: held.topStart, topEnd: held.topEnd),
      );
    }
    final shape = so.shape ?? so.radiusOutline(t) ?? t.shapes.large;
    return floating ? shape : _topOnly(shape);
  }

  /// The background, the border and the shadow of a sheet with [style].
  static Decoration card(
    MinimalThemeData t, {
    required bool floating,
    MinimalStyle? style,
  }) {
    final so = RawStyleOf([style, t.components.bottomSheet], const {});
    return minimalFrame(
      shapeOf(t, floating: floating, style: style),
      fill: so.backgroundColor ?? t.card,
      side: so.borderSide(t.border, t.borderWidth),
      shadows: so.lift(t, t.shadowLg),
    );
  }

  /// [child] in the card of a sheet with [style], for a sheet of your own.
  static Widget frame(
    MinimalThemeData t, {
    required bool floating,
    required Widget child,
    MinimalStyle? style,
  }) => DecoratedBox(
    decoration: card(t, floating: floating, style: style),
    child: minimalClip(
      shapeOf(t, floating: floating, style: style),
      child: MinimalBackgroundFill(
        fill:
            RawStyleOf([
              style,
              t.components.bottomSheet,
            ], const {}).backgroundColor ??
            t.card,
        child: child,
      ),
    ),
  );

  /// [shape] with square corners at the bottom.
  static OutlinedBorder _topOnly(OutlinedBorder shape) {
    BorderRadius top(BorderRadiusGeometry r) {
      final c = r.resolve(TextDirection.ltr);
      return BorderRadius.only(topLeft: c.topLeft, topRight: c.topRight);
    }

    return switch (shape) {
      final RoundedRectangleBorder s => s.copyWith(
        borderRadius: top(s.borderRadius),
      ),
      final BeveledRectangleBorder s => s.copyWith(
        borderRadius: top(s.borderRadius),
      ),
      final ContinuousRectangleBorder s => s.copyWith(
        borderRadius: top(s.borderRadius),
      ),
      final RoundedSuperellipseBorder s => s.copyWith(
        borderRadius: top(s.borderRadius),
      ),
      final RawCornerBorder s => s.copyWith(borderRadius: top(s.borderRadius)),
      _ => shape,
    };
  }

  /// The animation for a sheet opened with Material's `showModalBottomSheet`,
  /// as its `sheetAnimationStyle`. Minimal's own sheets don't need it.
  static const AnimationStyle motion = AnimationStyle(
    duration: MinimalChromeMetrics.sheetIn,
    curve: Curves.easeOutCubic,
    reverseDuration: MinimalChromeMetrics.sheetOut,
    reverseCurve: Curves.easeInCubic,
  );

  /// [motion], or no animation when the device reduces motion.
  static AnimationStyle motionOf(BuildContext context) =>
      context.minimalStill ? AnimationStyle.noAnimation : motion;

  /// The gap below a sheet that is [floating]: as at its sides, or above the
  /// buttons of an Android phone.
  static double bottomGap(BuildContext context) {
    final system = MediaQuery.paddingOf(context).bottom;
    return system > _swipeHandle ? system : MinimalChromeMetrics.sheetInset;
  }

  // An iPhone keeps 34 for the handle, an Android phone less, and 48 for its
  // three buttons.
  static const double _swipeHandle = 40;

  /// The most the height of a sheet can be.
  static double cap(BuildContext context, {required bool floating}) =>
      MediaQuery.sizeOf(context).height -
      MediaQuery.paddingOf(context).top -
      MinimalChromeMetrics.sheetTopGap -
      (floating ? bottomGap(context) : 0);

  /// The route of a [MinimalSheetPage]. To open a sheet from a button use
  /// [showMinimalBottomSheet].
  ///
  /// In a window at least [dialogFrom] wide it stands in the middle; null keeps
  /// it at the bottom.
  static ModalRoute<T> pageRoute<T>({
    required BuildContext context,
    required WidgetBuilder builder,
    RouteSettings? settings,
    bool floating = true,
    double? dialogFrom = 600,
  }) {
    final t = context.minimalTheme;
    // Measured on the presenting screen, not inside the route.
    final maxHeight = cap(context, floating: floating);
    return RawBottomSheetRoute<T>(
      // Clear of a phone's status bar, and over its navigation bar.
      useSafeArea: true,
      coversNavigationBar: true,
      // No wider than what it shows: a press beside it is one on the page.
      constraints: const BoxConstraints(),
      dialogFrom: dialogFrom,
      motion: const RawMotion.spring(
        dampingRatio: MinimalChromeMetrics.routeDamping,
        stiffness: MinimalChromeMetrics.sheetStiffness,
      ),
      settings: settings,
      barrierColor: t.overlay,
      barrierLabel: MinimalLocalizations.of(context).dismiss,
      builder: (sheetContext, details) => _rising(
        floating: floating,
        dialog: details.isDialog,
        gap: floating ? bottomGap(sheetContext) : 0,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight),
          child: _PageCard(
            floating: floating || details.isDialog,
            child: builder(sheetContext),
          ),
        ),
      ),
    );
  }

  /// Keeps [child] from getting too wide, with a gap around it when [floating].
  /// A [dialog] has its room already.
  static Widget _rising({
    required bool floating,
    required bool dialog,
    required double gap,
    required Widget child,
  }) => ConstrainedBox(
    constraints: widthCap(floating: floating && !dialog),
    child: Padding(
      padding: EdgeInsets.only(
        left: floating && !dialog ? MinimalChromeMetrics.sheetInset : 0,
        right: floating && !dialog ? MinimalChromeMetrics.sheetInset : 0,
        bottom: dialog ? 0 : gap,
      ),
      child: child,
    ),
  );

  /// The most the width of a sheet can be.
  static const double centredWidth = 560;

  /// The most the width of a sheet can be, with the gap around one that is
  /// [floating].
  static BoxConstraints widthCap({required bool floating}) => BoxConstraints(
    maxWidth:
        centredWidth + (floating ? 2 * MinimalChromeMetrics.sheetInset : 0),
  );

  /// Whether [width] is at least [MinimalLayout.expanded].
  @Deprecated('pageRoute stands in the middle by itself, from dialogFrom.')
  static bool centresAt(double width) => width >= MinimalLayout.expanded;

  /// A route for a sheet in the middle of a wide window.
  @Deprecated('pageRoute stands in the middle by itself, from dialogFrom.')
  static Route<T> centredRoute<T>({
    required BuildContext context,
    required WidgetBuilder builder,
    RouteSettings? settings,
  }) {
    final t = context.minimalTheme;
    return MinimalCentredSheetRoute<T>(
      settings: settings,
      barrierColor: t.overlay,
      barrierLabel: MinimalLocalizations.of(context).dismiss,
      builder: (routeContext, details) => AnimatedBuilder(
        animation: details.animation,
        builder: (context, child) => Opacity(
          opacity: details.animation.value.clamp(0.0, 1.0),
          child: child,
        ),
        child: RawAboveKeyboard(
          child: Builder(
            builder: (routeContext) => SafeArea(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(MinimalSpacing.s48),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: centredWidth),
                    child: _PageCard(
                      floating: true,
                      child: builder(routeContext),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final leading = this.leading;
    final trailing = this.trailing;
    final accessory = this.accessory;
    final hasFooter = leading != null || trailing != null || accessory != null;

    final so = RawStyleOf([style, t.components.bottomSheet], const {});
    final body = Padding(
      padding:
          so.paddingIn(context) ??
          const EdgeInsets.symmetric(horizontal: MinimalChromeMetrics.sheetPad),
      child: child,
    );
    // A style's `minimumSize`, `fixedSize` and `maximumSize` hold the
    // card; else it spans what holds it.
    final box = so.boxConstraints();

    // Without buttons the content scrolls down to the border, and the room
    // below it goes with it.
    final foot = math.max(MinimalChromeMetrics.sheetPad, _below);
    // Bounded (a modal card under its cap), the content takes what the
    // header and footer leave and scrolls inside; composed in a scrolling
    // body, the card is simply as tall as it is.
    final column = RawScrollingBody(
      childMayScroll: true,
      minChildHeight: minimalFieldRoom(context),
      top: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox.square(dimension: MinimalSpacing.s4),
          MinimalSheetHeader(
            title: title,
            scope: subtitle,
            close: closable
                ? MinimalIconButton(
                    const MinimalGlyph(RawGlyph.close),
                    semanticLabel: MinimalLocalizations.of(context).close,
                    variant: MinimalIconButtonVariant.ghost,
                    onPressed: () => rawCloseRoute(context),
                  )
                : null,
          ),
        ],
      ),
      bottom: hasFooter
          ? Padding(
              padding: EdgeInsets.fromLTRB(
                MinimalChromeMetrics.sheetPad,
                MinimalSpacing.s16,
                MinimalChromeMetrics.sheetPad,
                math.max(MinimalSpacing.s12, _below),
              ),
              child: Container(
                padding: const EdgeInsets.only(top: MinimalSpacing.s12),
                decoration: BoxDecoration(border: Border(top: t.rule)),
                child: MinimalSheetFooter(
                  accessory: accessory,
                  leading: leading,
                  trailing: trailing,
                ),
              ),
            )
          : null,
      child: hasFooter
          ? body
          : Padding(
              padding: EdgeInsets.only(bottom: foot),
              child: MinimalSheetFoot(room: foot, child: body),
            ),
    );

    // The card's own text default, so text that sets no style reads the
    // same in a sheet route, a page or a gallery.
    return DefaultTextStyle(
      style: minimalMaterialBody(context.minimalTheme),
      child: Container(
        width: double.infinity,
        constraints: box == const BoxConstraints() ? null : box,
        decoration: card(t, floating: floating, style: style),
        child: minimalClip(
          MinimalShapes.inset(
            shapeOf(t, floating: floating, style: style),
            so.borderSide(t.border, t.borderWidth).width,
          ),
          child: SafeArea(top: false, bottom: safe, child: column),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('title', title, defaultValue: null))
      ..add(
        DiagnosticsProperty<Widget>('subtitle', subtitle, defaultValue: null),
      )
      ..add(FlagProperty('safe', value: safe, ifTrue: 'safe'))
      ..add(FlagProperty('floating', value: floating, ifTrue: 'floating'))
      ..add(
        FlagProperty('closable', value: closable, ifFalse: 'closable: false'),
      )
      ..add(
        DiagnosticsProperty<MinimalSheetAction>(
          'leading',
          leading,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MinimalSheetAction>(
          'trailing',
          trailing,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

/// Opens a [MinimalBottomSheet] over the app, such as a short form. A tap
/// outside, a drag, Escape or its button closes it. Returns what it was closed
/// with.
///
/// In a window at least [dialogFrom] wide it stands in the middle; null keeps
/// it at the bottom. With [floating] false it reaches the edges of the screen.
///
/// [subtitle] is a text before the title, such as the name of a project.
/// [trailing] is the main button. [leading] is the second button, such as one
/// to cancel. [accessory] is before the buttons, such as a switch.
///
/// ```dart
/// await showMinimalBottomSheet<void>(context, title: const Text('New habit'), subtitle: const Text('Habits'), trailing: MinimalSheetAction(const Text('Create habit'), onPressed: create, isDefaultAction: true), builder: (context) => form);
/// ```
Future<T?> showMinimalBottomSheet<T>(
  BuildContext context, {
  Widget? title,
  Widget? subtitle,
  required WidgetBuilder builder,
  bool floating = true,
  MinimalSheetAction? leading,
  MinimalSheetAction? trailing,
  Widget? accessory,
  double? dialogFrom = 600,
}) => Navigator.of(context, rootNavigator: true).push(
  minimalBottomSheetRoute<T>(
    context,
    title: title,
    subtitle: subtitle,
    builder: builder,
    floating: floating,
    leading: leading,
    trailing: trailing,
    accessory: accessory,
    dialogFrom: dialogFrom,
  ),
);

/// The route of [showMinimalBottomSheet], for the root navigator. Its name for
/// a screen reader is [semanticLabel], or else the [title].
Route<T> minimalBottomSheetRoute<T>(
  BuildContext context, {
  Widget? title,
  Widget? subtitle,
  required WidgetBuilder builder,
  bool floating = true,
  MinimalSheetAction? leading,
  MinimalSheetAction? trailing,
  Widget? accessory,
  double? dialogFrom = 600,
  String? semanticLabel,
}) {
  final t = context.minimalTheme;
  final maxHeight = MinimalBottomSheet.cap(context, floating: floating);
  // The root navigator may stand above the page's own scopes, so the tokens
  // travel with the sheet.
  final themes = InheritedTheme.capture(
    from: context,
    to: Navigator.of(context, rootNavigator: true).context,
  );
  return RawBottomSheetRoute<T>(
    // Clear of a phone's status bar, and over its navigation bar.
    useSafeArea: true,
    coversNavigationBar: true,
    // No wider than what it shows: a press beside it is one on the page.
    constraints: const BoxConstraints(),
    dialogFrom: dialogFrom,
    motion: const RawMotion.spring(
      dampingRatio: MinimalChromeMetrics.routeDamping,
      stiffness: MinimalChromeMetrics.sheetStiffness,
    ),
    barrierColor: t.overlay,
    barrierLabel: MinimalLocalizations.of(context).dismiss,
    semanticLabel: semanticLabel ?? minimalSlotText(title),
    // The cap applies to the card inside its bottom gap, exactly as
    // [MinimalBottomSheet.pageRoute] applies it, so a shown card and a
    // sheet page of the same content stand the same height. On a wide
    // window the card stands centred, at most
    // [MinimalBottomSheet.centredWidth] wide.
    builder: (sheetContext, details) {
      final gap = floating ? MinimalBottomSheet.bottomGap(sheetContext) : 0.0;
      return themes.wrap(
        MinimalBottomSheet._rising(
          floating: floating,
          dialog: details.isDialog,
          gap: gap,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxHeight),
            child: PrimaryScrollController(
              controller: details.scrollController,
              child: MinimalBottomSheet._raised(
                title: title,
                subtitle: subtitle,
                leading: leading,
                trailing: trailing,
                accessory: accessory,
                floating: floating || details.isDialog,
                safe: !floating && !details.isDialog,
                below: floating && !details.isDialog
                    ? MediaQuery.paddingOf(sheetContext).bottom - gap
                    : 0,
                child: builder(sheetContext),
              ),
            ),
          ),
        ),
      );
    },
  );
}

/// The card around a page in a sheet.
class _PageCard extends StatelessWidget {
  const _PageCard({required this.floating, required this.child});

  final bool floating;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MinimalBottomSheet.frame(
      context.minimalTheme,
      floating: floating,
      child: MediaQuery.removePadding(
        context: context,
        removeTop: true,
        removeBottom: floating,
        child: child,
      ),
    );
  }
}

/// The row of a [MinimalSheetFooter]: on one line, or below each other when
/// there is no room.
class _FooterLine extends MultiChildRenderObjectWidget {
  const _FooterLine({required super.children});

  static const double _gap = MinimalSpacing.s12;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderFooterLine(Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, _RenderFooterLine render) {
    render.textDirection = Directionality.of(context);
  }
}

class _FooterLineParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderFooterLine extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _FooterLineParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _FooterLineParentData> {
  _RenderFooterLine(this._textDirection);

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _FooterLineParentData) {
      child.parentData = _FooterLineParentData();
    }
  }

  @override
  double computeMinIntrinsicWidth(double height) {
    var widest = 0.0;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      widest = math.max(widest, child.getMinIntrinsicWidth(height));
    }
    return widest;
  }

  @override
  double computeMaxIntrinsicWidth(double height) {
    var total = 0.0;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      if (total > 0) total += _FooterLine._gap;
      total += child.getMaxIntrinsicWidth(height);
    }
    return total;
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      _measure(BoxConstraints(maxWidth: width), dry: true).height;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      computeMinIntrinsicHeight(width);

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) =>
      _measure(constraints, dry: true);

  @override
  void performLayout() {
    size = _measure(constraints, dry: false);
  }

  Size _measure(BoxConstraints constraints, {required bool dry}) {
    Size lay(RenderBox child, BoxConstraints c) => dry
        ? child.getDryLayout(c)
        : (child..layout(c, parentUsesSize: true)).size;
    final loose = constraints.loosen();
    final children = <RenderBox>[
      for (var child = firstChild; child != null; child = childAfter(child))
        child,
    ];
    if (children.isEmpty) return constraints.smallest;
    final rtl = _textDirection == TextDirection.rtl;
    final first = children.first, last = children.last;
    // The accessory at its own width; the actions at theirs side by side
    // (their bar, given the room, takes all of it and stands them at its end).
    final lead = lay(first, loose);
    final natural = last.getMaxIntrinsicWidth(double.infinity);
    final together = lead.width + _FooterLine._gap + natural;
    final width = constraints.hasBoundedWidth ? constraints.maxWidth : together;
    if (children.length == 2 && together <= width) {
      final room = width - lead.width - _FooterLine._gap;
      final acts = lay(last, BoxConstraints(maxWidth: room));
      final height = math.max(lead.height, acts.height);
      if (!dry) {
        (first.parentData! as _FooterLineParentData).offset = Offset(
          rtl ? width - lead.width : 0,
          (height - lead.height) / 2,
        );
        (last.parentData! as _FooterLineParentData).offset = Offset(
          rtl ? 0 : width - acts.width,
          (height - acts.height) / 2,
        );
      }
      return constraints.constrain(Size(width, height));
    }
    // Stacked: the accessory keeps the leading edge, the actions under it
    // at the trailing one.
    final sizes = <Size>[lead, for (final c in children.skip(1)) lay(c, loose)];
    final height =
        sizes.fold<double>(0, (sum, s) => sum + s.height) +
        _FooterLine._gap * (sizes.length - 1);
    if (!dry) {
      var y = 0.0;
      for (final (i, child) in children.indexed) {
        final s = sizes[i];
        // The first slot keeps the leading edge, the last the trailing one.
        final x = (i == 0) == !rtl ? 0.0 : width - s.width;
        (child.parentData! as _FooterLineParentData).offset = Offset(x, y);
        y += s.height + _FooterLine._gap;
      }
    }
    return constraints.constrain(Size(width, height));
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}

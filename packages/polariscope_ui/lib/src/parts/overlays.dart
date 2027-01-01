import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/dressed.dart';
import '../icons.dart';
import '../material/moulding.dart';
import '../material/item.dart';
import '../material/relief.dart';
import '../material/surface.dart';
import '../theme/theme.dart';
import '../theme/style.dart';
import 'button.dart';
import 'common.dart';
import 'field_room.dart';
import 'route_theme.dart';

export 'package:ui_core/ui_core.dart' show RawPopoverAlign;

/// The piece of plastic of a tooltip, a popover or a hover card.
class _Plate extends StatelessWidget {
  const _Plate({
    required this.child,
    this.animation,
    this.above = false,
    this.radius,
    this.padding = const EdgeInsets.all(16),
    this.styles = const [],
  });

  /// The content.
  final Widget child;

  /// The styles, the first over the others.
  final List<PolariscopeStyle?> styles;
  final Animation<double>? animation;
  final bool above;
  final double? radius;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) =>
      dressed(context, styles, _build, ground: DressedGround.plate);

  Widget _build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    Widget plate = Moulding(
      mould: Mould(
        ground: c.raised,
        radius: radius ?? theme.shapes.plate,
        plate: true,
      ),
      child: Padding(
        padding:
            RawStyleOf(styles, const {}).padding(Directionality.of(context)) ??
            padding,
        child: DefaultTextStyle.merge(
          style: theme.textTheme.body.copyWith(color: c.ink),
          child: child,
        ),
      ),
    );
    final a = animation;
    if (a != null) {
      plate = SlideTransition(
        position: a.drive(
          Tween(begin: Offset(0, above ? 0.03 : -0.03), end: Offset.zero),
        ),
        child: plate,
      );
    }
    return plate;
  }
}

/// A short text that explains [child]. It appears when a pointer rests on
/// [child], after a long press, and when it has the keyboard's focus.
///
/// ```dart
/// PolariscopeTooltip(
///   message: 'Start a timer',
///   child: PolariscopeIconButton(
///     icon: const PolariscopeIcon(PolariscopeIcons.timer),
///     semanticLabel: 'Timer',
///     onPressed: () {},
///   ),
/// )
/// ```
///
/// {@category Overlays}
class PolariscopeTooltip extends StatelessWidget {
  /// A tooltip for [child]. Give it a [message] or a [richMessage].
  const PolariscopeTooltip({
    super.key,
    this.message,
    this.richMessage,
    required this.child,
    this.style,
  }) : assert(message != null || richMessage != null);

  /// The text. A screen reader reads it too.
  final String? message;

  /// A widget in place of [message]. With both, a screen reader reads
  /// [message].
  final Widget? richMessage;

  /// The control.
  final Widget child;

  /// Its style, over [PolariscopeThemeData.tooltipStyle].
  ///
  /// Uses `backgroundColor`, `foregroundColor`, `textStyle`, `borderRadius` and
  /// `padding`, and [PolariscopeBands] and [PolariscopeEffects].
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    return RawTooltipSemantics(
      child: RawTooltipPlacement(
        placement: const RawPopoverPlacement(
          side: RawPopoverSide.above,
          align: RawPopoverAlign.center,
          gap: 6,
          matchAnchorWidth: false,
          maxWidth: 280,
          preferredExtent: 48,
        ),
        builder: (context, positionDelegate) => RawTooltip(
          semanticsTooltip: message,
          hoverDelay: const Duration(milliseconds: 500),
          positionDelegate: positionDelegate,
          ignorePointer: richMessage == null,
          tooltipBuilder: (context, animation) => RawTooltipContent(
            animation: animation,
            child: ExcludeSemantics(
              excluding: message != null,
              child: _Plate(
                animation: animation,
                above: true,
                radius: theme.shapes.small,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                styles: [style, theme.tooltipStyle],
                child: Builder(
                  builder: (context) {
                    final own = PolariscopeTheme.of(context);
                    return relieved(
                      richMessage ?? Text(message!),
                      own.textTheme.small.copyWith(color: own.colors.ink),
                      maxLines: 4,
                    );
                  },
                ),
              ),
            ),
          ),
          child: RawTooltipFocusTrigger(child: child),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('message', message));
  }
}

RawPopoverPlacement _placementOf(RawPopoverAlign align) => RawPopoverPlacement(
  align: align,
  gap: 8,
  margin: 12,
  matchAnchorWidth: false,
  maxWidth: 360,
  preferredExtent: 240,
);

/// A small window with [content] that opens from a button. A press outside or
/// Escape closes it.
///
/// ```dart
/// PolariscopePopover(
///   semanticLabel: 'Filters',
///   builder: (context, anchor) => PolariscopeButton(
///     onPressed: anchor.toggle,
///     child: const Text('Filters'),
///   ),
///   content: (context, close) => const Text('Only open tasks'),
/// )
/// ```
///
/// {@category Overlays}
class PolariscopePopover extends StatelessWidget {
  /// A popover with [content] for the button that [builder] builds.
  const PolariscopePopover({
    super.key,
    required this.builder,
    required this.content,
    this.semanticLabel,
    this.align = RawPopoverAlign.start,
    this.width = 320,
    this.style,
  });

  /// Builds the button. Call `toggle` of the anchor when it is pressed.
  final Widget Function(BuildContext context, RawOverlayAnchor anchor) builder;

  /// Builds the content. Call `close` to close the popover.
  final Widget Function(BuildContext context, VoidCallback close) content;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Whether its start, middle or end lines up with that of the button. Use
  /// [RawPopoverAlign.end] for a button at the end of a page.
  final RawPopoverAlign align;

  /// The greatest width.
  final double width;

  /// Its style, over [PolariscopeThemeData.popoverStyle].
  ///
  /// Uses `backgroundColor`, `foregroundColor`, `textStyle`, `borderRadius` and
  /// `padding`, and [PolariscopeBands] and [PolariscopeEffects].
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) => RawPopover(
    semanticLabel: semanticLabel,
    placement: _placementOf(align),
    anchorBuilder: builder,
    overlayBuilder: (context, info) => ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: width,
        maxHeight: info.maxSize.height,
      ),
      child: _Plate(
        animation: info.animation,
        above: info.side == RawPopoverSide.above,
        styles: [style, PolariscopeTheme.of(context).popoverStyle],
        child: RawScrollingBody(
          minChildHeight: polariscopeFieldRoom(context),
          child: AppContent.builder(
            builder: (context) => content(context, info.close),
          ),
        ),
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('width', width));
  }
}

/// A card that appears while the pointer rests on [child], or while it has the
/// keyboard's focus, such as more about a person at their name.
///
/// ```dart
/// PolariscopeHoverCard(
///   card: (context) => const Text('Ada Lovelace, analyst'),
///   child: const Text('@ada'),
/// )
/// ```
///
/// {@category Overlays}
class PolariscopeHoverCard extends StatelessWidget {
  /// A hover card for [child].
  const PolariscopeHoverCard({
    super.key,
    required this.card,
    required this.child,
    this.width = 300,
    this.style,
  });

  /// Builds the content of the card.
  final WidgetBuilder card;

  /// The widget that the card is about.
  final Widget child;

  /// The greatest width.
  final double width;

  /// Its style, over [PolariscopeThemeData.popoverStyle], as in
  /// [PolariscopePopover.style].
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) => RawPopover(
    trigger: RawPopoverTrigger.hover,
    focusOnOpen: false,
    placement: _placementOf(RawPopoverAlign.start),
    anchorBuilder: (context, anchor) => child,
    overlayBuilder: (context, info) => ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: width,
        maxHeight: info.maxSize.height,
      ),
      child: _Plate(
        animation: info.animation,
        above: info.side == RawPopoverSide.above,
        styles: [style, PolariscopeTheme.of(context).popoverStyle],
        child: SingleChildScrollView(child: AppContent.builder(builder: card)),
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('width', width));
  }
}

/// Makes a sheet larger than its place, so that its corners at the edge of the
/// screen are outside of it.
class _Overhang extends SingleChildRenderObjectWidget {
  const _Overhang({required this.overhang, super.child});

  final EdgeInsets overhang;

  @override
  _RenderOverhang createRenderObject(BuildContext context) =>
      _RenderOverhang(overhang);

  @override
  void updateRenderObject(BuildContext context, _RenderOverhang renderObject) {
    renderObject.overhang = overhang;
  }
}

class _RenderOverhang extends RenderShiftedBox {
  _RenderOverhang(this._overhang) : super(null);

  EdgeInsets _overhang;
  set overhang(EdgeInsets value) {
    if (value == _overhang) return;
    _overhang = value;
    markNeedsLayout();
  }

  // The child's constraints: the box's, grown by the overhang.
  BoxConstraints _inner(BoxConstraints c) {
    final o = _overhang;
    return BoxConstraints(
      minWidth: c.minWidth + o.horizontal,
      maxWidth: c.maxWidth + o.horizontal,
      minHeight: c.minHeight + o.vertical,
      maxHeight: c.maxHeight + o.vertical,
    );
  }

  // The box's size round a child of [inner] size.
  Size _outer(BoxConstraints c, Size inner) => c.constrain(
    Size(
      math.max(0.0, inner.width - _overhang.horizontal),
      math.max(0.0, inner.height - _overhang.vertical),
    ),
  );

  // The box's extent along one axis, from the child's at [extent] plus the
  // overhang across.
  double _less(
    double extent,
    double across,
    double overhang,
    double Function(double) child,
  ) => math.max(0.0, child(extent + across) - overhang);

  @override
  double computeMinIntrinsicWidth(double height) {
    final box = child;
    return box == null
        ? 0
        : _less(
            height,
            _overhang.vertical,
            _overhang.horizontal,
            box.getMinIntrinsicWidth,
          );
  }

  @override
  double computeMaxIntrinsicWidth(double height) {
    final box = child;
    return box == null
        ? 0
        : _less(
            height,
            _overhang.vertical,
            _overhang.horizontal,
            box.getMaxIntrinsicWidth,
          );
  }

  @override
  double computeMinIntrinsicHeight(double width) {
    final box = child;
    return box == null
        ? 0
        : _less(
            width,
            _overhang.horizontal,
            _overhang.vertical,
            box.getMinIntrinsicHeight,
          );
  }

  @override
  double computeMaxIntrinsicHeight(double width) {
    final box = child;
    return box == null
        ? 0
        : _less(
            width,
            _overhang.horizontal,
            _overhang.vertical,
            box.getMaxIntrinsicHeight,
          );
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final box = child;
    if (box == null) return constraints.smallest;
    return _outer(constraints, box.getDryLayout(_inner(constraints)));
  }

  @override
  void performLayout() {
    final box = child;
    if (box == null) {
      size = constraints.smallest;
      return;
    }
    box.layout(_inner(constraints), parentUsesSize: true);
    size = _outer(constraints, box.size);
    (box.parentData! as BoxParentData).offset = Offset(
      -_overhang.left,
      -_overhang.top,
    );
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) =>
      size.contains(position) &&
      (hitTestChildren(result, position: position) || hitTestSelf(position));
}

/// The handle of a bottom sheet. The user can drag it, or press it to change
/// the height.
class _Grip extends StatelessWidget {
  const _Grip();

  @override
  Widget build(BuildContext context) {
    final c = PolariscopeTheme.of(context).colors;
    return RawBottomSheetDragHandle(
      builder: (context, states) {
        final lit =
            states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.dragged);
        return SizedBox(
          height: 24,
          child: Center(
            child: Container(
              width: 40,
              height: 5,
              decoration: BoxDecoration(
                color: focusedIn(states)
                    ? c.key
                    : lit
                    ? c.inkSoft
                    : c.inkFaint,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// The title of a sheet and its close button.
class _Heading extends StatelessWidget {
  const _Heading({required this.title, required this.onClose});

  final Widget? title;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final heading = title;
    final close = onClose;
    return Row(
      children: [
        Expanded(
          child: heading == null
              ? const SizedBox.shrink()
              : Semantics(
                  header: true,
                  child: relieved(
                    heading,
                    theme.textTheme.title.copyWith(color: theme.colors.ink),
                    maxLines: 2,
                  ),
                ),
        ),
        if (close != null) ...[
          const Gap(8),
          PolariscopeIconButton(
            flat: true,
            small: true,
            icon: const PolariscopeIcon(PolariscopeIcons.close),
            semanticLabel: RawWidgetsLocalizations.of(context).closeButtonLabel,
            onPressed: close,
          ),
        ],
      ],
    );
  }
}

/// The title, content and buttons of a sheet.
Widget _sheetBody(
  BuildContext context, {
  required Widget child,
  required Widget? title,
  required VoidCallback? onClose,
  required List<Widget> footer,
  ScrollController? scrollController,
  bool grip = false,
  bool expand = false,
}) {
  final theme = PolariscopeTheme.of(context);
  return RawScrollingBody(
    controller: scrollController,
    expand: expand,
    minChildHeight: polariscopeFieldRoom(context),
    top: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (grip) const _Grip() else const SizedBox(height: 16),
        if (title != null || onClose != null)
          _Heading(title: title, onClose: onClose),
      ],
    ),
    bottom: footer.isEmpty
        ? null
        : Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Wrap(
              alignment: WrapAlignment.end,
              spacing: 8,
              runSpacing: 8,
              children: AppContent.all(footer),
            ),
          ),
    child: Padding(
      padding: EdgeInsets.only(top: title != null || onClose != null ? 8 : 0),
      child: DefaultTextStyle.merge(
        style: theme.textTheme.body.copyWith(color: theme.colors.ink),
        child: AppContent(child: child),
      ),
    ),
  );
}

/// A sheet at the bottom of the screen with a title, content and buttons. Open
/// it with [showPolariscopeBottomSheet].
///
/// {@category Overlays}
class PolariscopeSheet extends StatelessWidget {
  /// A sheet with [child].
  const PolariscopeSheet({
    super.key,
    required this.child,
    this.title,
    this.footer = const [],
    this.onClose,
    this.scrollController,
    this.style,
  });

  /// The content.
  final Widget child;

  /// The title.
  final Widget? title;

  /// The buttons at the bottom, the main one last.
  final List<Widget> footer;

  /// Called when the close button is pressed; null shows no button.
  final VoidCallback? onClose;

  /// The scroll controller of the content. With that of the route, a drag on
  /// the content can also move the sheet.
  final ScrollController? scrollController;

  /// Its style, over [PolariscopeThemeData.sheetStyle].
  ///
  /// Uses `backgroundColor`, `foregroundColor`, `textStyle` and `borderRadius`,
  /// and [PolariscopeBands] and [PolariscopeEffects].
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) => dressed(
    context,
    [style, PolariscopeTheme.of(context).sheetStyle],
    _build,
    ground: DressedGround.plate,
  );

  Widget _build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final r = radiusOf(
      RawStyleOf([style, theme.sheetStyle], const {}),
      theme.shapes.dialog,
      Directionality.of(context),
    );
    // How far the plate runs on past the screen's foot.
    final dialog = RawBottomSheetRoute.isDialogOf(context);
    final past = dialog ? 0.0 : r;
    return _Overhang(
      overhang: EdgeInsets.only(bottom: past),
      child: Moulding(
        mould: Mould(ground: theme.colors.raised, radius: r, plate: true),
        child: Padding(
          padding: EdgeInsets.fromLTRB(20, 0, 20, past),
          child: SafeArea(
            top: false,
            minimum: const EdgeInsets.only(bottom: 20),
            child: _sheetBody(
              context,
              child: child,
              title: title,
              onClose: onClose,
              footer: footer,
              scrollController: scrollController,
              grip: !dialog,
            ),
          ),
        ),
      ),
    );
  }
}

/// Opens a [PolariscopeSheet] with what [builder] builds, and completes with
/// the value given to [Navigator.pop].
///
/// The user can drag it to each of the [snapSizes], and down to close it. In a
/// window at least [dialogFrom] wide it is a dialog in the middle; null keeps
/// it at the bottom.
///
/// {@category Overlays}
Future<T?> showPolariscopeBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  Widget? title,
  List<Widget> footer = const [],
  String? semanticLabel,
  bool barrierDismissible = true,
  List<double>? snapSizes,
  double maxWidth = 640,
  double? dialogFrom = 600,
}) {
  final theme = PolariscopeTheme.of(context);
  final dressed = polariscopeRouteTheme(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawBottomSheetRoute<T>(
      // Clear of a phone's status bar, and over its navigation bar.
      useSafeArea: true,
      coversNavigationBar: true,
      constraints: BoxConstraints(maxWidth: maxWidth),
      dialogFrom: dialogFrom,
      snapSizes: snapSizes,
      barrierDismissible: barrierDismissible,
      barrierColor: theme.colors.scrim,
      semanticLabel: semanticLabel,
      builder: (context, details) => dressed(
        // Shorter than one of [snapSizes], it stays as high as its content.
        Align(
          alignment: Alignment.bottomCenter,
          heightFactor: 1,
          child: PolariscopeSheet(
            title: title,
            footer: footer,
            onClose: details.close,
            scrollController: details.scrollController,
            child: Builder(builder: builder),
          ),
        ),
      ),
    ),
  );
}

/// A sheet at the side of the window with a title, content and buttons. Open it
/// with [showPolariscopeSideSheet].
///
/// {@category Overlays}
class PolariscopeSideSheet extends StatelessWidget {
  /// A sheet with [child].
  const PolariscopeSideSheet({
    super.key,
    required this.child,
    this.title,
    this.footer = const [],
    this.onClose,
    this.edge = RawSheetEdge.end,
    this.style,
  });

  /// The content.
  final Widget child;

  /// The title.
  final Widget? title;

  /// The buttons at the bottom, the main one last.
  final List<Widget> footer;

  /// Called when the close button is pressed; null shows no button.
  final VoidCallback? onClose;

  /// The side of the window.
  final RawSheetEdge edge;

  /// Its style, over [PolariscopeThemeData.sheetStyle], as in
  /// [PolariscopeSheet.style].
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) => dressed(
    context,
    [style, PolariscopeTheme.of(context).sheetStyle],
    _build,
    ground: DressedGround.plate,
  );

  Widget _build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final direction = Directionality.of(context);
    final r = radiusOf(
      RawStyleOf([style, theme.sheetStyle], const {}),
      theme.shapes.dialog,
      direction,
    );
    final ltr = direction == TextDirection.ltr;
    final atLeft = (edge == RawSheetEdge.start) == ltr;
    return _Overhang(
      overhang: EdgeInsets.only(
        left: atLeft ? r : 0,
        right: atLeft ? 0 : r,
        top: r,
        bottom: r,
      ),
      child: Moulding(
        mould: Mould(ground: theme.colors.raised, radius: r, plate: true),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            atLeft ? r + 20 : 20,
            r,
            atLeft ? 20 : r + 20,
            r,
          ),
          child: SafeArea(
            minimum: const EdgeInsets.only(bottom: 20),
            child: _sheetBody(
              context,
              child: child,
              title: title,
              onClose: onClose,
              footer: footer,
              expand: true,
            ),
          ),
        ),
      ),
    );
  }
}

/// Opens a [PolariscopeSideSheet] with what [builder] builds, and completes
/// with the value given to [Navigator.pop].
///
/// The user can drag it to the side to close it.
///
/// {@category Overlays}
Future<T?> showPolariscopeSideSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  Widget? title,
  List<Widget> footer = const [],
  String? semanticLabel,
  RawSheetEdge edge = RawSheetEdge.end,
  double width = 380,
  bool barrierDismissible = true,
}) {
  final theme = PolariscopeTheme.of(context);
  final dressed = polariscopeRouteTheme(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawSideSheetRoute<T>(
      edge: edge,
      width: width,
      barrierDismissible: barrierDismissible,
      barrierColor: theme.colors.scrim,
      semanticLabel: semanticLabel,
      builder: (context, sheet) => dressed(
        PolariscopeSideSheet(
          title: title,
          footer: footer,
          edge: edge,
          onClose: sheet.close,
          child: Builder(builder: builder),
        ),
      ),
    ),
  );
}

/// An action of a [PolariscopeActionSheet].
///
/// {@category Overlays}
@immutable
class PolariscopeSheetAction {
  /// An action with [label].
  const PolariscopeSheetAction(
    this.label, {
    required this.onPressed,
    this.icon,
    this.isDestructiveAction = false,
  });

  /// The label.
  final String label;

  /// Called when it is pressed. With [showPolariscopeActionSheet] it is called
  /// after the sheet has closed.
  final VoidCallback onPressed;

  /// An icon before the label; null for none.
  final Widget? icon;

  /// Whether the action destroys something, such as deleting. It then has the
  /// colour of errors.
  final bool isDestructiveAction;
}

/// A list of actions at the bottom of the screen, with a Cancel button below
/// it. Open it with [showPolariscopeActionSheet].
///
/// {@category Overlays}
class PolariscopeActionSheet extends StatelessWidget {
  /// A sheet with [actions].
  const PolariscopeActionSheet({
    super.key,
    required this.actions,
    required this.onCancel,
    this.title,
    this.message,
    this.cancelLabel,
    this.style,
  });

  /// The actions, in order.
  final List<PolariscopeSheetAction> actions;

  /// Called when Cancel is pressed.
  final VoidCallback onCancel;

  /// The title.
  final Widget? title;

  /// A text below the title.
  final Widget? message;

  /// The label of the Cancel button; "Cancel" in the app's language when null.
  final Widget? cancelLabel;

  /// Its style, over [PolariscopeThemeData.actionSheetStyle].
  ///
  /// Uses `backgroundColor`, `foregroundColor`, `textStyle` and `borderRadius`,
  /// and [PolariscopeBands] and [PolariscopeEffects].
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) => dressed(
    context,
    [style, PolariscopeTheme.of(context).actionSheetStyle],
    _build,
    ground: DressedGround.plate,
  );

  Widget _build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final head = title;
    final more = message;
    Widget plate(Widget child) => Moulding(
      mould: Mould(ground: c.raised, radius: theme.shapes.dialog, plate: true),
      child: Padding(padding: const EdgeInsets.all(6), child: child),
    );
    return SafeArea(
      top: false,
      // Room at the screen's foot; round a dialog the route leaves it.
      minimum: EdgeInsets.all(RawBottomSheetRoute.isDialogOf(context) ? 0 : 12),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // More choices than fit scroll under the title.
            Flexible(
              child: plate(
                RawScrollingBody(
                  minChildHeight: polariscopeFieldRoom(context),
                  top: head == null && more == null
                      ? null
                      : Padding(
                          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                          child: Column(
                            children: [
                              if (head != null)
                                Semantics(
                                  header: true,
                                  child: relieved(
                                    head,
                                    theme.textTheme.label.copyWith(
                                      color: c.inkSoft,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              if (more != null)
                                relieved(
                                  more,
                                  theme.textTheme.small.copyWith(
                                    color: c.inkSoft,
                                  ),
                                  textAlign: TextAlign.center,
                                  maxLines: 4,
                                ),
                            ],
                          ),
                        ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final a in actions)
                        _SheetRow(
                          label: Text(a.label),
                          icon: a.icon,
                          ink: a.isDestructiveAction ? c.danger : c.ink,
                          onPressed: a.onPressed,
                        ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            plate(
              _SheetRow(
                label: cancelLabel ?? Text(words.cancelButtonLabel),
                ink: c.ink,
                strong: true,
                onPressed: onCancel,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('actions', actions.length));
  }
}

/// A row of an action sheet.
class _SheetRow extends StatelessWidget {
  const _SheetRow({
    required this.label,
    required this.ink,
    required this.onPressed,
    this.icon,
    this.strong = false,
  });

  final Widget label;
  final Widget? icon;
  final Color ink;
  final VoidCallback onPressed;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    return RawButton(
      onPressed: onPressed,
      builder: (context, states, _) {
        return ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: MouldedItem(
            states: states,
            radius: theme.shapes.control,
            inset: 0,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: IconTheme.merge(
                data: IconThemeData(color: ink, size: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (icon != null) ...[icon!, const Gap(10)],
                    Flexible(
                      child: relieved(
                        label,
                        theme.textTheme.body.copyWith(
                          color: ink,
                          fontVariations: [
                            FontVariation.weight(strong ? 620 : 520),
                          ],
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Opens a [PolariscopeActionSheet] with [actions].
///
/// The action that the user chooses is called after the sheet has closed. In a
/// window at least [dialogFrom] wide it is a dialog in the middle; null keeps
/// it at the bottom.
///
/// {@category Overlays}
Future<void> showPolariscopeActionSheet({
  required BuildContext context,
  required List<PolariscopeSheetAction> actions,
  Widget? title,
  Widget? message,
  Widget? cancelLabel,
  String? semanticLabel,
  double? dialogFrom = 600,
}) async {
  final theme = PolariscopeTheme.of(context);
  final dressed = polariscopeRouteTheme(context);
  final chosen = await Navigator.of(context, rootNavigator: true)
      .push<PolariscopeSheetAction>(
        RawBottomSheetRoute<PolariscopeSheetAction>(
          // Clear of a phone's status bar, and over its navigation bar.
          useSafeArea: true,
          coversNavigationBar: true,
          // Its card is at most 480 wide, with 12 at each side.
          constraints: const BoxConstraints(maxWidth: 504),
          dialogFrom: dialogFrom,
          barrierColor: theme.colors.scrim,
          semanticLabel: semanticLabel,
          builder: (context, details) => dressed(
            // The choices hand a drag at their top to the sheet.
            PrimaryScrollController(
              controller: details.scrollController,
              automaticallyInheritForPlatforms: TargetPlatform.values.toSet(),
              child: PolariscopeActionSheet(
                title: title,
                message: message,
                cancelLabel: cancelLabel,
                onCancel: details.close,
                actions: [
                  for (final a in actions)
                    PolariscopeSheetAction(
                      a.label,
                      icon: a.icon,
                      isDestructiveAction: a.isDestructiveAction,
                      onPressed: () => Navigator.of(context).pop(a),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
  chosen?.onPressed();
}

/// A step of a [PolariscopeTour].
///
/// {@category Overlays}
@immutable
class PolariscopeTourStep {
  /// A step with [title] for the widget with the key [target].
  const PolariscopeTourStep({
    this.target,
    required this.title,
    this.body,
    this.semanticLabel,
    this.side = RawPopoverSide.below,
    this.targetInteractive = false,
  });

  /// The key of the widget that the step is about; when null, the card is in
  /// the middle.
  final GlobalKey? target;

  /// The title.
  final Widget title;

  /// A text below the title.
  final Widget? body;

  /// What a screen reader reads for the step.
  final String? semanticLabel;

  /// The side of the target that the card is on, when there is room.
  final RawPopoverSide side;

  /// Whether the target can be used during the step.
  final bool targetInteractive;
}

/// A tour that explains a page step by step. It shows one widget at a time,
/// with a card beside it.
///
/// {@category Overlays}
class PolariscopeTour extends StatelessWidget {
  /// A tour with [steps] over [child].
  const PolariscopeTour({
    super.key,
    required this.steps,
    required this.step,
    required this.onStepChanged,
    required this.child,
    this.onFinish,
    this.onSkip,
    this.style,
  });

  /// The steps, in order.
  final List<PolariscopeTourStep> steps;

  /// The index of the current step; null shows no tour.
  final int? step;

  /// Called with the index of the next step, and with null when the tour ends.
  final ValueChanged<int?> onStepChanged;

  /// The page.
  final Widget child;

  /// Called when the user finishes the last step.
  final VoidCallback? onFinish;

  /// Called when the user skips the rest.
  final VoidCallback? onSkip;

  /// Its style, over [PolariscopeThemeData.tourStyle].
  ///
  /// Uses `backgroundColor`, `foregroundColor`, `textStyle`, `borderRadius` and
  /// `padding`, and [PolariscopeBands] and [PolariscopeEffects].
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    return RawTour(
      steps: [
        for (final s in steps)
          RawTourStep(
            target: s.target,
            semanticLabel: s.semanticLabel,
            placement: RawPopoverPlacement(
              side: s.side,
              align: RawPopoverAlign.start,
              gap: 12,
              margin: 12,
              matchAnchorWidth: false,
              maxWidth: 340,
            ),
            padding: const EdgeInsets.all(6),
            radius: theme.shapes.control,
            targetInteractive: s.targetInteractive,
          ),
      ],
      step: step,
      onStepChanged: onStepChanged,
      onFinish: onFinish,
      onSkip: onSkip,
      motion: const RawMotion.spring(dampingRatio: 1, stiffness: 1400),
      barrierBuilder: (context, hole, radius) => CustomPaint(
        size: Size.infinite,
        painter: _Scrim(theme.colors.scrim, hole, radius),
      ),
      cardBuilder: (context, details) => PolariscopeTheme(
        data: theme,
        child: _TourCard(
          step: steps[details.step],
          details: details,
          styles: [style, theme.tourStyle],
        ),
      ),
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('steps', steps.length))
      ..add(IntProperty('step', step));
  }
}

/// Darkens the page around the [hole].
class _Scrim extends CustomPainter {
  const _Scrim(this.color, this.hole, this.radius);

  final Color color;
  final Rect? hole;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()..addRect(Offset.zero & size);
    final h = hole;
    if (h != null) {
      path
        ..addRRect(RRect.fromRectAndRadius(h, Radius.circular(radius)))
        ..fillType = PathFillType.evenOdd;
    }
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_Scrim old) =>
      old.color != color || old.hole != hole || old.radius != radius;
}

class _TourCard extends StatelessWidget {
  const _TourCard({
    required this.step,
    required this.details,
    required this.styles,
  });

  final List<PolariscopeStyle?> styles;
  final PolariscopeTourStep step;
  final RawTourDetails details;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 340),
    child: _Plate(
      animation: details.animation,
      above: details.side == RawPopoverSide.above,
      styles: styles,
      child: Builder(builder: _content),
    ),
  );

  Widget _content(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final body = step.body;
    final back = details.back;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ReliefText(
          details.stepLabel,
          style: theme.textTheme.caption.copyWith(color: c.inkSoft),
        ),
        const SizedBox(height: 4),
        Semantics(
          header: true,
          child: relieved(
            step.title,
            theme.textTheme.title.copyWith(color: c.ink),
            maxLines: 3,
          ),
        ),
        if (body != null) ...[
          const SizedBox(height: 6),
          relieved(
            body,
            theme.textTheme.body.copyWith(color: c.inkSoft),
            maxLines: 8,
          ),
        ],
        const SizedBox(height: 16),
        Wrap(
          alignment: WrapAlignment.end,
          spacing: 8,
          runSpacing: 8,
          children: [
            if (!details.isLast)
              PolariscopeButton.text(
                onPressed: details.skip,
                child: Text(words.tourSkipButtonLabel),
              ),
            if (back != null)
              PolariscopeButton(
                key: const ValueKey('back'),
                onPressed: back,
                child: Text(words.backButtonTooltip),
              ),
            PolariscopeButton.primary(
              // Keyed, so that it keeps the focus as Back comes before it.
              key: const ValueKey('next'),
              autofocus: true,
              onPressed: details.next,
              child: Text(
                details.isLast
                    ? words.doneButtonLabel
                    : words.tourNextButtonLabel,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

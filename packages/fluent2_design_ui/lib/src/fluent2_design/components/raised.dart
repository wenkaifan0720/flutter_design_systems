// What rises over the page, by the names every look shares: the dialog, the side and bottom sheets, the action sheet,
// the popover (on ui_core's RawPopover and RawSideSheetRoute), and the menu's opener.
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../parts/sizes.dart';
import '../chrome_metrics.dart';
import '../icons.dart';
import '../parts/measure.dart';
import '../parts/route_motion.dart';
import '../theme.dart';
import 'button/button.dart';
import 'dialog/dialog.dart';
import 'divider/divider.dart';
import 'host.dart';
import 'menu/menu.dart';
import 'popover/popover.dart';
import 'pressable/pressable.dart';
import 'sheet.dart';

import '../styled.dart';
import 'icon/icon.dart';
import '../parts/words.dart';

/// Raises the [Fluent2Dialog] [builder] makes over the whole app; completes
/// with what it pops with, null when the overlay is tapped or Escape pressed.
/// The way to raise a dialog: [Fluent2Dialog.confirm] is its short form for
/// a yes-or-no question (`danger: true` for a delete), and
/// [Fluent2Dialog.show] the same route this calls. With [isAlert] a screen
/// reader hears an alert dialog.
///
/// ```dart
/// showFluent2Dialog<bool>(context, builder: (context) => Fluent2Dialog(title: Text('Delete Q3 plan.docx?'), message: Text('It moves to the recycle bin for 30 days.'), actions: [cancel, delete]))
/// ```
Future<T?> showFluent2Dialog<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool isAlert = false,
}) => Fluent2Dialog.show<T>(context, builder, isAlert: isAlert);

/// Raises the [Fluent2Sheet] [builder] makes at the window's [edge], [width]
/// wide (never closer than 56 to the far side), over the overlay, sliding in
/// on ui_core's spring (settling in Fluent's `durationGentle`; a drag let go
/// settles at its speed). The builder gets the sheet's close. Escape, a press
/// on the overlay or a drag to its edge closes it and the focus goes back
/// where it was.
///
/// ```dart
/// showFluent2Sheet<void>(context, builder: (context, close) => Fluent2Sheet(title: Text('Filters'), onClose: close, child: filters))
/// ```
Future<T?> showFluent2Sheet<T>(
  BuildContext context, {
  required Widget Function(BuildContext context, VoidCallback close) builder,
  RawSheetEdge edge = RawSheetEdge.end,
  double width = Fluent2ChromeMetrics.drawerWidth,
}) {
  final t = context.fluent2Theme;
  final navigator = Fluent2Host.navigatorOf(context);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  return navigator.push<T>(
    RawSideSheetRoute<T>(
      motion: const RawMotion.spring(
        dampingRatio: Fluent2Motion.springDamping,
        stiffness: Fluent2Motion.springGentle,
      ),
      edge: edge,
      width: width,
      barrierColor: t.overlay,
      barrierLabel: RawWidgetsLocalizations.of(context)
          .modalBarrierDismissLabel,
      builder: (inner, sheet) => themes.wrap(
        RawRoutePresentationScope(
          presentation: RawRoutePresentation.sheet,
          child: builder(inner, sheet.close),
        ),
      ),
    ),
  );
}

/// Fluent 2's bottom sheet: the surface rising off the bottom edge in
/// `shadow28`, its top corners 8, the handle over its optional [title] with
/// the dismiss beside it when [onClose] is set, [child] scrolling once it
/// outgrows the sheet, and the [actions] at its foot. [showFluent2BottomSheet]
/// raises one.
///
/// ```dart
/// Fluent2BottomSheet(title: Text('Share'), onClose: close, child: people, actions: [Fluent2Button(appearance: Fluent2ButtonAppearance.primary, onPressed: send, child: Text('Send'))])
/// ```
class Fluent2BottomSheet extends StatelessWidget {
  /// A bottom sheet holding [child].
  const Fluent2BottomSheet({
    super.key,
    required this.child,
    this.title,
    this.actions = const [],
    this.onClose,
    this.style,
  });

  /// What it holds.
  final Widget child;

  /// This sheet's own look, slot by slot, over the bottom sheet theme
  /// ([Fluent2ThemeData.bottomSheetTheme]): the slots [Fluent2SheetCard]
  /// names.
  ///
  /// Reads only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `padding`, `minimumSize`, `maximumSize`, `fixedSize`, `depth` and
  /// `shadows`.
  final Fluent2Style? style;

  /// Its head; null draws only the handle.
  final Widget? title;

  /// The acts at its foot, the primary last.
  final List<Widget> actions;

  /// What the dismiss does; null draws no dismiss.
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final head = title;
    final close = onClose;
    final look = Fluent2StyleOf([
      style,
      context.fluent2Theme.bottomSheetTheme,
    ], const {});
    return _sheetWidth(
      context,
      fluent2Constraints(
        look,
        maxWidth: Fluent2ChromeMetrics.dialogWidth,
      ).maxWidth,
      fluent2Sized(
        look,
        Fluent2SheetCard.bottom(
          style: style,
          child: SafeArea(
            top: false,
            child: Padding(
              padding:
                  look.padding(Directionality.of(context)) ??
                  const EdgeInsets.fromLTRB(
                    Fluent2ChromeMetrics.sheetSide,
                    Fluent2ChromeMetrics.sheetTop,
                    Fluent2ChromeMetrics.sheetSide,
                    Fluent2ChromeMetrics.sheetBottom,
                  ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Fluent2SheetHandle(),
                  if (head != null) ...[
                    Fluent2SheetHead(
                      title: head,
                      close: close == null
                          ? null
                          : Fluent2IconButton(
                              const Fluent2Icon(Fluent2Icons.dismiss),
                              semanticLabel: RawWidgetsLocalizations.of(context)
                                  .closeButtonLabel,
                              onPressed: close,
                            ),
                    ),
                    const SizedBox(height: Fluent2ChromeMetrics.sheetBodyGap),
                  ],
                  Flexible(child: SingleChildScrollView(child: child)),
                  if (actions.isNotEmpty) ...[
                    const SizedBox(
                      height: Fluent2ChromeMetrics.dialogActionsGap,
                    ),
                    Fluent2SheetShell.footOf(actions),
                  ],
                ],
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
      ..add(fluent2WidgetProperty('title', title, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback?>.has('onClose', onClose))
      ..add(
        DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
      );
  }
}

/// A sheet laid in a page from 600 ([fluent2Roomy]): at most [maxWidth]
/// (Fluent's dialog for a bottom sheet, a menu's 320 for an action sheet),
/// at the page's start; the sheet's route, which holds it to the dialog's
/// width, centres it. On a phone it runs the width.
Widget _sheetWidth(BuildContext context, double maxWidth, Widget sheet) =>
    !fluent2Roomy(context)
    ? sheet
    : Align(
        alignment: AlignmentDirectional.topStart,
        widthFactor: 1,
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: sheet,
        ),
      );

/// Raises what [builder] makes (a [Fluent2BottomSheet], usually) off the
/// bottom edge over the overlay, at most 600 wide; completes with what it pops
/// with, null when it is dismissed. It is ui_core's bottom sheet
/// (`RawBottomSheetRoute`): it rises on a spring that settles in Fluent's
/// `durationGentle`, rides above the keyboard, follows a drag (a
/// [Fluent2BottomSheet]'s words, scrolled to their top, hand the drag on) and
/// closes when let go low or flung down; focus goes back to what raised it.
///
/// ```dart
/// showFluent2BottomSheet<void>(context, builder: (context) => Fluent2BottomSheet(title: Text('Share'), onClose: () => Navigator.of(context).pop(), child: people))
/// ```
Future<T?> showFluent2BottomSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) {
  final t = context.fluent2Theme;
  final navigator = Fluent2Host.navigatorOf(context);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  return navigator.push<T>(
    RawBottomSheetRoute<T>(
      motion: const RawMotion.spring(
        dampingRatio: Fluent2Motion.springDamping,
        stiffness: Fluent2Motion.springGentle,
      ),
      barrierLabel: RawWidgetsLocalizations.of(context)
          .modalBarrierDismissLabel,
      barrierColor: t.overlay,
      builder: (sheetContext, details) => themes.wrap(
        fluent2BottomSheetPlace(
          maxHeight: Fluent2Sheet.maxHeight(context),
          child: PrimaryScrollController(
            controller: details.scrollController,
            child: RawRoutePresentationScope(
              presentation: RawRoutePresentation.sheet,
              child: builder(sheetContext),
            ),
          ),
        ),
      ),
    ),
  );
}

/// One act of a [Fluent2ActionSheet].
///
/// ```dart
/// Fluent2ActionSheetAction('delete', 'Delete', icon: Fluent2Icon(Fluent2Icons.delete), destructive: true)
/// ```
@immutable
class Fluent2ActionSheetAction<T> {
  /// An act that answers [value] when chosen.
  const Fluent2ActionSheetAction(
    this.value,
    this.label, {
    this.labelWidget,
    this.icon,
    this.destructive = false,
    this.enabled = true,
  });

  /// What choosing it answers.
  final T value;

  /// Its text.
  final String label;

  /// [label] as a widget of the app's own, drawn in its place; [label]
  /// still names it (for a screen reader, search and type-ahead).
  final Widget? labelWidget;

  /// The glyph before the text.
  final Widget? icon;

  /// A loss: its text takes the danger text colour.
  final bool destructive;

  /// False: it can't be chosen.
  final bool enabled;
}

/// A short list of acts up from the foot of the page, on Fluent 2's bottom
/// sheet: an optional [title] and [message], each act a row the height of a
/// phone's menu row, the way out apart under a hairline. Each row is the
/// menu's own surface. [showFluent2ActionSheet] raises one and answers the
/// chosen value.
///
/// ```dart
/// Fluent2ActionSheet(title: Text('Q3 plan.docx'), actions: const [Fluent2ActionSheetAction('move', 'Move')], onSelected: act)
/// ```
class Fluent2ActionSheet<T> extends StatelessWidget {
  /// An action sheet of [actions].
  const Fluent2ActionSheet({
    this.style,
    super.key,
    required this.actions,
    required this.onSelected,
    this.title,
    this.message,
    this.onCancel,
    this.cancelLabel,
  });

  /// The acts, in order.
  final List<Fluent2ActionSheetAction<T>> actions;

  /// Told the chosen act's value.
  final ValueChanged<T> onSelected;

  /// Over the acts.
  final Widget? title;

  /// Under the title.
  final Widget? message;

  /// The way out, under the acts; null leaves it out.
  final VoidCallback? onCancel;

  /// The way out's words; null is [RawWidgetsLocalizations.cancelButtonLabel].
  final Widget? cancelLabel;

  /// How it looks over its component theme
  /// ([Fluent2ComponentThemes.actionSheet]): a plate, border, outline, padding and
  /// least size round the whole part, and the text colour of the text and icons it
  /// leaves unstyled ([Fluent2Styled]).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize` and `tapTargetSize`.
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [style, context.fluent2Theme.components.actionSheet],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.fluent2Theme;
    final cancel = onCancel;
    final heading = title;
    final body = message;
    Widget row(
      String label,
      VoidCallback? onPressed, {
      Widget? content,
      Widget? icon,
      bool danger = false,
      bool emphasis = false,
    }) => Fluent2Pressable(
      onPressed: onPressed,
      semanticLabel: label,
      builder: (context, states) => Fluent2MenuRowSurface(
        content: content,
        label: label,
        states: states,
        icon: icon,
        danger: danger,
        emphasis: emphasis,
      ),
    );
    // From 600 it stands as an iPad's action sheet does, a card at most 320
    // wide (at the start of a page; the sheet's route centres it); its rows
    // are a menu's, not a page's.
    final sheet = Semantics(
      scopesRoute: true,
      explicitChildNodes: true,
      child: Fluent2SheetCard.bottom(
        child: SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              t.spacing.s,
              Fluent2ChromeMetrics.sheetTop,
              t.spacing.s,
              t.spacing.s,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Fluent2SheetHandle(),
                if (heading != null || body != null)
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      t.spacing.s,
                      t.spacing.xs,
                      t.spacing.s,
                      t.spacing.s,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: t.spacing.xxs,
                      children: [
                        if (heading != null)
                          Semantics(
                            header: true,
                            child: fluent2Text(heading, style: t.body1Strong),
                          ),
                        if (body != null)
                          fluent2Text(
                            body,
                            style: t.caption1.c(t.textSecondary),
                          ),
                      ],
                    ),
                  ),
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final a in actions)
                          row(
                            a.label,
                            a.enabled ? () => onSelected(a.value) : null,
                            content: a.labelWidget,
                            icon: a.icon,
                            danger: a.destructive,
                          ),
                      ],
                    ),
                  ),
                ),
                if (cancel != null) ...[
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: t.spacing.xs),
                    child: const Fluent2Divider(),
                  ),
                  row(
                    fluent2PlainText(cancelLabel) ??
                        RawWidgetsLocalizations.of(context).cancelButtonLabel,
                    cancel,
                    content: cancelLabel,
                    emphasis: true,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
    return _sheetWidth(context, fluent2ControlMax, sheet);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(IterableProperty<Fluent2ActionSheetAction<T>>('actions', actions))
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onSelected', onSelected))
      ..add(fluent2WidgetProperty('title', title, defaultValue: null))
      ..add(fluent2WidgetProperty('message', message, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback?>.has('onCancel', onCancel))
      ..add(
        fluent2WidgetProperty('cancelLabel', cancelLabel, defaultValue: null),
      );
  }
}

/// Raises a [Fluent2ActionSheet] of [actions] off the bottom edge; answers the
/// chosen value, or null on the way out, Escape or the overlay.
///
/// ```dart
/// final act = await showFluent2ActionSheet<String>(context, actions: const [Fluent2ActionSheetAction('delete', 'Delete', destructive: true)]);
/// ```
Future<T?> showFluent2ActionSheet<T>(
  BuildContext context, {
  required List<Fluent2ActionSheetAction<T>> actions,
  String? title,
  String? message,
  String? cancelLabel,
}) => showFluent2BottomSheet<T>(
  context,
  builder: (sheetContext) => Fluent2ActionSheet<T>(
    actions: actions,
    title: title == null ? null : Text(title),
    message: message == null ? null : Text(message),
    cancelLabel: cancelLabel == null ? null : Text(cancelLabel),
    onSelected: (value) => Navigator.of(sheetContext).pop(value),
    onCancel: () => Navigator.of(sheetContext).pop(),
  ),
);

/// The surface's rise: a fade and 8 of travel from the side it opens on, by
/// the overlay's spring.
Widget _rise(RawPopoverInfo info, Widget child) => AnimatedBuilder(
  animation: info.animation,
  builder: (context, surface) {
    final p = info.animation.value.clamp(0.0, 1.0);
    final d = (1 - p) * Fluent2Spacing.s;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Opacity(
      opacity: p,
      child: Transform.translate(
        offset: switch (info.side) {
          RawPopoverSide.below => Offset(0, -d),
          RawPopoverSide.above => Offset(0, d),
          RawPopoverSide.start => Offset(rtl ? -d : d, 0),
          RawPopoverSide.end => Offset(rtl ? d : -d, 0),
        },
        child: surface,
      ),
    );
  },
  child: child,
);

/// Words or a small form on Fluent's flyout beside its trigger, opened and
/// closed by a press. Escape, a press outside and Tab out close it, and the
/// focus goes back to the trigger. [Fluent2Flyout.show] raises a flyout from
/// code with no trigger of its own.
///
/// With [openOnHover] it is Fluent's hover card (v9's `openOnHover`): it
/// opens while the pointer rests on the trigger, while the keyboard focuses
/// it or on a long press, leaves focus on the trigger, and closes
/// [mouseLeaveDelay] after the pointer leaves both, so the pointer can
/// travel into it (more about a person over their name).
///
/// A neutral popover is the menu's surface: its fill, text colour and stroke follow
/// the menu theme ([Fluent2ThemeData.menuTheme]) where that sets them.
///
/// ```dart
/// Fluent2Popover(semanticLabel: 'Sharing', trigger: (context, toggle) => Fluent2Button(onPressed: toggle, child: Text('Share')), content: const Text('Shared with 4 people'))
/// ```
class Fluent2Popover extends StatelessWidget {
  /// A popover opened by what [trigger] builds.
  const Fluent2Popover({
    this.style,
    super.key,
    required this.semanticLabel,
    required this.trigger,
    required this.content,
    this.side = RawPopoverSide.below,
    this.align = RawPopoverAlign.start,
    this.width = 288,
    this.appearance = Fluent2FlyoutAppearance.neutral,
    this.size = Fluent2FlyoutSize.medium,
    this.openOnHover = false,
    this.mouseLeaveDelay = const Duration(milliseconds: 500),
  });

  /// Fluent's tooltip delay, which a hover card waits before it opens.
  static const Duration hoverOpenDelay = Duration(milliseconds: 250);

  /// The popover's name, read as it opens.
  final String semanticLabel;

  /// Builds the control that opens it: call `toggle` from its press.
  final Widget Function(BuildContext context, VoidCallback toggle) trigger;

  /// What it holds.
  final Widget content;

  /// The side of the trigger it opens on; it flips where there's no space.
  final RawPopoverSide side;

  /// How it lines up with the trigger along that side.
  final RawPopoverAlign align;

  /// Its width, never wider than the window leaves.
  final double width;

  /// Fluent's surface: neutral, brand or inverted.
  final Fluent2FlyoutAppearance appearance;

  /// Its padding, Fluent's `size`.
  final Fluent2FlyoutSize size;

  /// Whether a resting pointer, keyboard focus or a long press on the
  /// trigger opens it (a hover card), rather than a press.
  final bool openOnHover;

  /// How long a hover card stays once the pointer leaves the trigger and
  /// the card, Fluent's `mouseLeaveDelay`.
  final Duration mouseLeaveDelay;

  /// How it looks over its component theme
  /// ([Fluent2ComponentThemes.popover]): a plate, border, outline, padding and
  /// least size round the whole part, and the text colour of the text and icons it
  /// leaves unstyled ([Fluent2Styled]).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize` and `tapTargetSize`.
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [style, context.fluent2Theme.components.popover],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) => RawPopover(
    semanticLabel: semanticLabel,
    trigger: openOnHover ? RawPopoverTrigger.hover : RawPopoverTrigger.press,
    // A hover card leaves focus where it was.
    focusOnOpen: !openOnHover,
    hoverOpenDelay: hoverOpenDelay,
    hoverCloseDelay: mouseLeaveDelay,
    // Fluent's popover keeps its own width under a wide trigger.
    placement: RawPopoverPlacement(
      side: side,
      align: align,
      gap: Fluent2Spacing.xs,
      matchAnchorWidth: false,
    ),
    anchorBuilder: (context, anchor) => Semantics(
      expanded: anchor.isOpen,
      child: trigger(context, anchor.toggle),
    ),
    overlayBuilder: (context, info) {
      final w = math.min(width, info.maxSize.width);
      return _rise(
        info,
        ConstrainedBox(
          constraints: BoxConstraints(maxHeight: info.maxSize.height),
          child: Fluent2Flyout(
            appearance: appearance,
            size: size,
            minWidth: w,
            maxWidth: w,
            child: SingleChildScrollView(child: content),
          ),
        ),
      );
    },
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(
        ObjectFlagProperty<
          Widget Function(BuildContext context, VoidCallback toggle)
        >.has('trigger', trigger),
      )
      ..add(
        DiagnosticsProperty<RawPopoverSide>(
          'side',
          side,
          defaultValue: RawPopoverSide.below,
        ),
      )
      ..add(
        DiagnosticsProperty<RawPopoverAlign>(
          'align',
          align,
          defaultValue: RawPopoverAlign.start,
        ),
      )
      ..add(DoubleProperty('width', width, defaultValue: 288))
      ..add(
        EnumProperty<Fluent2FlyoutAppearance>(
          'appearance',
          appearance,
          defaultValue: Fluent2FlyoutAppearance.neutral,
        ),
      )
      ..add(
        EnumProperty<Fluent2FlyoutSize>(
          'size',
          size,
          defaultValue: Fluent2FlyoutSize.medium,
        ),
      )
      ..add(
        FlagProperty('openOnHover', value: openOnHover, ifTrue: 'openOnHover'),
      )
      ..add(
        DiagnosticsProperty<Duration>(
          'mouseLeaveDelay',
          mouseLeaveDelay,
          defaultValue: const Duration(milliseconds: 500),
        ),
      );
  }
}

/// Opens a [Fluent2Menu] of [items] under the control [context] belongs to (a
/// [Builder] round it) over the whole app; [anchor] widens the box it drops
/// from. Completes with the value chosen, or null when it is dismissed.
///
/// ```dart
/// final picked = await showFluent2Menu<String>(context, items: const [Fluent2MenuItem('rename', 'Rename')]);
/// ```
Future<T?> showFluent2Menu<T>(
  BuildContext context, {
  required List<Fluent2MenuItem<T>> items,
  BuildContext? anchor,
  String? title,
  String? semanticLabel,
}) => Fluent2Menu.show<T>(
  context,
  items: items,
  anchor: anchor,
  title: title,
  semanticLabel: semanticLabel,
);

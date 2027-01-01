// What rises over the page, by the names every look shares: the dialog, the side and bottom sheets, the action sheet,
// the popover (on ui_core's RawPopover and RawSideSheetRoute), and the menu's opener.
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../parts/field_room.dart';
import '../parts/sizes.dart';
import '../chrome_metrics.dart';
import '../icons.dart';
import '../parts/measure.dart';
import '../parts/rise.dart';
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

/// Opens a [Fluent2Dialog] over the app and returns what it is closed with;
/// null when the user closes it another way.
///
/// For a question with two answers, [Fluent2Dialog.confirm] is shorter. Set
/// [isAlert] for a warning, so that a screen reader says so.
///
/// ```dart
/// showFluent2Dialog<bool>(context, builder: (context) => Fluent2Dialog(title: Text('Delete Q3 plan.docx?'), message: Text('It moves to the recycle bin for 30 days.'), actions: [cancel, delete]))
/// ```
Future<T?> showFluent2Dialog<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool isAlert = false,
}) => Fluent2Dialog.show<T>(context, builder, isAlert: isAlert);

/// Opens a panel at the side of the window and returns what it is closed with;
/// null when the user closes it another way.
///
/// [builder] gets a function that closes it. It is [width] wide, less in a
/// narrow window.
///
/// [edge] is the side of the window it is at.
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

/// A sheet at the bottom of the screen, with an optional title and buttons.
/// Open it with [showFluent2BottomSheet].
///
/// ```dart
/// Fluent2BottomSheet(title: Text('Share'), onClose: close, child: people, actions: [Fluent2Button(appearance: Fluent2ButtonAppearance.primary, onPressed: send, child: Text('Send'))])
/// ```
class Fluent2BottomSheet extends StatelessWidget {
  /// A bottom sheet with [child].
  const Fluent2BottomSheet({
    super.key,
    required this.child,
    this.title,
    this.actions = const [],
    this.onClose,
    this.style,
  });

  /// The content. It scrolls when it is too tall.
  final Widget child;

  /// Its style, over [Fluent2ThemeData.bottomSheetTheme].
  ///
  /// Doesn't use `foreground`, `textStyle`, `iconSize` and `tapTargetSize`.
  /// Also uses `depth` and `shadows`.
  final Fluent2Style? style;

  /// The title.
  final Widget? title;

  /// The buttons at the bottom. Put the primary one last.
  final List<Widget> actions;

  /// Called by a close button beside the title; null shows none. Without a
  /// [title] there is no close button.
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
            child: RawScrollingBody(
              childMayScroll: true,
              minChildHeight: fluent2FieldRoom(context),
              padding:
                  look.padding(Directionality.of(context)) ??
                  const EdgeInsets.fromLTRB(
                    Fluent2ChromeMetrics.sheetSide,
                    Fluent2ChromeMetrics.sheetTop,
                    Fluent2ChromeMetrics.sheetSide,
                    Fluent2ChromeMetrics.sheetBottom,
                  ),
              top: Column(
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
                ],
              ),
              bottom: actions.isEmpty
                  ? null
                  : Padding(
                      padding: const EdgeInsets.only(
                        top: Fluent2ChromeMetrics.dialogActionsGap,
                      ),
                      child: Fluent2SheetShell.footOf(actions),
                    ),
              child: child,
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

/// Limits the width of a sheet in a wide window.
Widget _sheetWidth(BuildContext context, double maxWidth, Widget sheet) {
  // What is in it goes along as the window grows past 600.
  final kept = KeyedSubtree(key: GlobalObjectKey(context), child: sheet);
  if (!fluent2Roomy(context)) return kept;
  return Align(
    alignment: ModalRoute.of(context) is RawBottomSheetRoute
        ? Alignment.topCenter
        : AlignmentDirectional.topStart,
    widthFactor: 1,
    heightFactor: 1,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: kept,
    ),
  );
}

/// Opens a [Fluent2BottomSheet] and returns what it is closed with; null when
/// the user closes it another way.
///
/// The user can also drag it down to close it.
///
/// ```dart
/// showFluent2BottomSheet<void>(context, builder: (context) => Fluent2BottomSheet(title: Text('Share'), onClose: () => Navigator.of(context).pop(), child: people))
/// ```
Future<T?> showFluent2BottomSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) => _raise<T>(
  context,
  builder: (context) =>
      SizedBox(width: double.infinity, child: builder(context)),
  dialogFrom: null,
);

// The sheet at the window's foot, and in the middle of one [dialogFrom] wide.
Future<T?> _raise<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  required double? dialogFrom,
}) {
  final t = context.fluent2Theme;
  final navigator = Fluent2Host.navigatorOf(context);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  return navigator.push<T>(
    RawBottomSheetRoute<T>(
      // Clear of a phone's status bar, and over its navigation bar.
      useSafeArea: true,
      coversNavigationBar: true,
      constraints: const BoxConstraints(
        maxWidth: Fluent2ChromeMetrics.dialogWidth,
      ),
      dialogFrom: dialogFrom,
      motion: const RawMotion.spring(
        dampingRatio: Fluent2Motion.springDamping,
        stiffness: Fluent2Motion.springGentle,
      ),
      barrierLabel: RawWidgetsLocalizations.of(context)
          .modalBarrierDismissLabel,
      barrierColor: t.overlay,
      builder: (sheetContext, details) => themes.wrap(
        ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: Fluent2Sheet.maxHeight(context),
          ),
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

/// An action of a [Fluent2ActionSheet].
///
/// ```dart
/// Fluent2ActionSheetAction('delete', 'Delete', icon: Fluent2Icon(Fluent2Icons.delete), destructive: true)
/// ```
@immutable
class Fluent2ActionSheetAction<T> {
  /// An action with [label] that stands for [value].
  const Fluent2ActionSheetAction(
    this.value,
    this.label, {
    this.labelWidget,
    this.icon,
    this.destructive = false,
    this.enabled = true,
  });

  /// The value it stands for.
  final T value;

  /// The label.
  final String label;

  /// Shown instead of [label], which still names it for a screen reader.
  final Widget? labelWidget;

  /// An icon before the label.
  final Widget? icon;

  /// Whether it is red, for an action that deletes something.
  final bool destructive;

  /// Whether it can be used.
  final bool enabled;
}

/// A short list of actions at the bottom of a phone's screen, or in a dialog in
/// a wide window. Open it with [showFluent2ActionSheet].
///
/// ```dart
/// Fluent2ActionSheet(title: Text('Q3 plan.docx'), actions: const [Fluent2ActionSheetAction('move', 'Move')], onSelected: act)
/// ```
class Fluent2ActionSheet<T> extends StatelessWidget {
  /// An action sheet with [actions].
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

  /// The actions, in order.
  final List<Fluent2ActionSheetAction<T>> actions;

  /// Called with the value of the pressed action.
  final ValueChanged<T> onSelected;

  /// The title.
  final Widget? title;

  /// A text below the title.
  final Widget? message;

  /// Called by a cancel button at the end; null shows none.
  final VoidCallback? onCancel;

  /// The label of the cancel button; "Cancel" in the app's language when null.
  final Widget? cancelLabel;

  /// Its style, over [Fluent2ComponentThemes.actionSheet], around the whole
  /// component; see [Fluent2Styled].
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
    final dialog = RawBottomSheetRoute.isDialogOf(context);
    // From 600 it stands as an iPad's action sheet does, a card at most 320
    // wide (at the start of a page, in the middle of a sheet's route); its rows
    // are a menu's, not a page's.
    Widget card(Widget child) => dialog
        ? Fluent2SheetCard.dialog(child: child)
        : Fluent2SheetCard.bottom(child: child);
    final sheet = Semantics(
      scopesRoute: true,
      explicitChildNodes: true,
      child: card(
        SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              t.spacing.s,
              dialog ? t.spacing.s : Fluent2ChromeMetrics.sheetTop,
              t.spacing.s,
              t.spacing.s,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!dialog) const Fluent2SheetHandle(),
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

/// Opens a [Fluent2ActionSheet] and returns the value of the chosen action;
/// null when the user cancels.
///
/// From a window width of [dialogFrom] it is a dialog; with null it always
/// comes from the bottom.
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
  double? dialogFrom = 600,
}) => _raise<T>(
  context,
  dialogFrom: dialogFrom,
  builder: (sheetContext) => Fluent2ActionSheet<T>(
    actions: actions,
    title: title == null ? null : Text(title),
    message: message == null ? null : Text(message),
    cancelLabel: cancelLabel == null ? null : Text(cancelLabel),
    onSelected: (value) => Navigator.of(sheetContext).pop(value),
    onCancel: () => Navigator.of(sheetContext).pop(),
  ),
);

/// A small panel beside the button that opens it. A press outside or Escape
/// closes it.
///
/// With [openOnHover] it opens by hovering, such as more about a person over
/// their name. To open a panel from code, use [Fluent2Flyout.show].
///
/// ```dart
/// Fluent2Popover(semanticLabel: 'Sharing', trigger: (context, toggle) => Fluent2Button(onPressed: toggle, child: Text('Share')), content: const Text('Shared with 4 people'))
/// ```
class Fluent2Popover extends StatelessWidget {
  /// A panel that opens from [trigger].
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

  /// How long the pointer has to stay before it opens, with [openOnHover].
  static const Duration hoverOpenDelay = Duration(milliseconds: 250);

  /// The name of the panel for a screen reader.
  final String semanticLabel;

  /// Builds the button. Call `toggle` when it is pressed.
  final Widget Function(BuildContext context, VoidCallback toggle) trigger;

  /// The content. It scrolls when it is too tall.
  final Widget content;

  /// The side of the button it opens on; the other side when there is no space.
  final RawPopoverSide side;

  /// Which edges line up with the button.
  final RawPopoverAlign align;

  /// The width; less in a narrow window.
  final double width;

  /// The colours: normal, the brand colour, or dark on light and light on dark.
  final Fluent2FlyoutAppearance appearance;

  /// The space around the content.
  final Fluent2FlyoutSize size;

  /// Whether it opens by hovering, by keyboard focus or by a long press,
  /// instead of a press.
  final bool openOnHover;

  /// How long it stays open after the pointer has left, with [openOnHover].
  final Duration mouseLeaveDelay;

  /// Its style, over [Fluent2ComponentThemes.popover], around the whole
  /// component; see [Fluent2Styled].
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
    anchorBuilder: (context, anchor) => trigger(context, anchor.toggle),
    overlayBuilder: (context, info) {
      final w = math.min(width, info.maxSize.width);
      return fluent2Rise(
        info.animation,
        info.side,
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

/// Opens a [Fluent2Menu] below a button and returns the chosen value; null when
/// the user closes it.
///
/// [context] must be the button's own; put a [Builder] around it. [anchor] is
/// the widget to open below, instead of the button, and [align] says which
/// edges line up.
///
/// ```dart
/// final picked = await showFluent2Menu<String>(context, items: const [Fluent2MenuItem('rename', 'Rename')]);
/// ```
Future<T?> showFluent2Menu<T>(
  BuildContext context, {
  required List<Fluent2MenuItem<T>> items,
  BuildContext? anchor,
  RawPopoverAlign align = RawPopoverAlign.start,
  String? title,
  String? semanticLabel,
}) => Fluent2Menu.show<T>(
  context,
  items: items,
  anchor: anchor,
  align: align,
  title: title,
  semanticLabel: semanticLabel,
);

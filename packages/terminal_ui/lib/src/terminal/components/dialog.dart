/// Dialogs and sheets.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart' show SemanticsRole;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../primitives/field_room.dart';
import '../primitives/snap_lines.dart';
import '../primitives/words.dart';
import '../style.dart';
import '../theme.dart';
import '../localizations.dart';
import 'button.dart';
import 'key_hint.dart';
import 'pane.dart';
import 'route_theme.dart';
import 'text_field.dart';

/// A dialog over the page. Open one with [showTermDialog].
///
/// For a question with yes and no, use [showTermConfirmDialog].
///
/// ```dart
/// TermDialog(
///   title: Text('discard changes'),
///   content: const Text('the form has edits that are not saved.'),
///   actions: [
///     TermButton(label: Text('keep'), onPressed: () {}),
///     TermButton.filled(label: Text('discard'), onPressed: () {}),
///   ],
/// )
/// ```
class TermDialog extends StatelessWidget {
  /// A dialog with [title].
  const TermDialog({
    super.key,
    required this.title,
    this.content,
    this.actions = const [],
    this.footer,
    this.cols = 56,
    this.style,
  });

  /// Its style, over [TermComponentThemes.dialog]. `sideColor` is the colour of
  /// the frame.
  ///
  /// Doesn't use `mouseCursor`. Also uses `shadows`.
  final TermStyle? style;

  /// Its title.
  final Widget title;

  /// What it says.
  final Widget? content;

  /// Its buttons, the main one last.
  final List<Widget> actions;

  /// The text in the bottom of the frame, such as "esc cancel".
  final Widget? footer;

  /// Its greatest width, in cells.
  final int cols;

  @override
  Widget build(BuildContext context) {
    final layered = TermStyle.layered([
      style,
      TermTheme.of(context).components.dialog,
    ]);
    return _ModalPane(
      title: title,
      footer: footer,
      cols: cols,
      content: content,
      actions: actions,
      style: layered,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(IntProperty('cols', cols));
  }
}

/// Opens the dialog of [builder]. The result is the value it is closed with, or
/// null.
///
/// If [barrierDismissible] is true, Escape, the back button and a tap beside it
/// close it. Set [isAlert] for a question that needs an answer, and
/// [semanticLabel] for a dialog that isn't a [TermDialog].
Future<T?> showTermDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  bool isAlert = false,
  String? semanticLabel,
  bool useRootNavigator = true,
}) {
  final cw = context.termGrid.cellWidth;
  return _pushSurface<T>(
    context,
    useRootNavigator: useRootNavigator,
    barrierDismissible: barrierDismissible,
    isAlert: isAlert,
    semanticLabel: semanticLabel,
    page: (child) => RawAboveKeyboard(
      child: SafeArea(
        child: Center(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: cw),
            child: child,
          ),
        ),
      ),
    ),
    builder: builder,
  );
}

// Terminal's modal surfaces on ui_core's dialog route: the screen behind
// dimmed in the theme's ground, [page] laying out what [builder] makes, the
// whole fading up in place on context.termTheme.motion.surface (critically damped, so the
// presence never passes 1). The route keeps the focus, gives it back, and
// closes on Escape, Back and the barrier.
Future<T?> _pushSurface<T>(
  BuildContext context, {
  required bool useRootNavigator,
  required bool barrierDismissible,
  required bool isAlert,
  required String? semanticLabel,
  required Widget Function(Widget child) page,
  required WidgetBuilder builder,
}) {
  final navigator = Navigator.of(context, rootNavigator: useRootNavigator);
  final dressed = termRouteTheme(context, rootNavigator: useRootNavigator);
  return navigator.push<T>(
    RawModalDialogRoute<T>(
      motion: RawMotion.spring(
        dampingRatio: context.termTheme.motion.surface.dampingRatio,
        stiffness: context.termTheme.motion.surface.stiffness,
      ),
      barrierDismissible: barrierDismissible,
      isAlert: isAlert,
      semanticLabel: semanticLabel,
      barrierBuilder: (context, animation) =>
          dressed(TermVeil(animation: animation)),
      builder: (routeContext, details) => FadeTransition(
        opacity: details.animation,
        child: dressed(page(Builder(builder: builder))),
      ),
    ),
  );
}

/// A question with yes and no. Open it with [showTermConfirmDialog].
///
/// The keys y and n answer it, and Enter means no. With [typedConfirmation]
/// that text must be typed before yes can be chosen.
class TermConfirmDialog extends StatefulWidget {
  /// A question.
  const TermConfirmDialog({
    super.key,
    required this.title,
    required this.message,
    required this.confirmLabel,
    this.cancelLabel,
    this.isDestructiveAction = false,
    this.typedConfirmation,
    this.sheet = false,
    required this.onConfirm,
    required this.onCancel,
    this.style,
  });

  /// Whether it is a [TermSheet] at the bottom of the screen instead of a
  /// [TermDialog].
  final bool sheet;

  /// Its style, over [TermComponentThemes.dialog]. As a sheet it is over
  /// [TermComponentThemes.sheet] instead.
  ///
  /// Also uses `shadows`.
  final TermStyle? style;

  /// The question.
  final Widget title;

  /// What will happen.
  final Widget message;

  /// The label of the yes button, such as "delete".
  final String confirmLabel;

  /// The label of the no button; null takes [TermLocalizations.noLabel].
  final String? cancelLabel;

  /// Whether yes deletes something: its button is red.
  final bool isDestructiveAction;

  /// The text that must be typed before yes can be chosen; null for none.
  final String? typedConfirmation;

  /// Called with yes.
  final VoidCallback onConfirm;

  /// Called with no.
  final VoidCallback onCancel;

  @override
  State<TermConfirmDialog> createState() => _TermConfirmDialogState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(StringProperty('confirmLabel', confirmLabel))
      ..add(FlagProperty('sheet', value: sheet, ifTrue: 'sheet'))
      ..add(
        StringProperty(
          'typedConfirmation',
          typedConfirmation,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'isDestructiveAction',
          value: isDestructiveAction,
          ifTrue: 'destructive',
        ),
      );
  }
}

class _TermConfirmDialogState extends State<TermConfirmDialog> {
  final _typed = TextEditingController();

  @override
  void initState() {
    super.initState();
    _typed.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  bool get _ready =>
      widget.typedConfirmation == null ||
      _typed.text == widget.typedConfirmation;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final words = TermLocalizations.of(context);
    final grid = context.termGrid;
    final typed = widget.typedConfirmation;
    // Opening the keyboard in a phone sheet can scroll the warning away
    // before its first line can be read.
    final focusField = typed != null && !widget.sheet;
    final yes = _ready ? widget.onConfirm : null;
    final footer = termKeysShown(context) ? words.cancelKeyHint : null;
    // What to type, and the field it goes in, stand with the buttons, out
    // of the message's scroll: however long the message runs (twice the
    // text on a phone, a long name), only the message scrolls, and the
    // field is whole.
    final Widget? typedPart = typed == null
        ? null
        // What to type is in the field's label while the frame has room
        // for it; where it would be cut, it is a line of its own above, so
        // the words to type always show whole.
        : LayoutBuilder(
            builder: (context, c) {
              final ask = words.typedConfirmationLabel(typed);
              final fits =
                  !c.maxWidth.isFinite ||
                  grid.widthOf(ask) <= c.maxWidth - grid.cols(4);
              final field = TermTextField(
                controller: _typed,
                autofocus: focusField,
                labelText: fits ? ask : words.typedConfirmationFieldLabel,
                prompt: const Text('>'),
                autocorrect: false,
                onSubmitted: (_) => yes?.call(),
              );
              if (fits) return field;
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // The words to type in bold, wherever the language
                  // puts them.
                  Text.rich(
                    TextSpan(
                      children: switch (typed.isEmpty
                          ? -1
                          : ask.indexOf(typed)) {
                        < 0 => [TextSpan(text: ask)],
                        final at => [
                          TextSpan(text: ask.substring(0, at)),
                          TextSpan(text: typed, style: theme.boldStyle),
                          TextSpan(text: ask.substring(at + typed.length)),
                        ],
                      },
                    ),
                  ),
                  field,
                ],
              );
            },
          );
    final Widget content = typed != null
        ? widget.message
        : Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              widget.message,
              SizedBox(height: grid.lineHeight),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: '${words.confirmPrompt} '),
                    TextSpan(text: '[y/', style: theme.dimStyle),
                    TextSpan(text: 'N', style: theme.boldStyle),
                    TextSpan(text: ']', style: theme.dimStyle),
                  ],
                ),
                semanticsLabel: words.confirmPromptLabel,
              ),
            ],
          );
    // The question's `[y/N]` names the keys; the buttons don't again.
    final actions = [
      TermButton(
        label: Text(
          widget.cancelLabel ?? TermLocalizations.of(context).noLabel,
        ),
        autofocus: !focusField,
        onPressed: widget.onCancel,
      ),
      TermButton(
        label: Text(widget.confirmLabel),
        isDestructiveAction: widget.isDestructiveAction,
        onPressed: yes,
      ),
    ];
    final dialog = widget.sheet
        ? TermSheet(
            style: widget.style,
            title: widget.title,
            footer: footer == null ? null : Text(footer),
            actions: actions,
            child: content,
          )
        : TermDialog(
            style: widget.style,
            title: widget.title,
            footer: footer == null ? null : Text(footer),
            content: content,
            actions: actions,
          );
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): widget.onCancel,
        if (typed == null) ...{
          const SingleActivator(LogicalKeyboardKey.keyY): widget.onConfirm,
          const SingleActivator(LogicalKeyboardKey.keyN): widget.onCancel,
        },
      },
      child: typedPart == null
          ? dialog
          : _ModalFixed(part: typedPart, child: dialog),
    );
  }
}

/// Marks what doesn't scroll with the text of a dialog.
class _ModalFixed extends InheritedWidget {
  const _ModalFixed({required this.part, required super.child});

  final Widget part;

  static Widget? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_ModalFixed>()?.part;

  @override
  bool updateShouldNotify(_ModalFixed old) => old.part != part;
}

/// Asks a question with yes and no. The result is true, false, or null when it
/// is closed without an answer.
///
/// It is a sheet on a window less than 600 wide, unless you set [sheet].
///
/// [typedConfirmation] is a text that must be typed before yes can be chosen;
/// null for none.
///
/// ```dart
/// final sure = await showTermConfirmDialog(
///   context: context,
///   title: const Text('delete logs'),
///   message: const Text("run #1482's logs go for good"),
///   confirmLabel: 'delete',
///   isDestructiveAction: true,
/// );
/// ```
Future<bool?> showTermConfirmDialog({
  required BuildContext context,
  required Widget title,
  required Widget message,
  required String confirmLabel,
  String? cancelLabel,
  bool isDestructiveAction = false,
  String? typedConfirmation,
  bool? sheet,
}) {
  final asSheet = sheet ?? MediaQuery.widthOf(context) < 600;
  TermConfirmDialog question(BuildContext routeContext) => TermConfirmDialog(
    title: title,
    message: message,
    confirmLabel: confirmLabel,
    cancelLabel: cancelLabel,
    isDestructiveAction: isDestructiveAction,
    typedConfirmation: typedConfirmation,
    sheet: asSheet,
    onConfirm: () => Navigator.of(routeContext).pop(true),
    onCancel: () => Navigator.of(routeContext).pop(false),
  );
  // A question that wants an answer: an alert to a screen reader, though a
  // tap outside still answers null, as Escape does.
  return asSheet
      ? showTermSheet<bool>(
          context: context,
          isAlert: true,
          barrierDismissible: true,
          // Asked for as a sheet, it stays one in a wide window.
          dialogFrom: sheet == null ? 600 : null,
          builder: question,
        )
      : showTermDialog<bool>(
          context: context,
          isAlert: true,
          barrierDismissible: true,
          builder: question,
        );
}

/// A sheet at the bottom of a phone's screen, and in the middle of a wide
/// window. Open one with [showTermSheet].
///
/// ```dart
/// showTermSheet<void>(
///   context: context,
///   builder: (context) => TermSheet(
///     title: Text('share run #1482'),
///     actions: [TermButton.filled(label: Text('copy link'), onPressed: () {})],
///     child: const Text('a link anyone on the team can open'),
///   ),
/// );
/// ```
class TermSheet extends StatelessWidget {
  /// A sheet with [child].
  const TermSheet({
    super.key,
    this.title,
    required this.child,
    this.actions = const [],
    this.footer = const TermCloseHint(),
    this.cols = 64,
    this.style,
  });

  /// Its style, over [TermComponentThemes.sheet]. `sideColor` is the colour of
  /// the frame.
  ///
  /// Doesn't use `mouseCursor`. Also uses `shadows`.
  final TermStyle? style;

  /// Its title.
  final Widget? title;

  /// Its content.
  final Widget child;

  /// Its buttons, the main one last.
  final List<Widget> actions;

  /// The text in the bottom of the frame; it says "esc close" in the app's
  /// language if you give none.
  final Widget? footer;

  /// Its greatest width, in cells.
  final int cols;

  @override
  Widget build(BuildContext context) {
    final layered = TermStyle.layered([
      style,
      TermTheme.of(context).components.sheet,
    ]);
    return _ModalPane(
      title: title,
      footer: termResolveHint(context, footer),
      cols: cols,
      content: child,
      actions: actions,
      style: layered,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('title', title, defaultValue: null))
      ..add(IntProperty('actions', actions.length))
      ..add(IntProperty('cols', cols, defaultValue: 64));
  }
}

// Dialogs and sheets share their title, scrolling body and fixed actions.
class _ModalPane extends StatefulWidget {
  const _ModalPane({
    this.title,
    this.footer,
    required this.cols,
    this.content,
    required this.actions,
    required this.style,
  });
  final Widget? title;
  final Widget? footer;
  final int cols;
  final Widget? content;
  final List<Widget> actions;
  final TermStyle style;

  @override
  State<_ModalPane> createState() => _ModalPaneState();
}

class _ModalPaneState extends State<_ModalPane> {
  // Which way the body has more than it shows: '↓' below, '↑' above only,
  // null when it shows it all.
  final _more = ValueNotifier<String?>(null);

  // The content goes with the heading, on the line or under it.
  final _content = GlobalKey();

  @override
  void dispose() {
    _more.dispose();
    super.dispose();
  }

  bool _measure(ScrollMetrics m) {
    if (m.axis == Axis.vertical) {
      _more.value = m.extentAfter > 0.5
          ? context.termGlyphs.down
          : m.extentBefore > 0.5
          ? context.termGlyphs.up
          : null;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final grid = context.termGrid;
    final theme = TermTheme.of(context);
    final title = widget.title;
    final footer = widget.footer;
    final content = widget.content == null
        ? null
        : KeyedSubtree(key: _content, child: widget.content!);
    final actions = widget.actions;
    final fixed = _ModalFixed.of(context);
    // The line after the body. Where the body is cut, its end says which
    // way the rest is, as a pager's last line does: a cut line reads as a
    // window onto more, not as a part left open.
    final cue = SizedBox(
      height: grid.lineHeight,
      child: ValueListenableBuilder<String?>(
        valueListenable: _more,
        builder: (context, more, _) => more == null
            ? const SizedBox.shrink()
            : Align(
                alignment: AlignmentDirectional.centerEnd,
                child: ExcludeSemantics(
                  child: Text(more, style: theme.dimStyle),
                ),
              ),
      ),
    );
    return Semantics(
      namesRoute: true,
      explicitChildNodes: true,
      label: termTextOf(title),
      child: _OnCells(
        cols: widget.cols,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final heading = title;
            // A heading too long for the top line goes inside, at the top
            // of the content; a widget heading stays on the line.
            final words = termTextOf(heading);
            final inside =
                words != null &&
                grid.widthOf(words) > constraints.maxWidth - grid.cols(4);
            return TermPane(
              title: inside ? null : heading,
              footer: termKeysShown(context) ? footer : null,
              raised: true,
              focused: true,
              style: widget.style,
              child: Padding(
                padding: EdgeInsets.only(top: grid.lineHeight),
                child: NotificationListener<ScrollMetricsNotification>(
                  onNotification: (n) => n.depth == 1 && _measure(n.metrics),
                  child: NotificationListener<ScrollUpdateNotification>(
                    onNotification: (n) => n.depth == 1 && _measure(n.metrics),
                    child: termSnapLines(
                      context,
                      RawScrollingBody(
                        // A field that stays put stands in the bottom: a line
                        // of the words is then enough.
                        minChildHeight: fixed == null
                            ? termFieldRoom(context)
                            : grid.lineHeight,
                        childRowHeight: grid.lineHeight,
                        bottom: fixed == null && actions.isEmpty
                            ? null
                            : Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  if (fixed != null) ...[cue, fixed],
                                  if (actions.isNotEmpty) ...[
                                    if (fixed == null)
                                      cue
                                    else
                                      SizedBox(height: grid.lineHeight),
                                    // One row at the end when they fit, else one column
                                    // of one width, the strongest on top, as every look's
                                    // dialog stacks them: never two on a line and one
                                    // alone under them. Each button already stands on a
                                    // whole tap target, so stacked buttons need no blank
                                    // line between them: at large text that line cut the
                                    // body short of a field's last line.
                                    RawActionBar(
                                      spacing: grid.cellWidth,
                                      overflowSpacing: 0,
                                      children: actions,
                                    ),
                                  ],
                                ],
                              ),
                        child: inside
                            ? Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Semantics(
                                    header: true,
                                    child: termLabel(
                                      context,
                                      heading!,
                                      style: TermTheme.of(context).boldStyle,
                                    ),
                                  ),
                                  if (content != null) ...[
                                    SizedBox(height: grid.lineHeight),
                                    content,
                                  ],
                                ],
                              )
                            : content ?? const SizedBox.shrink(),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Opens the sheet of [builder]. The result is the value it is closed with, or
/// null.
///
/// From [dialogFrom] wide it is in the middle of the window; null keeps it at
/// the bottom. If [barrierDismissible] is true, Escape, the back button and a
/// tap beside it close it.
Future<T?> showTermSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  bool isAlert = false,
  String? semanticLabel,
  bool useRootNavigator = true,
  double? dialogFrom = 600,
}) {
  final words = RawWidgetsLocalizations.of(context);
  final navigator = Navigator.of(context, rootNavigator: useRootNavigator);
  final dressed = termRouteTheme(context, rootNavigator: useRootNavigator);
  return navigator.push<T>(
    _TermSheetRoute<T>(
      dialogFrom: dialogFrom,
      motion: context.termTheme.motion,
      barrierDismissible: barrierDismissible,
      barrierBuilder: (context, animation) =>
          dressed(TermVeil(animation: animation)),
      barrierLabel: words.modalBarrierDismissLabel,
      semanticLabel: isAlert
          ? semanticLabel ?? words.alertDialogLabel
          : semanticLabel,
      builder: (context, details) {
        final grid = context.termGrid;
        final dialog = details.isDialog;
        // The sheet's ground runs edge to edge and down to the screen's
        // bottom, so nothing of the screen shows in a margin beside it; half
        // a line under the top of the screen stays clear. A dialog's ground
        // is its pane's.
        final system = MediaQuery.paddingOf(context).bottom;
        // The handle a phone is swiped with lies under the pane's frame; a
        // system's own buttons are taller, and the pane stands on them.
        final below = system > 40 ? system : 16.0;
        Widget sheet = LayoutBuilder(
          builder: (context, room) => Align(
            alignment: Alignment.bottomCenter,
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: dialog ? 0 : room.maxWidth,
                maxHeight: dialog
                    ? room.maxHeight
                    : math.max(0, room.maxHeight - grid.lineHeight * 0.5),
              ),
              child: ColoredBox(
                color: TermTheme.of(context).background,
                child: SafeArea(
                  top: false,
                  bottom: dialog,
                  child: Padding(
                    padding: dialog
                        ? EdgeInsets.zero
                        : EdgeInsets.fromLTRB(
                            grid.cellWidth,
                            grid.lineHeight * 0.5,
                            grid.cellWidth,
                            below,
                          ),
                    child: Builder(builder: builder),
                  ),
                ),
              ),
            ),
          ),
        );
        // A question that wants an answer is an alert to a screen reader.
        if (isAlert) {
          sheet = Semantics(role: SemanticsRole.alertDialog, child: sheet);
        }
        // The route raises its panel from the foot by its animation;
        // Terminal's surfaces come up where they stay, so the panel is held at
        // its rest by that same animation (under Reduce Motion the route's
        // panel already stands, and its presence is always complete).
        final presence = ModalRoute.of(context)!.animation!;
        final stands = dialog || details.animation == kAlwaysCompleteAnimation;
        return dressed(
          AnimatedBuilder(
            animation: presence,
            builder: (context, child) => FractionalTranslation(
              translation: Offset(
                0,
                stands ? 0 : presence.value.clamp(0.0, 1.0) - 1,
              ),
              child: child,
            ),
            child: sheet,
          ),
        );
      },
    ),
  );
}

// ui_core's bottom sheet on Terminal's surface spring: it fades up where it
// stays, as Terminal's dialogs and side sheets do (showTermSheet holds the
// panel at its rest), and, as before, no drag moves it.
class _TermSheetRoute<T> extends RawBottomSheetRoute<T> {
  _TermSheetRoute({
    required super.builder,
    required super.barrierDismissible,
    required super.barrierBuilder,
    required super.barrierLabel,
    super.semanticLabel,
    required super.dialogFrom,
    required TermMotion motion,
  }) : super(
         useSafeArea: true,
         coversNavigationBar: true,
         enableDrag: false,
         // In a wide window too it stands in its place while it fades.
         transitionBuilder: (context, _, _, child) => child,
         motion: RawMotion.spring(
           dampingRatio: motion.surface.dampingRatio,
           stiffness: motion.surface.stiffness,
         ),
       );

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => FadeTransition(opacity: animation, child: child);
}

/// The frame of a dialog or a sheet, at most [cols] cells wide.
class _OnCells extends StatelessWidget {
  const _OnCells({required this.cols, required this.child});

  final int cols;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final grid = context.termGrid;
    return LayoutBuilder(
      builder: (context, c) => ConstrainedBox(
        constraints: c.maxWidth.isFinite && c.maxWidth < grid.cols(cols)
            ? BoxConstraints.tightFor(width: c.maxWidth)
            : BoxConstraints(maxWidth: grid.cols(cols)),
        child: child,
      ),
    );
  }
}

// Comic's divider, timeline, description list, a status view over Comic's loading, empty, error and success
// states, and an action sheet on the bottom sheet's surface.
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:ui_core/ui_core.dart';
import 'package:flutter/widgets.dart';

import 'component_themes.dart';
import 'parts/style_guard.dart';

import 'chrome.dart';
import 'controls.dart';
import 'parts/reach.dart' show ComicOutward;
import 'localizations.dart';
import 'press.dart';
import 'raised.dart';
import 'signatures/empty.dart';
import 'tell.dart';
import 'theme.dart';
import 'parts/content.dart';
import 'knobs.dart' show ComicSpace;

/// A line between sections of a page or between things in a row, with an
/// optional [label] such as "or".
///
/// ```dart
/// ComicDivider(label: Text('or'))
/// ```
class ComicDivider extends StatelessWidget {
  /// A line.
  const ComicDivider({
    super.key,
    this.style,
    this.axis = Axis.horizontal,
    this.label,
    this.space = 16,
  });

  /// Its style, over [ComicComponentThemes.dividerStyle].
  ///
  /// Doesn't use `backgroundColor`, `shape`, `borderRadius` and `corners`.
  final ComicStyle? style;

  /// Whether the line is horizontal or vertical.
  final Axis axis;

  /// The text in the middle of the line.
  final Widget? label;

  /// The height with the space around the line, or the width when it is
  /// vertical.
  final double space;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context), c = t.colors;
    final look = comicStyleOf([style, t.components.dividerStyle], const {});
    final width = look.side?.width ?? 2;
    // A loose rule on the page: the dark issue's cream in dark mode, where the contour's black would sink into the
    // ground.
    final rule = ColoredBox(
      color: look.side?.color ?? look.sideColor ?? c.darkModeLine,
      child: axis == Axis.horizontal
          ? LimitedBox(
              maxWidth: 0,
              child: SizedBox(height: width, width: double.infinity),
            )
          : LimitedBox(
              maxHeight: 0,
              child: SizedBox(width: width, height: double.infinity),
            ),
    );
    final room = look.padding(Directionality.of(context));
    if (axis == Axis.vertical) {
      return Padding(
        padding: room ?? EdgeInsets.symmetric(horizontal: space / 2),
        child: rule,
      );
    }
    return comicSized(
      look,
      Padding(
        padding: room ?? EdgeInsets.symmetric(vertical: space / 2),
        child: label == null
            ? Semantics(container: true, child: rule)
            : Row(
                children: [
                  Expanded(child: rule),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: ComicSpace.near,
                    ),
                    child: comicText(
                      label!,
                      comicTextStyle(
                        t.type.letter(
                          13,
                          lineHeight: 1.1,
                          color: c.textSecondary,
                          tracking: .08,
                        ),
                        look,
                      ),
                      capitals: true,
                    ),
                  ),
                  Expanded(child: rule),
                ],
              ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(EnumProperty<Axis>('axis', axis, defaultValue: Axis.horizontal))
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: null))
      ..add(DoubleProperty('space', space, defaultValue: 16));
  }
}

/// The state of a [ComicTimelineEntry].
enum ComicTimelineStatus {
  /// It is done, with a check mark.
  done,

  /// It is happening now, in the accent colour.
  current,

  /// It is still to come, with an empty circle.
  upcoming,
}

/// An entry of a [ComicTimeline].
@immutable
class ComicTimelineEntry {
  /// An event with [title].
  const ComicTimelineEntry(
    this.title, {
    this.time,
    this.body,
    this.step = ComicTimelineStatus.done,
    this.mark,
  });

  /// What happened.
  final Widget title;

  /// The time or the date.
  final Widget? time;

  /// More about it.
  final Widget? body;

  /// Whether it is done, current or still to come.
  final ComicTimelineStatus step;

  /// A mark of your own in place of the dot, 20 px at normal text size, such as
  /// a `ComicWorkMark`.
  final Widget? mark;
}

/// A list of events in the order of time, such as the history of an order.
///
/// ```dart
/// ComicTimeline(entries: const [ComicTimelineEntry(Text('Pencilled'), time: Text('Mon')), ComicTimelineEntry(Text('Coloured'), time: Text('Today'), step: ComicTimelineStatus.current)])
/// ```
class ComicTimeline extends StatelessWidget {
  /// A list of [entries].
  const ComicTimeline({super.key, this.style, required this.entries});

  /// Its style, over [ComicComponentThemes.timelineStyle].
  ///
  /// Doesn't use `shape`, `borderRadius` and `corners`.
  final ComicStyle? style;

  /// The entries, in order.
  final List<ComicTimelineEntry> entries;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context), c = t.colors;
    final look = comicStyleOf([style, t.components.timelineStyle], const {});
    final words = ComicLocalizations.of(context);
    final rail = entries.any((entry) => entry.mark != null)
        ? math.max(_RailInk.width, MediaQuery.textScalerOf(context).scale(20))
        : _RailInk.width;
    return comicSized(
      look,
      Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, entry) in entries.indexed)
            MergeSemantics(
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      width: rail,
                      child: CustomPaint(
                        painter: _RailInk(
                          step: entry.step,
                          first: i == 0,
                          last: i == entries.length - 1,
                          broken: entry.step == ComicTimelineStatus.upcoming,
                          ink:
                              look.sideColor ??
                              look.side?.color ??
                              c.darkModeLine,
                          caption: look.backgroundColor ?? c.caption,
                          ground: c.dark ? c.card : c.paper,
                          dot: entry.mark == null,
                        ),
                        child: entry.mark == null
                            ? null
                            : Align(
                                alignment: Alignment.topCenter,
                                child: Padding(
                                  padding: const EdgeInsets.only(
                                    top: ComicSpace.hair,
                                  ),
                                  child: entry.mark,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(width: ComicSpace.gap),
                    Expanded(
                      child: Padding(
                        padding:
                            look.padding(Directionality.of(context)) ??
                            EdgeInsets.only(
                              bottom: i == entries.length - 1 ? 0 : 20,
                            ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            RawValueSemantics(
                              value: entry.mark != null
                                  ? null
                                  : switch (entry.step) {
                                      ComicTimelineStatus.done =>
                                        words.stepDone,
                                      ComicTimelineStatus.current =>
                                        words.stepNow,
                                      ComicTimelineStatus.upcoming =>
                                        words.stepUpcoming,
                                    },
                              child: comicText(
                                entry.title,
                                comicTextStyle(
                                  t.type.title.copyWith(
                                    color:
                                        entry.step ==
                                            ComicTimelineStatus.upcoming
                                        ? c.textSecondary
                                        : c.text,
                                  ),
                                  look,
                                ),
                              ),
                            ),
                            if (entry.time != null)
                              comicText(entry.time!, t.type.small),
                            if (entry.body != null) ...[
                              const SizedBox(height: ComicSpace.tight),
                              comicText(entry.body!, t.type.body),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null),
    );
    properties.add(IterableProperty<ComicTimelineEntry>('entries', entries));
  }
}

class _RailInk extends CustomPainter {
  _RailInk({
    required this.step,
    required this.first,
    required this.last,
    required this.broken,
    required this.ink,
    required this.caption,
    required this.ground,
    this.dot = true,
  });

  final ComicTimelineStatus step;
  final bool first, last, broken;
  final Color ink, caption, ground;

  /// Whether the line shows a dot for the entry.
  final bool dot;

  static const double _top = 11;

  /// The width of the line with the largest dot.
  static const double width = 2 * (9 + 2.5 / 2);

  @override
  void paint(Canvas canvas, Size size) {
    final x = size.width / 2;
    final line = Paint()
      ..color = ink
      ..strokeWidth = 2.5;
    if (!first) canvas.drawLine(Offset(x, 0), Offset(x, _top), line);
    if (!last) {
      if (broken) {
        for (var y = _top; y < size.height; y += 10) {
          canvas.drawLine(
            Offset(x, y),
            Offset(x, (y + 5).clamp(0, size.height)),
            line,
          );
        }
      } else {
        canvas.drawLine(Offset(x, _top), Offset(x, size.height), line);
      }
    }
    if (!dot) return;
    final r = step == ComicTimelineStatus.current ? 9.0 : 7.0;
    final centre = Offset(x, _top);
    canvas.drawCircle(
      centre,
      r,
      Paint()
        ..color = switch (step) {
          ComicTimelineStatus.done => ink,
          ComicTimelineStatus.current => caption,
          ComicTimelineStatus.upcoming => ground,
        },
    );
    canvas.drawCircle(
      centre,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..color = ink,
    );
  }

  @override
  bool shouldRepaint(_RailInk old) =>
      old.step != step ||
      old.first != first ||
      old.last != last ||
      old.broken != broken ||
      old.ink != ink ||
      old.caption != caption ||
      old.ground != ground ||
      old.dot != dot;
}

/// A term with its description, in a [ComicDescriptionList].
@immutable
class ComicDescriptionItem {
  /// The [term] with its [detail].
  const ComicDescriptionItem(this.term, this.detail);

  /// What is described.
  final Widget term;

  /// The description.
  final Widget detail;
}

/// Terms with their details, one line each. On a phone the detail stands under
/// its term.
///
/// ```dart
/// ComicDescriptionList(entries: const [ComicDescriptionItem(Text('Writer'), Text('Ana Ruiz')), ComicDescriptionItem(Text('Pages'), Text('24'))])
/// ```
class ComicDescriptionList extends StatelessWidget {
  /// A list of [entries].
  const ComicDescriptionList({
    super.key,
    this.style,
    required this.entries,
    this.besideFrom = 480,
  });

  /// Its style, over [ComicComponentThemes.tableStyle].
  ///
  /// Doesn't use `backgroundColor`, `shape`, `borderRadius` and `corners`.
  final ComicStyle? style;

  /// The lines.
  final List<ComicDescriptionItem> entries;

  /// The width from which the description is beside its term.
  final double besideFrom;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context), c = t.colors;
    final look = comicStyleOf([style, t.components.tableStyle], const {});
    final detail = comicTextStyle(t.type.body, look);
    final term = t.type.letter(
      13,
      lineHeight: 1.2,
      color: c.textSecondary,
      tracking: .06,
    );
    return comicSized(
      look,
      LayoutBuilder(
        builder: (context, box) {
          final beside = box.maxWidth >= besideFrom;
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, entry) in entries.indexed) ...[
                if (i > 0)
                  ColoredBox(
                    color: look.sideColor ?? look.side?.color ?? c.divider,
                    child: const SizedBox(height: ComicSpace.hair),
                  ),
                MergeSemantics(
                  child: Padding(
                    padding:
                        look.padding(Directionality.of(context)) ??
                        const EdgeInsets.symmetric(vertical: ComicSpace.close),
                    child: beside
                        // The term's capitals and its detail stand on one line of print, though their sizes differ.
                        ? Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              SizedBox(
                                width: box.maxWidth * .34,
                                child: comicText(
                                  entry.term,
                                  term,
                                  capitals: true,
                                ),
                              ),
                              const SizedBox(width: ComicSpace.gap),
                              Expanded(child: comicText(entry.detail, detail)),
                            ],
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              comicText(entry.term, term, capitals: true),
                              const SizedBox(height: ComicSpace.tight),
                              comicText(entry.detail, detail),
                            ],
                          ),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(IterableProperty<ComicDescriptionItem>('entries', entries))
      ..add(DoubleProperty('besideFrom', besideFrom, defaultValue: 480));
  }
}

/// A page or a panel without content: it is loading, empty, failed or done.
///
/// ```dart
/// ComicStatusView.error(title: Text('The issue did not load'), onRetry: reload)
/// ```
class ComicStatusView extends StatelessWidget {
  /// A page that is loading.
  const ComicStatusView.loading({super.key, this.style, this.semanticLabel})
    : _kind = _Status.loading,
      title = null,
      message = null,
      action = null,
      onRetry = null;

  /// A page with nothing in it yet.
  const ComicStatusView.empty({
    super.key,
    this.style,
    required Widget this.title,
    this.message,
    this.action,
  }) : _kind = _Status.empty,
       semanticLabel = null,
       onRetry = null;

  /// A page that failed.
  const ComicStatusView.error({
    super.key,
    this.style,
    required Widget this.title,
    this.message,
    this.onRetry,
    this.action,
  }) : _kind = _Status.error,
       semanticLabel = null;

  /// A page that says that something is done.
  const ComicStatusView.success({
    super.key,
    this.style,
    required Widget this.title,
    required Widget this.message,
    this.action,
  }) : _kind = _Status.success,
       semanticLabel = null,
       onRetry = null;

  final _Status _kind;

  /// Its style, over [ComicComponentThemes.emptyStateStyle].
  ///
  /// Except for [ComicStatusView.success], it uses only `foregroundColor`,
  /// `padding`, `minimumSize`, `maximumSize`, `fixedSize` and `textStyle`.
  final ComicStyle? style;

  /// The text for a screen reader while it loads; "Loading" in the app's
  /// language when null.
  final String? semanticLabel;

  /// The title.
  final Widget? title;

  /// Its text.
  final Widget? message;

  /// A button below the text.
  final Widget? action;

  /// Called by the button to try again; null leaves the button out.
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => switch (_kind) {
    _Status.loading => ComicLoadingState(
      style: style,
      semanticLabel: semanticLabel,
    ),
    _Status.empty => ComicEmptyState(
      style: style,
      title: title!,
      body: message,
      action: action,
    ),
    _Status.error => ComicErrorState(
      style: style,
      title: title!,
      message: message,
      onRetry: onRetry,
      action: action,
    ),
    _Status.success => ComicSuccessState(
      style: style,
      title: title!,
      message: message!,
      action: action,
    ),
  };

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('title', title, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('message', message, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onRetry', onRetry));
  }
}

enum _Status { loading, empty, error, success }

/// An action of a [ComicActionSheet].
@immutable
class ComicSheetAction<T> {
  /// An action with [label].
  const ComicSheetAction(
    this.label, {
    this.labelWidget,
    required this.value,
    this.icon,
    this.isDestructiveAction = false,
    this.enabled = true,
  });

  /// The label as a widget, shown in place of [label]. A screen reader still
  /// reads [label].
  final Widget? labelWidget;

  /// Its text.
  final String label;

  /// What the sheet returns when it is pressed.
  final T value;

  /// An icon before the label.
  final Widget? icon;

  /// Whether the action is destructive, such as deleting. It is then red.
  final bool isDestructiveAction;

  /// Whether it can be chosen.
  final bool enabled;
}

/// A sheet with a few actions below each other and a Cancel button.
///
/// Open it with [showComicActionSheet].
///
/// ```dart
/// ComicActionSheet<String>(title: Text('Issue 12'), actions: const [ComicSheetAction('Share', value: 'share')], onSelected: (v) {})
/// ```
class ComicActionSheet<T> extends StatelessWidget {
  /// A sheet with [actions].
  const ComicActionSheet({
    super.key,
    this.style,
    required this.actions,
    required this.onSelected,
    this.title,
    this.message,
    this.cancelLabel,
    this.onCancel,
  });

  /// Its style, over [ComicComponentThemes.sheetStyle].
  ///
  /// Doesn't use `foregroundColor`.
  final ComicStyle? style;

  /// The actions.
  final List<ComicSheetAction<T>> actions;

  /// Called with the value of the pressed action.
  final ValueChanged<T> onSelected;

  /// The title.
  final Widget? title;

  /// A text below the title.
  final Widget? message;

  /// The label of the Cancel button; "Cancel" in the app's language when null.
  final String? cancelLabel;

  /// Called when Cancel is pressed.
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context), c = t.colors;
    final look = comicStyleOf([style, t.components.sheetStyle], const {});
    return ComicBottomSheet(
      style: style,
      title: title,
      showClose: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (message != null) ...[
            comicText(
              message!,
              t.type.body
                  .merge(look.textStyle)
                  .copyWith(color: c.textSecondary),
            ),
            const SizedBox(height: ComicSpace.near),
          ],
          for (final action in actions)
            _SheetRowReach(
              child: ComicPressable(
                semanticLabel: action.label,
                onPressed: action.enabled
                    ? () => onSelected(action.value)
                    : null,
                // The rows stand free on the sheet, over its cancel: the control step, the cancel's own corner.
                outline: WidgetStatePropertyAll(t.shapes.small),
                tint: false,
                ring: false,
                sink: false,
                builder: (context, states) => ComicMenuRowBox(
                  style: ComicStyle.layered([style, t.components.sheetStyle]),
                  states: states,
                  label: action.labelWidget ?? Text(action.label),
                  icon: action.icon,
                  isDestructiveAction: action.isDestructiveAction,
                  shape: t.shapes.small,
                ),
              ),
            ),
          const SizedBox(height: ComicSpace.near),
          ComicButton(
            onPressed: onCancel ?? () => Navigator.maybePop(context),
            child: Text(
              cancelLabel ??
                  RawWidgetsLocalizations.of(context).cancelButtonLabel,
            ),
          ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(IterableProperty<ComicSheetAction<T>>('actions', actions))
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onSelected', onSelected))
      ..add(DiagnosticsProperty<Widget>('title', title, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('message', message, defaultValue: null))
      ..add(StringProperty('cancelLabel', cancelLabel, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onCancel', onCancel));
  }
}

/// Moves the background of a row in an action sheet beyond its text, so that
/// the text is aligned with the title.
class _SheetRowReach extends StatelessWidget {
  const _SheetRowReach({required this.child});
  final Widget child;
  static const double _reach = 12;
  @override
  Widget build(BuildContext context) => ComicOutward(
    margin: const EdgeInsets.symmetric(horizontal: _reach),
    child: child,
  );
}

/// Opens a [ComicActionSheet] and completes with the value of the chosen
/// action, or with null.
///
/// In a window at least [dialogFrom] wide it is in the middle.
///
/// ```dart
/// final choice = await showComicActionSheet<String>(context, title: Text('Issue 12'), actions: const [ComicSheetAction('Delete', value: 'delete', isDestructiveAction: true)]);
/// ```
Future<T?> showComicActionSheet<T>(
  BuildContext context, {
  required List<ComicSheetAction<T>> actions,
  Widget? title,
  Widget? message,
  String? cancelLabel,
  double? dialogFrom = 600,
}) => showComicBottomSheet<T>(
  context,
  dialogFrom: dialogFrom,
  builder: (context) => ComicActionSheet<T>(
    actions: actions,
    title: title,
    message: message,
    cancelLabel: cancelLabel,
    onSelected: (value) => Navigator.pop(context, value),
  ),
);

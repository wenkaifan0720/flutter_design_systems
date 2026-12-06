// The reading rows the shared inventory adds: a divider, a timeline, a description list, a status view
// over the look's own loading, empty, error and success states, and an action sheet on the bottom sheet's face.
import 'package:flutter/foundation.dart';
import 'package:ui_core/ui_core.dart';
import 'package:flutter/widgets.dart';

import '../component_themes.dart';
import '../parts/style_guard.dart';

import '../chrome.dart';
import '../controls.dart';
import '../parts/reach.dart' show ComicOutward;
import '../localizations.dart';
import '../press.dart';
import '../raised.dart';
import '../signatures/empty.dart';
import '../tell.dart';
import '../theme.dart';
import '../parts/content.dart';
import '../knobs.dart' show ComicSpace;

/// A drawn rule between parts of a page: across ([Axis.horizontal]) or down a row. With [label] the words stand in
/// the middle of the rule, in the lettering ("or", a date).
///
/// ```dart
/// ComicDivider(label: Text('or'))
/// ```
class ComicDivider extends StatelessWidget {
  /// Creates a [ComicDivider].
  const ComicDivider({
    super.key,
    this.style,
    this.axis = Axis.horizontal,
    this.label,
    this.space = 16,
  });

  /// This divider's style, over [ComicComponentThemes.dividerStyle]: side (the rule: colour and width), padding (the room around it), foreground and textStyle (its label).
  ///
  /// Reads only `foreground`, `edge`, `side`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize` and `textStyle`.
  final ComicStyle? style;

  /// Across the page, or down a row.
  final Axis axis;

  /// Words in the middle of a horizontal rule.
  final Widget? label;

  /// The room on either side of the rule.
  final double space;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context), c = t.colors;
    final look = comicStyleOf([style, t.components.dividerStyle], const {});
    final width = look.side?.width ?? 2;
    // A loose rule on the page: the night issue's cream at night, where the contour's black would sink into the ground.
    final rule = ColoredBox(
      color: look.side?.color ?? look.sideColor ?? c.nightLine,
      child: axis == Axis.horizontal
          ? SizedBox(height: width, width: double.infinity)
          : SizedBox(width: width, height: double.infinity),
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
                      comicWordsStyle(
                        t.type.letter(
                          13,
                          lineHeight: 1.1,
                          color: c.textSecondary,
                          tracking: .08,
                        ),
                        look,
                      ),
                      transform: _upper,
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

/// Where a [ComicTimelineEntry] stands.
enum ComicTimelineStatus {
  /// Done: a drawn disc.
  done,

  /// Now: the caption disc, a size larger.
  current,

  /// Still to come: an open ring.
  upcoming,
}

/// One entry on a [ComicTimeline].
@immutable
class ComicTimelineEntry {
  /// Creates a [ComicTimelineEntry].
  const ComicTimelineEntry(
    this.title, {
    this.time,
    this.body,
    this.step = ComicTimelineStatus.done,
  });

  /// What happened.
  final Widget title;

  /// When, in the caller's words.
  final Widget? time;

  /// More about it.
  final Widget? body;

  /// Done, now, or to come.
  final ComicTimelineStatus step;
}

/// Events down a drawn rail, oldest first: each a disc on the rail (drawn when done, the caption's when now, open
/// when to come) with its title, time and words beside it. The rail is solid up to now and broken after.
///
/// ```dart
/// ComicTimeline(entries: const [ComicTimelineEntry(Text('Pencilled'), time: Text('Mon')), ComicTimelineEntry(Text('Coloured'), time: Text('Today'), step: ComicTimelineStatus.current)])
/// ```
class ComicTimeline extends StatelessWidget {
  /// Creates a [ComicTimeline].
  const ComicTimeline({super.key, this.style, required this.entries});

  /// This timeline's style, over [ComicComponentThemes.timelineStyle]: foreground and textStyle (the titles), edge (the rail), fill (the current step's dot).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize` and `textStyle`.
  final ComicStyle? style;

  /// The events, oldest first.
  final List<ComicTimelineEntry> entries;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context), c = t.colors;
    final look = comicStyleOf([style, t.components.timelineStyle], const {});
    final words = ComicLocalizations.of(context);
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
                      width: _RailInk.width,
                      child: CustomPaint(
                        painter: _RailInk(
                          step: entry.step,
                          first: i == 0,
                          last: i == entries.length - 1,
                          broken: entry.step == ComicTimelineStatus.upcoming,
                          ink:
                              look.sideColor ?? look.side?.color ?? c.nightLine,
                          caption: look.backgroundColor ?? c.caption,
                          ground: c.dark ? c.card : c.paper,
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
                            Semantics(
                              value: switch (entry.step) {
                                ComicTimelineStatus.done => words.stepDone,
                                ComicTimelineStatus.current => words.stepNow,
                                ComicTimelineStatus.upcoming =>
                                  words.stepUpcoming,
                              },
                              child: comicText(
                                entry.title,
                                comicWordsStyle(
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
  });

  final ComicTimelineStatus step;
  final bool first, last, broken;
  final Color ink, caption, ground;

  static const double _top = 11;

  /// The rail is as wide as the current step's ring, rim and all, so its ring starts on the column's edge.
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
      old.ground != ground;
}

/// One term and what it means, in a [ComicDescriptionList].
@immutable
class ComicDescriptionItem {
  /// Creates a [ComicDescriptionItem].
  const ComicDescriptionItem(this.term, this.detail);

  /// What is described.
  final Widget term;

  /// Its description.
  final Widget detail;
}

/// Terms and their details between rules: the term in the lettering over its detail on a phone, beside it on a wider
/// page. A screen reader hears each pair as one.
///
/// ```dart
/// ComicDescriptionList(entries: const [ComicDescriptionItem(Text('Writer'), Text('Ana Ruiz')), ComicDescriptionItem(Text('Pages'), Text('24'))])
/// ```
class ComicDescriptionList extends StatelessWidget {
  /// Creates a [ComicDescriptionList].
  const ComicDescriptionList({
    super.key,
    this.style,
    required this.entries,
    this.besideFrom = 480,
  });

  /// This description list's style, over [ComicComponentThemes.tableStyle]: foreground and textStyle (the details), edge (the rules between entries), padding (each entry).
  ///
  /// Reads only `foreground`, `edge`, `side`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize` and `textStyle`.
  final ComicStyle? style;

  /// The pairs, in reading order.
  final List<ComicDescriptionItem> entries;

  /// The width from which the term stands beside its detail.
  final double besideFrom;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context), c = t.colors;
    final look = comicStyleOf([style, t.components.tableStyle], const {});
    final detail = comicWordsStyle(t.type.body, look);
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
                                  transform: comicUpper,
                                ),
                              ),
                              const SizedBox(width: ComicSpace.gap),
                              Expanded(child: comicText(entry.detail, detail)),
                            ],
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              comicText(
                                entry.term,
                                term,
                                transform: comicUpper,
                              ),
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

/// A screen's whole state in one place: loading, empty, failed or done, each the look's own (the thought balloon's
/// dots, the empty panel, the error panel with its retry, the success caption).
///
/// ```dart
/// ComicStatusView.error(title: Text('The issue did not load'), onRetry: reload)
/// ```
class ComicStatusView extends StatelessWidget {
  /// While the screen's content loads.
  const ComicStatusView.loading({super.key, this.style, this.semanticLabel})
    : _kind = _Status.loading,
      title = null,
      message = null,
      action = null,
      onRetry = null;

  /// When there is nothing to show yet.
  const ComicStatusView.empty({
    super.key,
    this.style,
    required Widget this.title,
    this.message,
    this.action,
  }) : _kind = _Status.empty,
       semanticLabel = null,
       onRetry = null;

  /// When it failed; [onRetry] offers another try.
  const ComicStatusView.error({
    super.key,
    this.style,
    required Widget this.title,
    this.message,
    this.onRetry,
    this.action,
  }) : _kind = _Status.error,
       semanticLabel = null;

  /// When it is done.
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

  /// This status view's style, over [ComicComponentThemes.emptyStateStyle]: handed to the state it shows.
  ///
  /// Reads only `foreground`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize` and `textStyle`.
  final ComicStyle? style;

  /// What is loading, for a screen reader.
  final String? semanticLabel;

  /// The state's heading.
  final Widget? title;

  /// Its words.
  final Widget? message;

  /// An action under the words.
  final Widget? action;

  /// Tries again after a failure.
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

/// One choice on a [ComicActionSheet].
@immutable
class ComicSheetAction<T> {
  /// Creates a [ComicSheetAction].
  const ComicSheetAction(
    this.label, {
    this.labelWidget,
    required this.value,
    this.icon,
    this.isDestructiveAction = false,
    this.enabled = true,
  });

  /// The label as a widget, drawn in its place: a [Text] is lettered as the string is; any other widget is laid out as given. The string stays what a screen reader, type-ahead and search read.
  final Widget? labelWidget;

  /// Its words.
  final String label;

  /// What [showComicActionSheet] returns for it.
  final T value;

  /// An optional glyph before the words.
  final Widget? icon;

  /// Destroys something: the danger tone.
  final bool isDestructiveAction;

  /// Whether it can be taken.
  final bool enabled;
}

/// A short list of choices raised from the page's foot on the bottom sheet's surface, each a full-width row, with a cancel
/// under them. [showComicActionSheet] raises it and returns the chosen value.
///
/// ```dart
/// ComicActionSheet<String>(title: Text('Issue 12'), actions: const [ComicSheetAction('Share', value: 'share')], onSelected: (v) {})
/// ```
class ComicActionSheet<T> extends StatelessWidget {
  /// Creates a [ComicActionSheet].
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

  /// This action sheet's style, over [ComicComponentThemes.sheetStyle]: handed to its [ComicBottomSheet], which reads it over its part theme.
  ///
  /// Reads only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `padding`, `minimumSize`, `maximumSize`, `fixedSize` and `textStyle`.
  final ComicStyle? style;

  /// The choices, in order.
  final List<ComicSheetAction<T>> actions;

  /// Takes a choice.
  final ValueChanged<T> onSelected;

  /// The sheet's heading.
  final Widget? title;

  /// A line under it.
  final Widget? message;

  /// Overrides the localized cancel.
  final String? cancelLabel;

  /// Cancels; closes the route when null.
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
                  style: (t.components.sheetStyle).merge(style),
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

/// An action sheet's row reaching into the sheet's margin by its words' inset ([ComicMenuRowBox]'s 12) on either
/// side, so its words start on the title's and the cancel's edge while its lit part keeps that room round them. The
/// room is painted only ([ComicOutward]): a tap and a screen reader reach the row's box in the column.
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

/// Raises a [ComicActionSheet] and returns the chosen value, or null on cancel or dismissal.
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
}) => showComicBottomSheet<T>(
  context,
  builder: (context) => ComicActionSheet<T>(
    actions: actions,
    title: title,
    message: message,
    cancelLabel: cancelLabel,
    onSelected: (value) => Navigator.pop(context, value),
  ),
);

String _upper(String words) => words.toUpperCase();

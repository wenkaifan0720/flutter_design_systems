import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// How far something in a [MacOs9Timeline] is.
///
/// {@category Status}
enum MacOs9TimelineStatus {
  /// It has happened.
  done,

  /// It happens now.
  current,

  /// It is still to come.
  upcoming,

  /// It went wrong.
  error,
}

/// Something that happened, or will, in a [MacOs9Timeline].
///
/// {@category Status}
@immutable
class MacOs9TimelineEntry {
  /// Tells of something that happened.
  const MacOs9TimelineEntry({
    required this.title,
    this.time,
    this.details,
    this.status = MacOs9TimelineStatus.done,
    this.semanticStatus,
  });

  /// What happened.
  final Widget title;

  /// When.
  final Widget? time;

  /// More about it.
  final Widget? details;

  /// How far it is.
  final MacOs9TimelineStatus status;

  /// What a screen reader says for the [status]; null says it in the user's
  /// language.
  final String? semanticStatus;
}

/// What happened one after another, along a line.
///
/// ```dart
/// MacOs9Timeline(
///   entries: const [
///     MacOs9TimelineEntry(title: Text('Ordered'), time: Text('Monday')),
///     MacOs9TimelineEntry(
///       title: Text('On its way'),
///       status: MacOs9TimelineStatus.current,
///     ),
///     MacOs9TimelineEntry(
///       title: Text('Delivered'),
///       status: MacOs9TimelineStatus.upcoming,
///     ),
///   ],
/// )
/// ```
///
/// {@category Status}
class MacOs9Timeline extends StatelessWidget {
  /// Draws [entries] from the first to the last.
  const MacOs9Timeline({super.key, required this.entries, this.style});

  /// What happened.
  final List<MacOs9TimelineEntry> entries;

  /// How the titles look where they differ from
  /// [MacOs9ThemeData.timelineStyle].
  final MacOs9Style? style;

  static final MacOs9Picture _tick = MacOs9Picture(const [
    '....I',
    '...II',
    'I.II.',
    'III..',
    '.I...',
  ]);

  static final MacOs9Picture _cross = MacOs9Picture(const [
    'I...I',
    '.I.I.',
    '..I..',
    '.I.I.',
    'I...I',
  ]);

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (i, entry) in entries.indexed)
        _entry(context, entry, isLast: i == entries.length - 1),
    ],
  );

  Widget _entry(
    BuildContext context,
    MacOs9TimelineEntry entry, {
    required bool isLast,
  }) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final status = entry.status;
    final look = MacOs9StyleOf(
      [style, theme.timelineStyle],
      {
        if (status == MacOs9TimelineStatus.current) WidgetState.selected,
        if (status == MacOs9TimelineStatus.error) WidgetState.error,
      },
    );
    final text = look.text(theme.textTheme.body);
    final times = macOs9TimesOf(context, text);
    final line = macOs9LineOf(context, text);
    final touched = MacOs9Theme.isTouched(context);
    final size = (touched ? 15 : 11) * times;
    final top = math.max(0, (line - size) ~/ 2);
    final words = RawWidgetsLocalizations.of(context);
    final said =
        entry.semanticStatus ??
        switch (status) {
          MacOs9TimelineStatus.done => null,
          MacOs9TimelineStatus.current => words.workStateLabel(
            RawWorkState.working,
          ),
          MacOs9TimelineStatus.upcoming => words.workStateLabel(
            RawWorkState.waiting,
          ),
          MacOs9TimelineStatus.error => words.workStateLabel(
            RawWorkState.failed,
          ),
        };
    return MergeSemantics(
      child: Semantics(
        value: said == '' ? null : said,
        child: MacOs9Paint(
          painter: (canvas) {
            final middle = size ~/ 2;
            if (!isLast) {
              canvas.rect(
                middle,
                top + size + 2,
                1,
                canvas.height - size - 4 + math.min(0, top),
                c.shades[7],
              );
            }
            const white = Color(0xFFFFFFFF);
            final (fill, sign) = switch (status) {
              MacOs9TimelineStatus.done => (const Color(0xFF339933), _tick),
              MacOs9TimelineStatus.current => (c.accent.dark, null),
              MacOs9TimelineStatus.upcoming => (c.list, null),
              MacOs9TimelineStatus.error => (const Color(0xFFDD0000), _cross),
            };
            macOs9Disc(canvas, 0, top, size, macOs9BoxLine(c));
            macOs9Disc(canvas, 1, top + 1, size - 2, fill);
            if (sign != null) {
              canvas.picture(
                sign,
                (size - 5 * times) ~/ 2,
                top + (size - 5 * times) ~/ 2,
                c,
                color: white,
                times: times,
              );
            } else if (status == MacOs9TimelineStatus.current) {
              final dot = size ~/ 3 | 1;
              macOs9Disc(
                canvas,
                (size - dot) ~/ 2,
                top + (size - dot) ~/ 2,
                dot,
                white,
              );
            }
          },
          child: macOs9Padding(
            context,
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                macOs9Label(
                  entry.title,
                  style: text,
                  color:
                      look.foregroundColor ??
                      (status == MacOs9TimelineStatus.upcoming
                          ? c.secondaryText
                          : c.text),
                  maxLines: null,
                ),
                if (entry.time case final time?)
                  macOs9Label(
                    time,
                    style: theme.textTheme.caption,
                    color: c.secondaryText,
                    maxLines: null,
                  ),
                if (entry.details case final details?)
                  macOs9Padding(
                    context,
                    macOs9Label(
                      details,
                      style: theme.textTheme.list,
                      color: c.text,
                      maxLines: null,
                    ),
                    top: 2,
                  ),
              ],
            ),
            start: size + 8 * times,
            bottom: isLast ? 0 : (touched ? 18 : 12),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('entries', entries.length))
      ..add(
        DiagnosticsProperty<MacOs9Style>('style', style, defaultValue: null),
      );
  }
}

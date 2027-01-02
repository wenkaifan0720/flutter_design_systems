import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// How far something in a [Win95Timeline] is.
///
/// {@category Status}
enum Win95TimelineStatus {
  /// It has happened.
  done,

  /// It happens now.
  current,

  /// It is still to come.
  upcoming,

  /// It went wrong.
  error,
}

/// Something that happened, or will, in a [Win95Timeline].
///
/// {@category Status}
@immutable
class Win95TimelineEntry {
  /// Tells of something that happened.
  const Win95TimelineEntry({
    required this.title,
    this.time,
    this.details,
    this.status = Win95TimelineStatus.done,
    this.semanticStatus,
  });

  /// What happened.
  final Widget title;

  /// When.
  final Widget? time;

  /// More about it.
  final Widget? details;

  /// How far it is.
  final Win95TimelineStatus status;

  /// What a screen reader says for the [status], if the text of the language
  /// doesn't fit.
  final String? semanticStatus;
}

/// What happened one after another, along a line.
///
/// ```dart
/// Win95Timeline(
///   entries: const [
///     Win95TimelineEntry(title: Text('Ordered'), time: Text('Monday')),
///     Win95TimelineEntry(
///       title: Text('On its way'),
///       status: Win95TimelineStatus.current,
///     ),
///     Win95TimelineEntry(
///       title: Text('Delivered'),
///       status: Win95TimelineStatus.upcoming,
///     ),
///   ],
/// )
/// ```
///
/// {@category Status}
class Win95Timeline extends StatelessWidget {
  /// Draws [entries] from the first to the last.
  const Win95Timeline({super.key, required this.entries, this.style});

  /// What happened.
  final List<Win95TimelineEntry> entries;

  /// How the titles look where they differ from
  /// [Win95ThemeData.timelineStyle].
  final Win95Style? style;

  static final Win95Bitmap _tick = Win95Bitmap(const [
    '....#',
    '...##',
    '#.##.',
    '###..',
    '.#...',
  ]);

  static final Win95Bitmap _cross = Win95Bitmap(const [
    '#...#',
    '.#.#.',
    '..#..',
    '.#.#.',
    '#...#',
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
    Win95TimelineEntry entry, {
    required bool isLast,
  }) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final status = entry.status;
    final look = Win95StyleOf(
      [style, theme.timelineStyle],
      {
        if (status == Win95TimelineStatus.current) WidgetState.selected,
        if (status == Win95TimelineStatus.error) WidgetState.error,
      },
    );
    final text = look.text(theme.textTheme.body);
    final times = win95TimesOf(context, text);
    final line = win95LineOf(context, text);
    final touched = Win95Theme.isTouched(context);
    final size = (touched ? 15 : 11) * times;
    final top = math.max(0, (line - size) ~/ 2);
    final words = RawWidgetsLocalizations.of(context);
    final said =
        entry.semanticStatus ??
        switch (status) {
          Win95TimelineStatus.done => null,
          Win95TimelineStatus.current => words.workStateLabel(
            RawWorkState.working,
          ),
          Win95TimelineStatus.upcoming => words.workStateLabel(
            RawWorkState.waiting,
          ),
          Win95TimelineStatus.error => words.workStateLabel(
            RawWorkState.failed,
          ),
        };
    return MergeSemantics(
      child: Semantics(
        value: said == '' ? null : said,
        child: Win95Paint(
          painter: (canvas) {
            final middle = size ~/ 2;
            if (!isLast) {
              canvas.rect(
                middle,
                top + size + 2,
                1,
                canvas.height - size - 4 + math.min(0, top),
                c.treeLine,
              );
            }
            const white = Color(0xFFFFFFFF);
            final (fill, sign) = switch (status) {
              Win95TimelineStatus.done => (const Color(0xFF008000), _tick),
              Win95TimelineStatus.current => (const Color(0xFF0000C0), null),
              Win95TimelineStatus.upcoming => (c.field, null),
              Win95TimelineStatus.error => (const Color(0xFFD00000), _cross),
            };
            win95Disc(canvas, 0, top, size, c.isDark ? c.light : c.darkShadow);
            win95Disc(canvas, 1, top + 1, size - 2, fill);
            if (sign != null) {
              canvas.bitmap(
                sign,
                (size - 5 * times) ~/ 2,
                top + (size - 5 * times) ~/ 2,
                white,
                times: times,
              );
            } else if (status == Win95TimelineStatus.current) {
              final dot = size ~/ 3 | 1;
              win95Disc(
                canvas,
                (size - dot) ~/ 2,
                top + (size - dot) ~/ 2,
                dot,
                white,
              );
            }
          },
          child: win95Padding(
            context,
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                win95Label(
                  context,
                  entry.title,
                  style: text,
                  color:
                      look.foregroundColor ??
                      (status == Win95TimelineStatus.upcoming
                          ? c.secondaryText
                          : c.text),
                  maxLines: null,
                ),
                if (entry.time case final time?)
                  win95Label(
                    context,
                    time,
                    style: theme.textTheme.caption,
                    color: c.secondaryText,
                    maxLines: null,
                  ),
                if (entry.details case final details?)
                  win95Padding(
                    context,
                    win95Label(
                      context,
                      details,
                      style: theme.textTheme.body,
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
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
      );
  }
}

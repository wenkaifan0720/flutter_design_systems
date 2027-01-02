import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'unroll.dart';

export 'package:ui_core/ui_core.dart'
    show RawContentsController, RawContentsEntry, RawContentsHeading;

/// A long page with a list of its sections beside it.
///
/// The list marks the section one reads and goes to the one that is pressed.
/// Where the window is too narrow for it, a bar above the page opens it. The
/// sections are the [RawContentsHeading]s in [child].
///
/// ```dart
/// Win95Contents(
///   child: SingleChildScrollView(
///     child: Column(
///       children: [
///         for (final (title, text) in chapters) ...[
///           RawContentsHeading(label: title, child: Text(title)),
///           Text(text),
///         ],
///       ],
///     ),
///   ),
/// )
/// ```
///
/// {@category Navigation}
class Win95Contents extends StatelessWidget {
  /// Puts the list beside [child].
  const Win95Contents({
    super.key,
    this.controller,
    this.onChanged,
    this.maxPageWidth = 560,
    this.style,
    required this.child,
  });

  /// Goes to a section from elsewhere.
  final RawContentsController? controller;

  /// Called with the section that one has come to.
  final ValueChanged<RawContentsEntry>? onChanged;

  /// The most that the page is wide.
  final double maxPageWidth;

  /// How the list looks where it differs from [Win95ThemeData.listStyle].
  final Win95Style? style;

  /// The page; it scrolls.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final grid = Win95Grid.of(context);
    final text = Win95Theme.of(context).textTheme.body;
    return RawContents(
      controller: controller,
      onChanged: onChanged,
      sideWidth: grid.size(170 * win95TimesOf(context, text)),
      minPageWidth: grid.size(320),
      maxPageWidth: maxPageWidth,
      sideBuilder: (context, contents) => win95Padding(
        context,
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ExcludeSemantics(
              child: win95Padding(
                context,
                win95Label(
                  context,
                  Text(RawWidgetsLocalizations.of(context).contentsLabel),
                  style: Win95Theme.of(context).textTheme.body,
                  color: Win95Theme.of(context).colors.text,
                ),
                start: 6,
                bottom: 4,
              ),
            ),
            Flexible(
              child: Win95Paint(
                painter: (canvas) =>
                    win95ListFrame(canvas, Win95Theme.of(context).colors),
                child: Padding(
                  padding: EdgeInsets.all(grid.size(2)),
                  child: _list(contents),
                ),
              ),
            ),
          ],
        ),
        start: 10,
        top: 10,
        end: 4,
        bottom: 10,
      ),
      topBuilder: (context, contents) => RawContentsMenu(
        contents: contents,
        pagePadding: grid.size(Win95Theme.isTouched(context) ? 12 : 10),
        gap: grid.size(1),
        buttonBuilder: (context, anchor, margin) => RawButton(
          onPressed: anchor.toggle,
          expanded: anchor.isOpen,
          mouseCursor: win95Cursor([style]),
          builder: (context, states, _) =>
              _bar(context, contents, states, isOpen: anchor.isOpen),
        ),
        overlayBuilder: (context, info) => Win95Unroll(
          animation: info.animation,
          child: Win95Paint(
            painter: (canvas) {
              final c = Win95Theme.of(context).colors;
              canvas
                ..rect(0, 0, canvas.width, canvas.height, c.face)
                ..edge(Win95Edge.window, c);
            },
            child: ConstrainedBox(
              constraints: BoxConstraints.loose(info.maxSize),
              child: Padding(
                padding: EdgeInsets.all(grid.size(3)),
                child: _list(contents, close: info.close),
              ),
            ),
          ),
        ),
      ),
      child: child,
    );
  }

  Widget _list(RawContentsDetails contents, {VoidCallback? close}) =>
      RawContentsList(
        contents: contents,
        markDuration: Duration.zero,
        markBuilder: (context) => const SizedBox.shrink(),
        onShown: close == null ? null : (_) => close(),
        entryBuilder: (context, entry, states) => _entry(
          context,
          entry,
          contents.depthOf(entry),
          states,
          close != null,
        ),
      );

  Widget _entry(
    BuildContext context,
    RawContentsEntry entry,
    int depth,
    Set<WidgetState> own,
    bool isInMenu,
  ) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final states = own;
    final look = Win95StyleOf([style, theme.listStyle], states);
    final open = states.contains(WidgetState.selected);
    final lit =
        states.contains(WidgetState.pressed) ||
        isInMenu &&
            (states.contains(WidgetState.hovered) ||
                states.contains(WidgetState.focused));
    final text = look.text(theme.textTheme.body);
    final line = win95LineOf(context, text);
    final height = win95RowHeight(context, line + 4);
    final above = (height - line) ~/ 2;
    final ink =
        look.foregroundColor ??
        (lit || open && !isInMenu
            ? c.onSelection
            : isInMenu
            ? c.text
            : c.fieldText);
    return Win95Paint(
      minSize: (0, height),
      painter: (canvas) {
        final w = canvas.width, h = canvas.height;
        if (lit || open && !isInMenu) {
          canvas.rect(0, 0, w, h, look.backgroundColor ?? c.selection);
        }
        if (open && isInMenu) {
          canvas.bitmap(win95Tick, 4, (h - 7) ~/ 2, ink);
        }
        if (states.contains(WidgetState.focused) && !isInMenu) {
          canvas.dots(0, 0, w, h, open ? c.focusOnSelection : c.fieldText);
        }
      },
      child: win95Padding(
        context,
        win95Label(
          context,
          Text(entry.label),
          style: text,
          color: ink,
          maxLines: null,
        ),
        start: (isInMenu ? 18 : 4) + 12 * depth,
        top: above,
        end: 6,
        bottom: height - line - above,
      ),
    );
  }

  Widget _bar(
    BuildContext context,
    RawContentsDetails contents,
    Set<WidgetState> states, {
    required bool isOpen,
  }) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final grid = Win95Grid.of(context);
    final text = theme.textTheme.body;
    final line = win95LineOf(context, text);
    final times = win95TimesOf(context, text);
    final height = win95RowHeight(context, line + 8);
    final pressed = isOpen || states.contains(WidgetState.pressed);
    final above = (height - line) ~/ 2;
    return Win95Paint(
      minSize: (0, height),
      painter: (canvas) {
        final w = canvas.width, h = canvas.height;
        canvas
          ..rect(0, 0, w, h, c.face)
          ..edge(pressed ? Win95Edge.pressed : Win95Edge.button, c);
        if (states.contains(WidgetState.focused)) {
          canvas.dots(3, 3, w - 6, h - 6, c.text);
        }
      },
      child: win95Padding(
        context,
        Row(
          children: [
            Expanded(
              child: RawContentsTitle(
                contents: contents,
                style: text.copyWith(color: c.secondaryText),
                sectionStyle: text.copyWith(color: c.text),
              ),
            ),
            SizedBox(width: grid.size(8)),
            Win95Paint(
              size: (7 * times, 4 * times),
              painter: (canvas) =>
                  canvas.bitmap(win95ArrowDown, 0, 0, c.text, times: times),
            ),
          ],
        ),
        start: Win95Theme.isTouched(context) ? 12 : 10,
        top: above,
        end: Win95Theme.isTouched(context) ? 12 : 10,
        bottom: height - line - above,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('maxPageWidth', maxPageWidth))
      ..add(
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
      );
  }
}

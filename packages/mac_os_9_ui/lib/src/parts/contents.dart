import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../grid/row.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'menu_surface.dart';
import 'window_scope.dart';

export 'package:ui_core/ui_core.dart'
    show RawContentsController, RawContentsEntry, RawContentsHeading;

/// A long page with a list of its sections beside it.
///
/// The list marks the section one reads and goes to the one that is pressed.
/// Where the window is too narrow for it, a bar above the page opens it. The
/// sections are the [RawContentsHeading]s in [child].
///
/// ```dart
/// MacOs9Contents(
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
class MacOs9Contents extends StatelessWidget {
  /// Puts the list beside [child].
  const MacOs9Contents({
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

  /// How the list looks where it differs from [MacOs9ThemeData.listStyle].
  final MacOs9Style? style;

  /// The page; it scrolls.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final grid = MacOs9Grid.of(context);
    final text = MacOs9Theme.of(context).textTheme.list;
    return RawContents(
      controller: controller,
      onChanged: onChanged,
      sideWidth: grid.size(170 * macOs9TimesOf(context, text)),
      minPageWidth: grid.size(320),
      maxPageWidth: maxPageWidth,
      sideBuilder: (context, contents) => macOs9Padding(
        context,
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ExcludeSemantics(
              child: macOs9Padding(
                context,
                macOs9Label(
                  Text(RawWidgetsLocalizations.of(context).contentsLabel),
                  style: MacOs9Theme.of(context).textTheme.body,
                  color: MacOs9Theme.of(context).colors.text,
                ),
                start: 6,
                bottom: 4,
              ),
            ),
            Flexible(child: _list(contents)),
          ],
        ),
        start: 10,
        top: 10,
        end: 4,
        bottom: 10,
      ),
      topBuilder: (context, contents) => RawContentsMenu(
        contents: contents,
        pagePadding: grid.size(MacOs9Theme.isTouched(context) ? 16 : 10),
        gap: grid.size(1),
        buttonBuilder: (context, anchor, margin) => RawButton(
          onPressed: anchor.toggle,
          expanded: anchor.isOpen,
          mouseCursor: macOs9Cursor([style]),
          builder: (context, states, _) => _bar(
            context,
            contents,
            macOs9Shown(context, states),
            grid.round(margin),
            isOpen: anchor.isOpen,
          ),
        ),
        overlayBuilder: (context, info) => MacOs9MenuSurface(
          maxSize: info.maxSize,
          hugs: false,
          rows: [_list(contents, close: info.close)],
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
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final states = macOs9Shown(context, own);
    final look = MacOs9StyleOf([style, theme.listStyle], states);
    final open = states.contains(WidgetState.selected);
    final lit =
        states.contains(WidgetState.pressed) ||
        isInMenu &&
            (states.contains(WidgetState.hovered) ||
                states.contains(WidgetState.focused));
    final text = look.text(theme.textTheme.list);
    final line = macOs9LineOf(context, text);
    final height = macOs9RowHeight(context, line + 4);
    final above = (height - line) ~/ 2;
    return MacOs9Paint(
      minSize: (0, height),
      painter: (canvas) {
        final w = canvas.width, h = canvas.height;
        if (lit || open) {
          canvas.rect(0, 0, w, h, lit ? c.highlight : c.selection);
        }
        if (states.contains(WidgetState.focused) && !isInMenu) {
          canvas.outline(0, 0, w, h, c.focus);
        }
      },
      child: macOs9Padding(
        context,
        macOs9Label(
          Text(entry.label),
          style: text,
          color: lit ? c.onPressed : look.foregroundColor ?? c.text,
          maxLines: null,
        ),
        start: 6 + 12 * depth,
        top: above,
        end: 6,
        bottom: height - line - above,
      ),
    );
  }

  Widget _bar(
    BuildContext context,
    RawContentsDetails contents,
    Set<WidgetState> states,
    int margin, {
    required bool isOpen,
  }) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors, s = c.shades;
    final grid = MacOs9Grid.of(context);
    final text = theme.textTheme.body;
    final line = macOs9LineOf(context, text);
    final times = macOs9TimesOf(context, text);
    final height = macOs9RowHeight(context, line + 8);
    final pressed = isOpen || states.contains(WidgetState.pressed);
    final above = (height - line) ~/ 2;
    return MacOs9Paint(
      minSize: (0, height),
      painter: (canvas) {
        final w = canvas.width, h = canvas.height;
        canvas
          ..rect(0, 0, w, h, pressed ? s[11] : c.face)
          ..rect(0, 0, w, 1, pressed ? s[9] : s[15])
          ..rect(0, h - 2, w, 1, s[9])
          ..rect(0, h - 1, w, 1, s[0]);
        if (states.contains(WidgetState.focused)) {
          canvas
            ..outline(1, 1, w - 2, h - 3, c.focus)
            ..outline(2, 2, w - 4, h - 5, c.focus);
        }
      },
      child: macOs9Padding(
        context,
        MacOs9Row(
          children: [
            Expanded(
              child: RawContentsTitle(
                contents: contents,
                style: text.copyWith(color: c.secondaryText),
                sectionStyle: text.copyWith(color: c.text),
              ),
            ),
            SizedBox(width: grid.size(8)),
            MacOs9Paint(
              size: (7 * times, 4 * times),
              painter: (canvas) => canvas.picture(
                macOs9ArrowDown,
                0,
                0,
                c,
                color: c.text,
                times: times,
              ),
            ),
          ],
        ),
        start: margin,
        top: above,
        end: margin,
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
        DiagnosticsProperty<MacOs9Style>('style', style, defaultValue: null),
      );
  }
}

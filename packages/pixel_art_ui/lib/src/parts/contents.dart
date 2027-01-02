/// The contents of a page: "On this page".
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../grid/shape.dart';
import '../icons/icons.dart';
import '../theme/materials.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'focus.dart';
import 'overlays.dart';

export 'package:ui_core/ui_core.dart'
    show RawContentsController, RawContentsEntry, RawContentsHeading;

/// Shows the headings of a long page in a list, which marks the one that is read
/// and goes to any of them.
///
/// The list stands at the side of a wide page. On a narrow one a button above
/// it, with the name of the section, opens the list.
///
/// It finds the headings by itself: each [PixelSectionHeader] on the page, and
/// each title in a [RawContentsHeading].
///
/// ```dart
/// const PixelContents(
///   child: SingleChildScrollView(
///     child: Column(
///       crossAxisAlignment: CrossAxisAlignment.stretch,
///       children: [
///         PixelSectionHeader(Text('Install')),
///         Text('Add the package.'),
///         PixelSectionHeader(Text('Configure')),
///         Text('Choose a theme.'),
///       ],
///     ),
///   ),
/// )
/// ```
///
/// A long article that is built as it is read names its headings by their row:
///
/// ```dart
/// PixelContents(
///   child: CustomScrollView(
///     slivers: [
///       RawSliverList.builder(
///         headings: const {
///           0: RawContentsEntry('Install'),
///           40: RawContentsEntry('Configure'),
///         },
///         itemCount: 90,
///         itemBuilder: (context, index) => Text('Paragraph $index'),
///       ),
///     ],
///   ),
/// )
/// ```
///
/// {@category Navigation}
class PixelContents extends StatelessWidget {
  /// Shows the headings of [child].
  const PixelContents({
    super.key,
    this.controller,
    this.onChanged,
    this.maxPageWidth = 720,
    required this.child,
  });

  /// Goes to a heading by its id, such as for a link, and knows which one is
  /// read.
  final RawContentsController? controller;

  /// Called with the heading that is read when people rest at another one, such
  /// as to put it in the address of the page.
  final ValueChanged<RawContentsEntry>? onChanged;

  /// How wide the page is at most. In more room it stands in the middle, together
  /// with its list, and a wheel beside them scrolls it too.
  final double maxPageWidth;

  /// The page, with its scroll view.
  final Widget child;

  @override
  Widget build(BuildContext context) => RawContents(
    controller: controller,
    onChanged: onChanged,
    sideWidth: math.min(300, MediaQuery.textScalerOf(context).scale(200)),
    minPageWidth: 640,
    maxPageWidth: maxPageWidth,
    sideBuilder: (context, contents) => _Side(contents: contents),
    topBuilder: (context, contents) => _Top(contents: contents),
    child: child,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<RawContentsController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(ObjectFlagProperty.has('onChanged', onChanged))
      ..add(DoubleProperty('maxPageWidth', maxPageWidth, defaultValue: 720));
  }
}

class _Side extends StatelessWidget {
  const _Side({required this.contents});

  final RawContentsDetails contents;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context), grid = PixelGrid.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 16, top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The list has this name already.
          ExcludeSemantics(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                grid.art(7),
                0,
                grid.art(5),
                grid.art(3),
              ),
              child: pixelLabel(
                Text(RawWidgetsLocalizations.of(context).contentsLabel),
                style: theme.textTheme.caption,
                color: theme.colors.textMuted,
                maxLines: null,
              ),
            ),
          ),
          Flexible(child: _List(contents: contents)),
        ],
      ),
    );
  }
}

class _List extends StatelessWidget {
  const _List({required this.contents, this.onShown});

  final RawContentsDetails contents;
  // Null beside the page.
  final ValueChanged<RawContentsEntry>? onShown;

  @override
  Widget build(BuildContext context) => RawContentsList(
    contents: contents,
    padding: EdgeInsets.only(
      bottom: onShown == null ? MediaQuery.paddingOf(context).bottom : 0,
    ),
    mouseCursor: SystemMouseCursors.click,
    onShown: onShown,
    entryBuilder: (context, entry, states) =>
        _Entry(entry: entry, depth: contents.depthOf(entry), states: states),
  );
}

class _Entry extends StatelessWidget {
  const _Entry({
    required this.entry,
    required this.depth,
    required this.states,
  });

  final RawContentsEntry entry;
  final int depth;
  final Set<WidgetState> states;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context), c = theme.colors;
    final grid = PixelGrid.of(context);
    final isRead = states.contains(WidgetState.selected);
    final pressed = states.contains(WidgetState.pressed);
    final hovered = states.contains(WidgetState.hovered);
    return RawTapTargetPadding(
      minSize: Size(0, RawTapTargets.of(context).sizeOn().height),
      child: PixelFocusMark(
        shown: states.contains(WidgetState.focused),
        // As the place of a side navigation: a well with a marker at its start.
        child: PixelPaint(
          minSize: (0, pixelLeast(theme, 16)),
          painter: (canvas) {
            if (isRead) {
              canvas
                ..well(
                  colors: c,
                  effects: theme.relief,
                  corner: PixelCorners.small,
                )
                ..startRect(1, 2, 2, canvas.height - 4, c.fill.face);
            } else if (pressed || hovered) {
              canvas.dither(
                0,
                0,
                canvas.width,
                canvas.height,
                pressed ? c.well.band : c.well.light,
                pressed ? 16 : 8,
              );
            }
          },
          child: Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              grid.art(7 + depth * 6),
              grid.art(3),
              grid.art(5),
              grid.art(3),
            ),
            child: pixelLabel(
              Text(entry.label),
              style: theme.textTheme.label,
              color: isRead ? c.text : c.textMuted,
              maxLines: null,
            ),
          ),
        ),
      ),
    );
  }
}

class _Top extends StatelessWidget {
  const _Top({required this.contents});

  final RawContentsDetails contents;

  @override
  Widget build(BuildContext context) => RawContentsMenu(
    contents: contents,
    pagePadding: 16,
    buttonBuilder: (context, anchor, margin) => RawButton(
      onPressed: anchor.toggle,
      expanded: anchor.isOpen,
      mouseCursor: SystemMouseCursors.click,
      builder: (context, states, _) =>
          _face(context, states, margin, isOpen: anchor.isOpen),
    ),
    overlayBuilder: (context, info) => PixelPopoverWindow(
      animation: info.animation,
      side: info.side,
      child: _List(contents: contents, onShown: (_) => info.close()),
    ),
  );

  Widget _face(
    BuildContext context,
    Set<WidgetState> states,
    double margin, {
    required bool isOpen,
  }) {
    final theme = PixelTheme.of(context), c = theme.colors;
    final grid = PixelGrid.of(context);
    final pressed = states.contains(WidgetState.pressed);
    final inside = math.min(margin, grid.art(4));
    return PixelPaint(
      painter: (canvas) => canvas
        ..rect(0, 0, canvas.width, canvas.height, c.surface.face)
        ..rect(0, canvas.height - 1, canvas.width, 1, c.edge),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          margin - inside,
          grid.art(1),
          margin - inside,
          grid.art(2),
        ),
        child: PixelFocusMark(
          shown: states.contains(WidgetState.focused),
          child: PixelPaint(
            minSize: (0, pixelLeast(theme, 16)),
            painter: (canvas) {
              if (pressed || states.contains(WidgetState.hovered)) {
                canvas.dither(
                  0,
                  0,
                  canvas.width,
                  canvas.height,
                  pressed ? c.well.band : c.well.light,
                  pressed ? 16 : 8,
                );
              }
            },
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: inside,
                vertical: grid.art(3),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: RawContentsTitle(
                      contents: contents,
                      style: theme.textTheme.label.copyWith(color: c.textMuted),
                      sectionStyle: theme.textTheme.label.copyWith(
                        color: c.text,
                      ),
                    ),
                  ),
                  const PixelGapX(3),
                  PixelIcon(
                    isOpen ? PixelIcons.collapse : PixelIcons.expand,
                    color: c.textMuted,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

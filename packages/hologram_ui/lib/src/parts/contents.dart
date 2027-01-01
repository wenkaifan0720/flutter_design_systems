/// The contents of a page: "On this page".
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/light.dart';
import '../material/surface.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'menu.dart';

export 'package:ui_core/ui_core.dart'
    show RawContentsController, RawContentsEntry, RawContentsHeading;

/// Shows the headings of a long page in a list, which marks the one that is read
/// and goes to any of them.
///
/// The list stands at the side of a wide page. On a narrow one a button above
/// it, with the name of the section, opens the list.
///
/// It finds the headings by itself: each [HologramSectionHeader] on the page, and
/// each title in a [RawContentsHeading].
///
/// ```dart
/// const HologramContents(
///   child: SingleChildScrollView(
///     child: Column(
///       crossAxisAlignment: CrossAxisAlignment.stretch,
///       children: [
///         HologramSectionHeader(Text('Install')),
///         Text('Add the package.'),
///         HologramSectionHeader(Text('Configure')),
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
/// HologramContents(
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
class HologramContents extends StatelessWidget {
  /// Shows the headings of [child].
  const HologramContents({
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
    final theme = HologramTheme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 16, top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The list has this name already.
          ExcludeSemantics(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                RawWidgetsLocalizations.of(context).contentsLabel,
                style: theme.textTheme.label.copyWith(
                  color: theme.colors.inkMuted,
                ),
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
    padding: onShown == null
        // Room for the light round the one that is read.
        ? EdgeInsets.fromLTRB(4, 4, 4, 4 + MediaQuery.paddingOf(context).bottom)
        : const EdgeInsets.all(6),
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
    final theme = HologramTheme.of(context), c = theme.colors;
    return HologramSurface(
      kind: HologramSurfaceKind.segment,
      states: states,
      radius: hologramCorner(theme, 8),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: math.max(36, RawTapTargets.of(context).sizeOn().height),
        ),
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(12 + depth * 16, 8, 12, 8),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            heightFactor: 1,
            child: Text(
              entry.label,
              style: theme.textTheme.label.copyWith(
                color: states.contains(WidgetState.selected)
                    ? c.ink
                    : c.inkMuted,
              ),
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
      builder: (context, states, _) =>
          _face(context, states, margin, isOpen: anchor.isOpen),
    ),
    overlayBuilder: (context, info) => HologramPanel(
      animation: info.animation,
      buildDown: info.side == RawPopoverSide.below,
      child: _List(contents: contents, onShown: (_) => info.close()),
    ),
  );

  Widget _face(
    BuildContext context,
    Set<WidgetState> states,
    double margin, {
    required bool isOpen,
  }) {
    final theme = HologramTheme.of(context), c = theme.colors;
    return ColoredBox(
      color: c.room,
      child: HologramSurface(
        kind: HologramSurfaceKind.header,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: math.max(0, margin - 12),
            vertical: 4,
          ),
          child: HologramSurface(
            kind: HologramSurfaceKind.quiet,
            states: states,
            radius: theme.controlRadius,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 40),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: math.min(margin, 12),
                  vertical: 8,
                ),
                child: Row(
                  spacing: 8,
                  children: [
                    Expanded(
                      child: RawContentsTitle(
                        contents: contents,
                        style: theme.textTheme.secondary.copyWith(
                          color: c.inkMuted,
                        ),
                        sectionStyle: theme.textTheme.label.copyWith(
                          color: c.ink,
                        ),
                      ),
                    ),
                    IconTheme.merge(
                      data: IconThemeData(
                        color: c.inkMuted,
                        size: hologramGlyphSize(context, 18),
                      ),
                      child: HologramTheme.glyph(
                        context,
                        isOpen ? RawGlyph.collapse : RawGlyph.expand,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

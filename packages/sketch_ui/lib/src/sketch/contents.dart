/// The contents of a page: "On this page".
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'icons.dart';
import 'parts/menu.dart';
import 'pencil.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawContentsController, RawContentsEntry, RawContentsHeading;

/// Shows the headings of a long page in a list, which marks the one that is read
/// and goes to any of them.
///
/// The list stands at the side of a wide page. On a narrow one a button above
/// it, with the name of the section, opens the list.
///
/// It finds the headings by itself: each [SketchSectionHeader] on the page, and
/// each title in a [RawContentsHeading].
///
/// ```dart
/// const SketchContents(
///   child: SingleChildScrollView(
///     child: Column(
///       crossAxisAlignment: CrossAxisAlignment.stretch,
///       children: [
///         SketchSectionHeader(Text('Install')),
///         Text('Add the package.'),
///         SketchSectionHeader(Text('Configure')),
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
/// SketchContents(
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
class SketchContents extends StatelessWidget {
  /// Shows the headings of [child].
  const SketchContents({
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
    final theme = SketchTheme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        start: SketchSpacing.regular,
        top: SketchSpacing.large,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The list has this name already.
          ExcludeSemantics(
            child: Padding(
              padding: const EdgeInsets.only(
                left: SketchSpacing.medium + 2,
                right: SketchSpacing.medium + 2,
                bottom: SketchSpacing.small,
              ),
              child: Text(
                RawWidgetsLocalizations.of(context).contentsLabel,
                style: theme.textTheme.label.copyWith(
                  color: theme.colors.textMuted,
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
    padding: EdgeInsets.fromLTRB(
      2,
      2,
      2,
      2 + (onShown == null ? MediaQuery.paddingOf(context).bottom : 0),
    ),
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
    final theme = SketchTheme.of(context), c = theme.colors;
    final isRead = states.contains(WidgetState.selected);
    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: math.max(36, RawTapTargets.of(context).sizeOn().height),
      ),
      // In a pencil line, as the current place in a side navigation.
      child: SketchFrame(
        seed: sketchSeed('contents${entry.label}'),
        decoration: SketchDecoration(
          fill: isRead ? SketchColors.mix(c.accent, 0.09, c.surface) : null,
          edge: isRead ? c.pencil : null,
          emphasis: isRead ? 1 : 0,
          stroke: theme.stroke,
          overlay: states.contains(WidgetState.pressed)
              ? c.pressOverlay
              : states.contains(WidgetState.hovered)
              ? c.hoverOverlay
              : null,
          radii: theme.radiiFor(
            const RawCorners.all(RawCorner.small),
            const Size(200, 36),
          ),
        ),
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            SketchSpacing.medium + depth * SketchSpacing.regular,
            SketchSpacing.small,
            SketchSpacing.medium,
            SketchSpacing.small,
          ),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            heightFactor: 1,
            child: SketchScribble(
              shown: states.contains(WidgetState.focused),
              seed: sketchSeed(entry.label),
              child: Text(
                entry.label,
                style: theme.textTheme.label.copyWith(
                  color: isRead ? c.text : c.textMuted,
                ),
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
    pagePadding: SketchSpacing.pageMargin(MediaQuery.widthOf(context)),
    buttonBuilder: (context, anchor, margin) => RawButton(
      onPressed: anchor.toggle,
      expanded: anchor.isOpen,
      builder: (context, states, _) =>
          _face(context, states, margin, isOpen: anchor.isOpen),
    ),
    overlayBuilder: (context, info) => SketchPanelReveal(
      animation: info.animation,
      below: info.side != RawPopoverSide.above,
      child: SketchPanel(
        child: _List(contents: contents, onShown: (_) => info.close()),
      ),
    ),
  );

  Widget _face(
    BuildContext context,
    Set<WidgetState> states,
    double margin, {
    required bool isOpen,
  }) {
    final theme = SketchTheme.of(context), c = theme.colors;
    return SketchRule(
      color: c.pencil,
      width: 1.2,
      seed: sketchSeed('contents'),
      child: ColoredBox(
        color: states.contains(WidgetState.pressed)
            ? Color.alphaBlend(c.pressOverlay, c.paper)
            : states.contains(WidgetState.hovered)
            ? Color.alphaBlend(c.hoverOverlay, c.paper)
            : c.paper,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: margin,
              vertical: SketchSpacing.small,
            ),
            child: Row(
              spacing: SketchSpacing.small,
              children: [
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    heightFactor: 1,
                    child: SketchScribble(
                      shown: states.contains(WidgetState.focused),
                      seed: sketchSeed('contents'),
                      child: RawContentsTitle(
                        contents: contents,
                        style: theme.textTheme.label.copyWith(
                          color: c.textMuted,
                        ),
                        sectionStyle: theme.textTheme.label.copyWith(
                          color: c.text,
                        ),
                      ),
                    ),
                  ),
                ),
                sketchGlyph(
                  context,
                  isOpen ? RawGlyph.collapse : RawGlyph.expand,
                  size: 20,
                  color: c.textMuted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

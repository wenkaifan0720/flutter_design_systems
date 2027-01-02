/// The contents of a page: "On this page".
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'glyphs.dart';
import 'pointer_light.dart';
import 'surface.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawContentsController, RawContentsEntry, RawContentsHeading;

/// Shows the headings of a long page in a list, which marks the one that is read
/// and goes to any of them.
///
/// The list stands at the side of a wide page. On a narrow one a button above
/// it, with the name of the section, opens the list.
///
/// It finds the headings by itself: each [StudioSectionHeader] on the page, and
/// each title in a [RawContentsHeading].
///
/// ```dart
/// const StudioContents(
///   child: SingleChildScrollView(
///     child: Column(
///       crossAxisAlignment: CrossAxisAlignment.stretch,
///       children: [
///         StudioSectionHeader(Text('Install')),
///         Text('Add the package.'),
///         StudioSectionHeader(Text('Configure')),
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
/// StudioContents(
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
class StudioContents extends StatelessWidget {
  /// Shows the headings of [child].
  const StudioContents({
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
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        start: StudioSpacing.regular,
        top: StudioSpacing.large,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The list has this name already.
          ExcludeSemantics(
            child: Padding(
              padding: const EdgeInsets.only(
                left: StudioSpacing.medium,
                right: StudioSpacing.medium,
                bottom: StudioSpacing.small,
              ),
              child: StudioLegend(
                Text(RawWidgetsLocalizations.of(context).contentsLabel),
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
    final theme = StudioTheme.of(context), c = theme.colors;
    final isRead = states.contains(WidgetState.selected);
    final isPressed = states.contains(WidgetState.pressed);
    final ink = isRead || isPressed || states.contains(WidgetState.hovered)
        ? c.legend
        : c.legendMuted;
    return AnimatedStudioSurface(
      motion: theme.motion.lamp,
      decoration: c.recessDecoration.copyWith(
        radius: theme.radiusBank,
        foreground: ink,
        focus: studioEdgeLight(c, states),
        presence: isPressed ? 1 : 0,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: math.max(36, RawTapTargets.of(context).sizeOn().height),
        ),
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            StudioSpacing.medium + depth * StudioSpacing.medium,
            StudioSpacing.small,
            StudioSpacing.medium,
            StudioSpacing.small,
          ),
          child: Row(
            spacing: StudioSpacing.medium,
            children: [
              Expanded(
                child: Text(
                  entry.label,
                  style: theme.textTheme.label.copyWith(
                    color: ink,
                    fontWeight: isRead ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ),
              StudioLamp(on: isRead),
            ],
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
    pagePadding: StudioSpacing.pageMargin(MediaQuery.widthOf(context)),
    buttonBuilder: (context, anchor, margin) => RawButton(
      onPressed: anchor.toggle,
      expanded: anchor.isOpen,
      builder: (context, states, _) =>
          _face(context, states, margin, isOpen: anchor.isOpen),
    ),
    overlayBuilder: (context, info) {
      final theme = StudioTheme.of(context);
      return FadeTransition(
        opacity: info.animation,
        child: StudioSurface(
          decoration: theme.colors.panelDecoration.copyWith(
            radius: theme.radiusPanel,
          ),
          child: Padding(
            padding: const EdgeInsets.all(StudioSpacing.small),
            child: _List(contents: contents, onShown: (_) => info.close()),
          ),
        ),
      );
    },
  );

  Widget _face(
    BuildContext context,
    Set<WidgetState> states,
    double margin, {
    required bool isOpen,
  }) {
    final theme = StudioTheme.of(context), c = theme.colors;
    final isPressed = states.contains(WidgetState.pressed);
    return StudioSurface(
      decoration: StudioDecoration(
        fill: c.bar,
        fillLow: c.barLow,
        depth: StudioDepth.level,
        radius: 0,
        foreground: c.legend,
        brushed: true,
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: math.max(0, margin - StudioSpacing.medium),
          vertical: StudioSpacing.tight,
        ),
        child: AnimatedStudioSurface(
          motion: theme.motion.lamp,
          decoration: c.recessDecoration.copyWith(
            radius: theme.radiusBank,
            focus: studioEdgeLight(c, states),
            presence: isPressed ? 1 : 0,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 40),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: math.min(margin, StudioSpacing.medium),
                vertical: StudioSpacing.small,
              ),
              child: Row(
                spacing: StudioSpacing.small,
                children: [
                  Expanded(
                    child: RawContentsTitle(
                      contents: contents,
                      style: theme.textTheme.secondary.copyWith(
                        color: c.legendMuted,
                      ),
                      sectionStyle: theme.textTheme.label.copyWith(
                        color: c.legend,
                      ),
                    ),
                  ),
                  IconTheme.merge(
                    data: IconThemeData(
                      size: StudioIconSizes.regular,
                      color: c.legendMuted,
                    ),
                    child: StudioGlyph(
                      isOpen ? RawGlyph.collapse : RawGlyph.expand,
                    ),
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

/// The contents of a page: "On this page".
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'lists.dart';
import 'shared/glyph_slot.dart';
import 'shared/pointer_rule.dart';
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
/// It finds the headings by itself: each [BrutalSectionHeader] on the page, and each
/// title in a [RawContentsHeading].
///
/// ```dart
/// const BrutalContents(
///   child: SingleChildScrollView(
///     child: Column(
///       crossAxisAlignment: CrossAxisAlignment.stretch,
///       children: [
///         BrutalSectionHeader(Text('Install')),
///         Text('Add the package.'),
///         BrutalSectionHeader(Text('Configure')),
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
/// BrutalContents(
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
class BrutalContents extends StatelessWidget {
  /// Shows the headings of [child].
  const BrutalContents({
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
    final theme = BrutalTheme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        start: BrutalSpacing.regular,
        top: BrutalSpacing.large,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The list has this name already.
          ExcludeSemantics(
            child: Padding(
              padding: const EdgeInsets.only(bottom: BrutalSpacing.small),
              child: Text(
                theme.letters(
                  RawWidgetsLocalizations.of(context).contentsLabel,
                  locale: Localizations.maybeLocaleOf(context),
                ),
                style: theme.textTheme.caption,
              ),
            ),
          ),
          Flexible(
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                border: BorderDirectional(
                  start: BorderSide(
                    color: theme.ruleColor,
                    width: theme.borderWidth,
                  ),
                ),
              ),
              child: _List(contents: contents),
            ),
          ),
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
    final theme = BrutalTheme.of(context), c = theme.colors;
    final isRead = states.contains(WidgetState.selected);
    final isLit = isRead || states.contains(WidgetState.pressed);
    final fill = isLit ? c.foreground : c.foreground.withValues(alpha: 0);
    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: math.max(36, RawTapTargets.of(context).sizeOn().height),
      ),
      child: AnimatedBrutalSurface(
        motion: theme.motion.color,
        decoration: BrutalSurfaceDecoration(
          fill: fill,
          border: c.foreground.withValues(alpha: 0),
          foreground: isLit ? c.onColor(c.foreground) : c.foreground,
          borderWidth: 0,
        ),
        ground: fill,
        builder: (context, ink) => BrutalCellMark(
          states,
          focus: theme.focusColorOn(isLit ? c.foreground : c.surface),
          ink: ink,
          child: Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              BrutalSpacing.regular + depth * BrutalSpacing.regular,
              BrutalSpacing.small,
              BrutalSpacing.medium,
              BrutalSpacing.small,
            ),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              heightFactor: 1,
              child: Text(
                entry.label,
                style: theme.textTheme.label.copyWith(color: ink),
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
    pagePadding: BrutalSpacing.pageMargin(MediaQuery.widthOf(context)),
    buttonBuilder: (context, anchor, margin) => RawButton(
      onPressed: anchor.toggle,
      expanded: anchor.isOpen,
      builder: (context, states, _) =>
          _face(context, states, margin, isOpen: anchor.isOpen),
    ),
    overlayBuilder: (context, info) {
      final theme = BrutalTheme.of(context), c = theme.colors;
      return FadeTransition(
        opacity: info.animation,
        child: BrutalSurface(
          // The first and last rows' ink takes the panel's corners.
          clipBehavior: Clip.antiAlias,
          decoration: BrutalSurfaceDecoration(
            fill: c.surface,
            border: theme.ruleColor,
            foreground: c.foreground,
            shadow: theme.shadowColor,
          ),
          child: _List(contents: contents, onShown: (_) => info.close()),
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
    final theme = BrutalTheme.of(context), c = theme.colors;
    final isLit = states.contains(WidgetState.pressed);
    final fill = isLit ? c.foreground : c.surface;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ConstrainedBox(
          constraints: BoxConstraints(minHeight: theme.controlHeight),
          child: AnimatedBrutalSurface(
            motion: theme.motion.color,
            decoration: BrutalSurfaceDecoration(
              fill: fill,
              border: c.foreground.withValues(alpha: 0),
              foreground: isLit ? c.onColor(c.foreground) : c.foreground,
              borderWidth: 0,
            ),
            ground: fill,
            builder: (context, ink) => BrutalCellMark(
              states,
              focus: theme.focusColorOn(fill),
              ink: ink,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: margin,
                  vertical: BrutalSpacing.small,
                ),
                child: Row(
                  spacing: BrutalSpacing.small,
                  children: [
                    Expanded(
                      child: RawContentsTitle(
                        contents: contents,
                        style: theme.textTheme.secondary.copyWith(color: ink),
                        sectionStyle: theme.textTheme.label.copyWith(
                          color: ink,
                        ),
                      ),
                    ),
                    BrutalGlyphSlot(
                      brutalGlyph(
                        context,
                        isOpen ? RawGlyph.collapse : RawGlyph.expand,
                      ),
                      size: 20,
                      color: ink,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const BrutalRule(),
      ],
    );
  }
}

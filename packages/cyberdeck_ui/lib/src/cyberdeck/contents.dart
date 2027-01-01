/// The contents of a page: "On this page".
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'cut.dart';
import 'label.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawContentsController, RawContentsEntry, RawContentsHeading;

/// Shows the headings of a long page in a list, which marks the one that is read
/// and goes to any of them.
///
/// The list stands at the side of a wide page. On a narrow one a button above
/// it, with the name of the section, opens the list.
///
/// It finds the headings by itself: each [CyberdeckSectionHeader] on the page, and
/// each title in a [RawContentsHeading].
///
/// ```dart
/// const CyberdeckContents(
///   child: SingleChildScrollView(
///     child: Column(
///       crossAxisAlignment: CrossAxisAlignment.stretch,
///       children: [
///         CyberdeckSectionHeader(title: Text('Install')),
///         Text('Add the package.'),
///         CyberdeckSectionHeader(title: Text('Configure')),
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
/// CyberdeckContents(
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
class CyberdeckContents extends StatelessWidget {
  /// Shows the headings of [child].
  const CyberdeckContents({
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
    final theme = CyberdeckTheme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        start: CyberdeckSpacing.regular,
        top: CyberdeckSpacing.large,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The list has this name already.
          ExcludeSemantics(
            child: Padding(
              // Beside the links' text: the list has 4 around its links.
              padding: const EdgeInsets.fromLTRB(
                CyberdeckSpacing.medium + CyberdeckSpacing.tight,
                0,
                CyberdeckSpacing.medium + CyberdeckSpacing.tight,
                CyberdeckSpacing.small,
              ),
              child: Text(
                RawWidgetsLocalizations.of(context).contentsLabel,
                style: cyberdeckLabelStyle(
                  context,
                  theme.textTheme.labelSmall.copyWith(
                    color: theme.colors.textMuted,
                  ),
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
      CyberdeckSpacing.tight,
      CyberdeckSpacing.tight,
      CyberdeckSpacing.tight,
      CyberdeckSpacing.tight +
          (onShown == null ? MediaQuery.paddingOf(context).bottom : 0),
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
    final theme = CyberdeckTheme.of(context), c = theme.colors;
    final isRead = states.contains(WidgetState.selected);
    final clear = c.background.withValues(alpha: 0);
    // As the current place in a sidebar: filled, or with the theme's mark.
    final mark = cyberdeckMarkOf(theme, isRead);
    final isFilled = isRead && mark == null;
    final rest = cyberdeckMarkedFill(theme, mark != null, clear);
    final fill = isFilled
        ? c.fill
        : states.contains(WidgetState.pressed)
        ? Color.alphaBlend(c.text.withValues(alpha: 0.16), rest)
        : states.contains(WidgetState.hovered)
        ? Color.alphaBlend(c.text.withValues(alpha: 0.09), rest)
        : rest;
    final hasEdge = isFilled && c.brightness == Brightness.light;
    final (:border, :defaultCut) = cyberdeckCut(
      theme,
      RawCorner.small,
      own: const RawCorners.all(RawCorner.small),
      cut: 8,
    );
    final motion = CyberdeckMotion.of(context).state;
    return CyberdeckPips(
      shown: states.contains(WidgetState.focused),
      color: c.focus,
      border: border,
      spec: CyberdeckPipSpec.cut(defaultCut),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: math.max(36, RawTapTargets.of(context).sizeOn().height),
        ),
        child: CyberdeckSurface(
          border: border,
          fill: fill,
          edge: hasEdge ? c.fillEdge : clear,
          width: hasEdge ? theme.stroke * 1.5 : 0,
          foreground: isFilled
              ? c.onFill
              : isRead
              ? c.text
              : c.textMuted,
          duration: RawMotion.durationOf(motion),
          curve: RawMotion.curveOf(motion),
          builder: (context, ink) => CustomPaint(
            foregroundPainter: isFilled
                ? CyberdeckSideNotchesPainter(
                    color: ink,
                    depth: 3,
                    height: 7,
                    inset: 1.5,
                  )
                : mark,
            child: Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                CyberdeckSpacing.medium + depth * CyberdeckSpacing.regular,
                CyberdeckSpacing.small,
                CyberdeckSpacing.medium,
                CyberdeckSpacing.small,
              ),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                heightFactor: 1,
                child: Text(
                  entry.label,
                  style: theme.textTheme.body.copyWith(
                    color: ink,
                    fontWeight: isRead ? FontWeight.w700 : FontWeight.w500,
                  ),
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
    pagePadding: CyberdeckSpacing.pageMargin(MediaQuery.widthOf(context)),
    buttonBuilder: (context, anchor, margin) => RawButton(
      onPressed: anchor.toggle,
      expanded: anchor.isOpen,
      builder: (context, states, _) =>
          _face(context, states, margin, isOpen: anchor.isOpen),
    ),
    overlayBuilder: (context, info) {
      final theme = CyberdeckTheme.of(context), c = theme.colors;
      return cyberdeckRowsPanel(
        context,
        color: c.raised,
        shape: cyberdeckEdged(
          cyberdeckBorder(theme, RawCorner.medium),
          null,
          color: c.fillEdge,
          width: theme.stroke * 1.5,
        ),
        child: _List(contents: contents, onShown: (_) => info.close()),
      );
    },
  );

  Widget _face(
    BuildContext context,
    Set<WidgetState> states,
    double margin, {
    required bool isOpen,
  }) {
    final theme = CyberdeckTheme.of(context), c = theme.colors;
    final (:border, :defaultCut) = cyberdeckCut(theme, RawCorner.small);
    final fill = states.contains(WidgetState.pressed)
        ? 0.16
        : states.contains(WidgetState.hovered)
        ? 0.09
        : 0.0;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(
          bottom: BorderSide(color: c.rule, width: theme.stroke),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: math.max(0, margin - CyberdeckSpacing.medium),
          vertical: CyberdeckSpacing.tight,
        ),
        child: CyberdeckPips(
          shown: states.contains(WidgetState.focused),
          color: c.focus,
          border: border,
          spec: CyberdeckPipSpec.cut(defaultCut),
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: c.text.withValues(alpha: fill),
              shape: border,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 40),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: math.min(margin, CyberdeckSpacing.medium),
                  vertical: CyberdeckSpacing.small,
                ),
                child: Row(
                  spacing: CyberdeckSpacing.small,
                  children: [
                    Expanded(
                      child: RawContentsTitle(
                        contents: contents,
                        style: theme.textTheme.secondary.copyWith(
                          color: c.textMuted,
                        ),
                        sectionStyle: theme.textTheme.bodyStrong,
                      ),
                    ),
                    cyberdeckGlyph(
                      context,
                      isOpen ? RawGlyph.collapse : RawGlyph.dropdown,
                      size: 18,
                      color: c.textMuted,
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

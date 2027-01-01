/// The contents of a page: "On this page".
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'icons.dart';
import 'layer.dart';
import 'parts/field_box.dart';
import 'parts/menu.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawContentsController, RawContentsEntry, RawContentsHeading;

/// Shows the headings of a long page in a list, which marks the one that is read
/// and goes to any of them.
///
/// The list stands at the side of a wide page. On a narrow one a button above
/// it, with the name of the section, opens the list.
///
/// It finds the titles of a `CarbonSectionHeader` and a `CarbonListGroup` in
/// [child] by itself. Put a heading of your own in a [RawContentsHeading].
///
/// ```dart
/// const CarbonTableOfContents(
///   child: SingleChildScrollView(
///     child: Column(
///       crossAxisAlignment: CrossAxisAlignment.stretch,
///       children: [
///         CarbonSectionHeader(Text('Install')),
///         Text('Add the package.'),
///         CarbonSectionHeader(Text('Configure')),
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
/// CarbonTableOfContents(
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
class CarbonTableOfContents extends StatelessWidget {
  /// Shows the headings of [child].
  const CarbonTableOfContents({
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
    final theme = CarbonTheme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        start: CarbonSpacing.spacing05,
        top: CarbonSpacing.spacing05,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The list has this name already.
          ExcludeSemantics(
            child: Padding(
              padding: const EdgeInsetsDirectional.only(
                start: CarbonSpacing.spacing05,
                bottom: CarbonSpacing.spacing03,
              ),
              child: Text(
                RawWidgetsLocalizations.of(context).contentsLabel,
                style: theme.textTheme.headingCompact01.copyWith(
                  color: theme.colors.textPrimary,
                ),
              ),
            ),
          ),
          Flexible(
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: BorderDirectional(
                  start: BorderSide(
                    color: theme.colors.borderSubtle01,
                    width: _mark,
                  ),
                ),
              ),
              child: RawContentsList(
                contents: contents,
                padding: EdgeInsets.only(
                  bottom: MediaQuery.paddingOf(context).bottom,
                ),
                markDuration: CarbonMotion.fast02,
                markCurve: CarbonMotion.standardCurve,
                markBuilder: (context) => const _Mark(),
                entryBuilder: (context, entry, states) => _Entry(
                  entry: entry,
                  depth: contents.depthOf(entry),
                  states: states,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

const double _mark = 4;

class _Mark extends StatelessWidget {
  const _Mark({this.fill});

  final Color? fill;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: fill,
      border: BorderDirectional(
        start: BorderSide(
          color: CarbonTheme.of(context).colors.borderInteractive,
          width: _mark,
        ),
      ),
    ),
  );
}

class _Top extends StatelessWidget {
  const _Top({required this.contents});

  final RawContentsDetails contents;

  @override
  Widget build(BuildContext context) => RawContentsMenu(
    contents: contents,
    pagePadding: CarbonSpacing.pageMargin(MediaQuery.widthOf(context)),
    // As a list hangs from its field.
    gap: 0,
    buttonBuilder: (context, anchor, margin) => RawButton(
      onPressed: anchor.toggle,
      expanded: anchor.isOpen,
      builder: (context, states, _) =>
          _face(context, states, margin, isOpen: anchor.isOpen),
    ),
    overlayBuilder: (context, info) => CarbonPanelReveal(
      animation: info.animation,
      child: CarbonPanel(
        padding: EdgeInsets.zero,
        child: RawContentsList(
          contents: contents,
          markDuration: CarbonMotion.fast02,
          markCurve: CarbonMotion.standardCurve,
          markBuilder: (context) =>
              _Mark(fill: CarbonTheme.of(context).colors.layerSelected01),
          onShown: (_) => info.close(),
          entryBuilder: (context, entry, states) => _Entry(
            entry: entry,
            depth: contents.depthOf(entry),
            states: states,
            isInPanel: true,
          ),
        ),
      ),
    ),
  );

  Widget _face(
    BuildContext context,
    Set<WidgetState> states,
    double margin, {
    required bool isOpen,
  }) {
    final theme = CarbonTheme.of(context), c = theme.colors;
    final style = theme.textTheme.bodyCompact01;
    return CarbonFocusBorder(
      shown: states.contains(WidgetState.focused),
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: EdgeInsets.symmetric(horizontal: margin, vertical: 8),
        decoration: BoxDecoration(
          color:
              states.contains(WidgetState.hovered) ||
                  states.contains(WidgetState.pressed)
              ? c.backgroundHover
              : null,
          border: Border(bottom: BorderSide(color: c.borderSubtle00)),
        ),
        child: Row(
          spacing: CarbonSpacing.spacing03,
          children: [
            Expanded(
              child: RawContentsTitle(
                contents: contents,
                style: style.copyWith(color: c.textSecondary),
                sectionStyle: style.copyWith(color: c.textPrimary),
              ),
            ),
            carbonListArrow(
              context,
              open: isOpen,
              child: carbonGlyph(
                context,
                RawGlyph.dropdown,
                size: 16,
                color: c.iconPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Entry extends StatelessWidget {
  const _Entry({
    required this.entry,
    required this.depth,
    required this.states,
    this.isInPanel = false,
  });

  final RawContentsEntry entry;
  final int depth;
  final Set<WidgetState> states;
  final bool isInPanel;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context), c = theme.colors;
    final isRead = states.contains(WidgetState.selected),
        isHovered = states.contains(WidgetState.hovered);
    return CarbonFocusBorder(
      shown: states.contains(WidgetState.focused),
      child: Container(
        constraints: BoxConstraints(
          minHeight: math.max(
            isInPanel ? 40 : 32,
            RawTapTargets.of(context).sizeOn().height,
          ),
        ),
        color: isHovered && !isRead
            ? (isInPanel ? c.layerHover01 : c.backgroundHover)
            : null,
        alignment: AlignmentDirectional.centerStart,
        padding: EdgeInsetsDirectional.fromSTEB(
          CarbonSpacing.spacing05 + depth * CarbonSpacing.spacing05,
          6,
          CarbonSpacing.spacing03,
          6,
        ),
        child: Text(
          entry.label,
          style: theme.textTheme.bodyCompact01.copyWith(
            color: isRead || isHovered ? c.textPrimary : c.textSecondary,
            fontWeight: isRead ? FontWeight.w600 : null,
          ),
        ),
      ),
    );
  }
}

/// The contents of a page: "On this page".
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/glyph_slot.dart';
import '../../parts/link_face.dart';
import '../../parts/menu_row.dart';
import '../../parts/paint.dart';
import '../../parts/spring.dart';
import '../../theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawContentsController, RawContentsEntry, RawContentsHeading;

/// Shows the headings of a long page in a list, which marks the one that is read
/// and goes to any of them.
///
/// The list stands at the side of a wide page. On a narrow one a button above
/// it, with the name of the section, opens the list.
///
/// It finds the title of a `CivicSectionHeader` in [child] by itself. Put a
/// heading of your own in a [RawContentsHeading].
///
/// ```dart
/// const CivicInPageNavigation(
///   child: SingleChildScrollView(
///     child: Column(
///       crossAxisAlignment: CrossAxisAlignment.stretch,
///       children: [
///         CivicSectionHeader(title: Text('Install')),
///         Text('Add the package.'),
///         CivicSectionHeader(title: Text('Configure')),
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
/// CivicInPageNavigation(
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
class CivicInPageNavigation extends StatelessWidget {
  /// Shows the headings of [child].
  const CivicInPageNavigation({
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
    sideWidth: math.min(360, MediaQuery.textScalerOf(context).scale(240)),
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
    final t = context.civicTheme, text = context.civicText;
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        start: CivicSpacing.s16,
        top: CivicSpacing.s24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The list has this name already.
          ExcludeSemantics(
            child: Padding(
              padding: const EdgeInsets.only(bottom: CivicSpacing.s16),
              child: Text(
                RawWidgetsLocalizations.of(context).contentsLabel,
                style: text.label.copyWith(
                  color: t.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          Flexible(
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: BorderDirectional(start: BorderSide(color: t.rule)),
              ),
              child: RawContentsList(
                contents: contents,
                padding: EdgeInsets.only(
                  bottom: MediaQuery.paddingOf(context).bottom,
                ),
                mouseCursor: SystemMouseCursors.click,
                markBuilder: (context) => Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: SizedBox(
                    width: 4,
                    height: double.infinity,
                    child: ColoredBox(color: t.textPrimary),
                  ),
                ),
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
  Widget build(BuildContext context) => Container(
    constraints: BoxConstraints(
      minHeight: RawTapTargets.of(context).sizeOn().height,
    ),
    alignment: AlignmentDirectional.centerStart,
    padding: EdgeInsetsDirectional.fromSTEB(
      CivicSpacing.s16 + depth * CivicSpacing.s16,
      6,
      CivicSpacing.s8,
      6,
    ),
    child: CivicLinkText(
      states: states,
      isCurrent: states.contains(WidgetState.selected),
      textStyle: context.civicText.bodySmall,
      child: Text(entry.label),
    ),
  );
}

class _Top extends StatelessWidget {
  const _Top({required this.contents});

  final RawContentsDetails contents;

  @override
  Widget build(BuildContext context) => RawContentsMenu(
    contents: contents,
    pagePadding: CivicLayout.marginFor(MediaQuery.widthOf(context)),
    buttonBuilder: (context, anchor, margin) => RawButton(
      onPressed: anchor.toggle,
      expanded: anchor.isOpen,
      mouseCursor: SystemMouseCursors.click,
      builder: (context, states, _) =>
          _face(context, states, margin, isOpen: anchor.isOpen),
    ),
    overlayBuilder: (context, info) => civicRise(
      animation: info.animation,
      fromAbove: true,
      child: CivicMenuPanel(
        maxWidth: double.infinity,
        child: RawContentsList(
          contents: contents,
          onShown: (_) => info.close(),
          mouseCursor: SystemMouseCursors.click,
          entryBuilder: (context, entry, states) => CivicMenuRow(
            label: entry.label,
            // Its check mark says it.
            states: states.difference({WidgetState.selected}),
            checked: states.contains(WidgetState.selected),
            style: CivicStyle(
              padding: WidgetStatePropertyAll(
                EdgeInsetsDirectional.fromSTEB(
                  CivicSpacing.s16 + contents.depthOf(entry) * CivicSpacing.s16,
                  CivicSpacing.s8,
                  CivicSpacing.s16,
                  CivicSpacing.s8,
                ),
              ),
            ),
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
    final t = context.civicTheme, text = context.civicText;
    final isTouched =
        states.contains(WidgetState.hovered) ||
        states.contains(WidgetState.pressed);
    return CivicSpringValue(
      value: states.contains(WidgetState.focused) ? 1 : 0,
      role: CivicMotionRole.focus,
      effects: true,
      builder: (context, focus, arrow) => DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: t.rule.withValues(alpha: t.rule.a * (1 - focus)),
            ),
          ),
        ),
        child: CustomPaint(
          painter: CivicSurfacePainter(
            fill: isTouched ? t.surface : t.surface.withValues(alpha: 0),
            edgeColor: t.onFocus,
            edgeHeight: 0,
            press: 0,
            focus: focus,
            focusColor: t.focus,
            barColor: t.focusBar,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: t.controlHeight),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: margin,
                vertical: CivicSpacing.s8,
              ),
              child: Row(
                spacing: CivicSpacing.s8,
                children: [
                  Expanded(
                    child: RawContentsTitle(
                      contents: contents,
                      style: text.bodySmall.copyWith(
                        color: Color.lerp(t.textSecondary, t.onFocus, focus),
                      ),
                      sectionStyle: text.bodySmall.copyWith(
                        color: Color.lerp(t.textPrimary, t.onFocus, focus),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  CivicGlyph(
                    isOpen ? RawGlyph.collapse : RawGlyph.dropdown,
                    size: 24,
                    color: Color.lerp(t.textPrimary, t.onFocus, focus)!,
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

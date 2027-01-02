/// The contents of a page: "On this page".
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../glyphs.dart';
import '../parts/chosen_plate.dart';
import '../parts/corner.dart';
import '../parts/face.dart';
import '../parts/panel.dart';
import '../theme.dart';
import 'pressable/pressable.dart';

export 'package:ui_core/ui_core.dart'
    show RawContentsController, RawContentsEntry, RawContentsHeading;

/// Shows the headings of a long page in a list, which marks the one that is read
/// and goes to any of them.
///
/// The list stands at the side of a wide page. On a narrow one a button above
/// it, with the name of the section, opens the list.
///
/// It finds the headings by itself: each [FrostedSectionHeader] and
/// [FrostedCardHeader] on the page, and each title in a [RawContentsHeading].
///
/// ```dart
/// const FrostedContents(
///   child: SingleChildScrollView(
///     child: Column(
///       crossAxisAlignment: CrossAxisAlignment.stretch,
///       children: [
///         FrostedCardHeader(Text('Install')),
///         Text('Add the package.'),
///         FrostedCardHeader(Text('Configure')),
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
/// FrostedContents(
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
class FrostedContents extends StatelessWidget {
  /// Shows the headings of [child].
  const FrostedContents({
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

// As round as a link in a sidebar.
double _radiusOf(BuildContext context) =>
    context.frostedTheme.roundEnd(FrostedChromeMetrics.navLink / 2);

class _Side extends StatelessWidget {
  const _Side({required this.contents});

  final RawContentsDetails contents;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        start: FrostedSpacing.s16,
        top: FrostedSpacing.s24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The list has this name already.
          ExcludeSemantics(
            child: Padding(
              padding: const EdgeInsets.only(
                left: FrostedChromeMetrics.navLinkInset,
                right: FrostedChromeMetrics.navLinkInset,
                bottom: FrostedSpacing.s8,
              ),
              child: Text(
                RawWidgetsLocalizations.of(context).contentsLabel,
                style: t.textTheme.titleSmall.c(t.colorScheme.textPrimary),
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

    markDuration: FrostedMotion.of(context).slow,
    markCurve: FrostedMotion.of(context).curve,
    // The glass of the current place in a sidebar.
    markBuilder: (context) => FrostedChosenPlate(
      radius: BorderRadius.circular(_radiusOf(context)),
      child: const SizedBox.expand(),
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
    final t = context.frostedTheme;
    final isRead = states.contains(WidgetState.selected);
    final isHovered = states.contains(WidgetState.hovered);
    return FrostedFocusRing(
      shown: states.contains(WidgetState.focused),
      hovered: isHovered && !isRead,
      pressed: states.contains(WidgetState.pressed),
      radius: _radiusOf(context),
      inside: true,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: math.max(36, FrostedBreakpoints.hitTargetOf(context)),
        ),
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            FrostedChromeMetrics.navLinkInset + depth * FrostedSpacing.s16,
            FrostedChromeMetrics.optionInset,
            FrostedChromeMetrics.navLinkInset,
            FrostedChromeMetrics.optionInset,
          ),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            heightFactor: 1,
            child: Text(
              entry.label,
              style: (isRead ? t.textTheme.link.semibold : t.textTheme.link)
                  .copyWith(
                    // For a title of two lines.
                    height: 1.3,
                    color: isRead || isHovered
                        ? t.colorScheme.textPrimary
                        : t.colorScheme.textSecondary,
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
    pagePadding: FrostedBreakpoints.gutter(context),
    buttonBuilder: (context, anchor, margin) => RawButton(
      onPressed: anchor.toggle,
      expanded: anchor.isOpen,
      builder: (context, states, _) =>
          _face(context, states, margin, isOpen: anchor.isOpen),
    ),
    overlayBuilder: (context, info) => FrostedPanel(
      presence: info.animation,
      child: _List(contents: contents, onShown: (_) => info.close()),
    ),
  );

  Widget _face(
    BuildContext context,
    Set<WidgetState> states,
    double margin, {
    required bool isOpen,
  }) {
    final t = context.frostedTheme, motion = FrostedMotion.of(context);
    return FrostedGlass(
      material: FrostedMaterial.bar,
      radius: BorderRadius.zero,
      ring: const Color(0x00000000),
      sheen: const Color(0x00000000),
      child: FrostedFocusRing(
        shown: states.contains(WidgetState.focused),
        hovered: states.contains(WidgetState.hovered),
        pressed: states.contains(WidgetState.pressed),
        inside: true,
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: t.glass.sidebarEdge)),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: margin,
                vertical: FrostedSpacing.s8,
              ),
              child: Row(
                spacing: FrostedSpacing.s8,
                children: [
                  Expanded(
                    child: RawContentsTitle(
                      contents: contents,
                      style: t.textTheme.link.c(t.colorScheme.textSecondary),
                      sectionStyle: t.textTheme.link.semibold.c(
                        t.colorScheme.textPrimary,
                      ),
                    ),
                  ),
                  AnimatedRotation(
                    turns: isOpen ? .5 : 0,
                    duration: motion.base,
                    curve: motion.curve,
                    child: FrostedGlyph(
                      RawGlyph.dropdown,
                      size: FrostedIconSize.i18,
                      color: t.colorScheme.textTertiary,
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

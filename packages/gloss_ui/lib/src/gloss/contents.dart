/// The contents of a page: "On this page".
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'parts/chevron.dart';
import 'parts/corners.dart';
import 'parts/menu_parts.dart';
import 'popovers.dart';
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
/// It finds the headings by itself: each [GlossSectionHeader] on the page, and
/// each title in a [RawContentsHeading].
///
/// ```dart
/// const GlossContents(
///   child: SingleChildScrollView(
///     child: Column(
///       crossAxisAlignment: CrossAxisAlignment.stretch,
///       children: [
///         GlossSectionHeader(child: Text('Install')),
///         Text('Add the package.'),
///         GlossSectionHeader(child: Text('Configure')),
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
/// GlossContents(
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
class GlossContents extends StatelessWidget {
  /// Shows the headings of [child].
  const GlossContents({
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
    final theme = GlossTheme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        start: GlossSpacing.regular,
        top: GlossSpacing.large,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The list has this name already.
          ExcludeSemantics(
            child: Padding(
              padding: const EdgeInsets.only(
                left: GlossSpacing.medium,
                right: GlossSpacing.medium,
                bottom: GlossSpacing.small,
              ),
              child: Text(
                RawWidgetsLocalizations.of(context).contentsLabel,
                style: glossLetterpress(
                  theme.textTheme.caption.copyWith(
                    color: theme.colors.textSecondary,
                  ),
                  theme.colors,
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
        ? EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom)
        : const EdgeInsets.all(glossPanelInset),
    onShown: onShown,
    entryBuilder: (context, entry, states) => _Entry(
      entry: entry,
      depth: contents.depthOf(entry),
      states: states,
      isInMenu: onShown != null,
    ),
  );
}

class _Entry extends StatelessWidget {
  const _Entry({
    required this.entry,
    required this.depth,
    required this.states,
    required this.isInMenu,
  });

  final RawContentsEntry entry;
  final int depth;
  final Set<WidgetState> states;
  final bool isInMenu;

  @override
  Widget build(BuildContext context) {
    final theme = GlossTheme.of(context), c = theme.colors;
    final isRead = states.contains(WidgetState.selected);
    final isHovered = states.contains(WidgetState.hovered);
    final isFocused = states.contains(WidgetState.focused);
    final isPressed = states.contains(WidgetState.pressed);
    final GlossSurfaceDecoration face;
    if (isInMenu) {
      face = glossRowPlate(
        c,
        highlighted: isHovered || isFocused,
        pressed: isPressed,
        radius: glossCorner(theme, RawCorner.medium) - glossPanelInset,
      );
    } else if (isRead) {
      // As the current place in a sidebar: the floor is lit under it.
      final glow = glossKeyedGlow(c);
      face = glossLitFloor(
        c,
        radius: glossCorner(theme, RawCorner.small),
      ).copyWith(glow: isFocused ? glow : glow.withValues(alpha: 0));
    } else {
      face = glossRowGlaze(
        c,
        highlight: isHovered || isPressed ? 1 : 0,
        keyed: isFocused ? 1 : 0,
        radius: glossCorner(theme, RawCorner.small),
      );
    }
    final ink = !isRead
        ? (isInMenu ? c.text : c.textSecondary)
        : isInMenu
        ? glossJadeOn(c, face)
        : c.text;
    final weight = isRead ? FontWeight.w700 : FontWeight.w500;
    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: math.max(36, RawTapTargets.of(context).sizeOn().height),
      ),
      child: AnimatedGlossSurface(
        decoration: face.copyWith(foreground: ink),
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            GlossSpacing.medium + depth * GlossSpacing.regular,
            GlossSpacing.small,
            GlossSpacing.medium,
            GlossSpacing.small,
          ),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            heightFactor: 1,
            child: Text(
              entry.label,
              style: theme.textTheme.label.copyWith(
                fontSize: 15,
                color: ink,
                fontWeight: weight,
                fontVariations: glossWeightAxis(weight),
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
    pagePadding: GlossSpacing.pageMargin(MediaQuery.widthOf(context)),
    buttonBuilder: (context, anchor, margin) => RawButton(
      onPressed: anchor.toggle,
      expanded: anchor.isOpen,
      builder: (context, states, _) =>
          _face(context, states, margin, isOpen: anchor.isOpen),
    ),
    overlayBuilder: (context, info) {
      final theme = GlossTheme.of(context);
      return glossPanelArrival(
        info,
        GlossSurface(
          decoration: glossPanelDecoration(
            theme.colors,
            radius: glossCorner(theme, RawCorner.medium),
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
    final theme = GlossTheme.of(context), c = theme.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [c.barTop, c.barMiddle, c.barBottom],
        ),
        border: Border(bottom: BorderSide(color: c.barEdge)),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: math.max(0, margin - GlossSpacing.medium),
          vertical: GlossSpacing.tight,
        ),
        child: AnimatedGlossSurface(
          decoration: glossRowGlaze(
            c,
            highlight:
                states.contains(WidgetState.hovered) ||
                    states.contains(WidgetState.pressed)
                ? 1
                : 0,
            keyed: states.contains(WidgetState.focused) ? 1 : 0,
            radius: glossCorner(theme, RawCorner.small),
          ).copyWith(foreground: c.text),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 40),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: math.min(margin, GlossSpacing.medium),
                vertical: GlossSpacing.small,
              ),
              child: Row(
                spacing: GlossSpacing.small,
                children: [
                  Expanded(
                    child: RawContentsTitle(
                      contents: contents,
                      style: glossLetterpress(
                        theme.textTheme.secondary.copyWith(
                          color: c.textSecondary,
                        ),
                        c,
                      ),
                      sectionStyle: glossLetterpress(
                        theme.textTheme.label.copyWith(
                          color: c.text,
                          fontWeight: FontWeight.w700,
                          fontVariations: glossWeightAxis(FontWeight.w700),
                        ),
                        c,
                      ),
                    ),
                  ),
                  GlossChevron(open: isOpen, color: c.textSecondary),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

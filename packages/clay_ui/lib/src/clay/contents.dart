/// The contents of a page: "On this page".
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'fonts.dart';
import 'select.dart';
import 'shared/menu.dart';
import 'shared/mound.dart';
import 'shared/spring.dart';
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
/// It finds the headings by itself: each [ClaySectionHeader] on the page, and each
/// title in a [RawContentsHeading].
///
/// ```dart
/// const ClayContents(
///   child: SingleChildScrollView(
///     child: Column(
///       crossAxisAlignment: CrossAxisAlignment.stretch,
///       children: [
///         ClaySectionHeader(Text('Install')),
///         Text('Add the package.'),
///         ClaySectionHeader(Text('Configure')),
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
/// ClayContents(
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
class ClayContents extends StatelessWidget {
  /// Shows the headings of [child].
  const ClayContents({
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
    final theme = ClayTheme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(top: ClaySpacing.large),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The list has this name already.
          ExcludeSemantics(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: ClaySpacing.regular + ClaySpacing.medium,
              ),
              child: Text(
                RawWidgetsLocalizations.of(context).contentsLabel,
                style: theme.textTheme.label.copyWith(
                  fontSize: 14,
                  height: 20 / 14,
                  fontWeight: FontWeight.w600,
                  fontVariations: clayWeight(FontWeight.w600),
                  color: theme.colors.textSecondary,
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
        // Room for the shadow of the one that is read.
        ? EdgeInsets.fromLTRB(
            ClaySpacing.regular,
            ClaySpacing.small,
            ClaySpacing.regular,
            ClaySpacing.regular + MediaQuery.paddingOf(context).bottom,
          )
        : const EdgeInsets.all(clayMenuInset),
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
    final theme = ClayTheme.of(context), c = theme.colors;
    final isRead = states.contains(WidgetState.selected);
    final isFocused = states.contains(WidgetState.focused);
    final isPressed = states.contains(WidgetState.pressed);
    final ClaySurfaceDecoration face;
    if (isInMenu) {
      final isTouched =
          isFocused || isPressed || states.contains(WidgetState.hovered);
      final well = clayMenuRowWell(theme, null, Directionality.of(context));
      face = isTouched
          ? well
          : well.copyWith(
              color: well.color.withValues(alpha: 0),
              lightOpacity: 0,
              shadeOpacity: 0,
            );
    } else if (isRead) {
      // As the current place in a sidebar.
      face = ClaySurfaceDecoration.raised(
        c,
        color: c.risen,
        radius: theme.shapeScheme.corners.medium,
      );
    } else {
      face = clayMound(c, states, radius: theme.shapeScheme.corners.medium);
    }
    final weight = isRead ? FontWeight.w600 : FontWeight.w500;
    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: math.max(
          isInMenu ? clayMenuRowHeight(theme) : 40,
          RawTapTargets.of(context).sizeOn().height,
        ),
      ),
      child: AnimatedClaySurface(
        decoration: face.copyWith(
          press: isPressed && !isInMenu ? 1 : 0,
          focus: isFocused ? 1 : 0,
        ),
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            ClaySpacing.medium + depth * ClaySpacing.regular,
            ClaySpacing.small,
            ClaySpacing.medium,
            ClaySpacing.small,
          ),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            heightFactor: 1,
            child: Text(
              entry.label,
              style: theme.textTheme.label.copyWith(
                fontSize: 15,
                color: isInMenu
                    ? (isRead ? c.accentText : c.text)
                    : (isRead ? c.text : c.textSecondary),
                fontWeight: weight,
                fontVariations: clayWeight(weight),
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
    pagePadding: ClaySpacing.pageMargin(MediaQuery.widthOf(context)),
    buttonBuilder: (context, anchor, margin) => RawButton(
      onPressed: anchor.toggle,
      expanded: anchor.isOpen,
      builder: (context, states, _) =>
          _face(context, states, margin, isOpen: anchor.isOpen),
    ),
    overlayBuilder: (context, info) => ClayMenuReveal(
      info: info,
      child: ClaySurface(
        decoration: clayMenuDecoration(ClayTheme.of(context)),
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
    final theme = ClayTheme.of(context), c = theme.colors;
    return ColoredBox(
      color: c.background,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: math.max(0, margin - ClaySpacing.medium),
          vertical: ClaySpacing.tight,
        ),
        child: AnimatedClaySurface(
          decoration: clayMound(
            c,
            states,
            radius: theme.shapeScheme.corners.medium,
          ).copyWith(focus: states.contains(WidgetState.focused) ? 1 : 0),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 40),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: math.min(margin, ClaySpacing.medium),
                vertical: ClaySpacing.small,
              ),
              child: Row(
                spacing: ClaySpacing.small,
                children: [
                  Expanded(
                    child: RawContentsTitle(
                      contents: contents,
                      style: theme.textTheme.secondary,
                      sectionStyle: theme.textTheme.label.copyWith(
                        fontWeight: FontWeight.w600,
                        fontVariations: clayWeight(FontWeight.w600),
                      ),
                    ),
                  ),
                  ClaySpring(
                    target: isOpen ? 1 : 0,
                    builder: (context, turn) => SizedBox.square(
                      dimension: 20,
                      child: CustomPaint(
                        painter: ClayChevronPainter(
                          c.textSecondary,
                          turn.clamp(0, 1),
                        ),
                      ),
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

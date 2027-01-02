/// The contents of a page: "On this page".
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons.dart';
import '../material/metal.dart';
import '../material/paint.dart';
import '../material/part.dart';
import '../theme/theme.dart';
import 'menus.dart';

export 'package:ui_core/ui_core.dart'
    show RawContentsController, RawContentsEntry, RawContentsHeading;

/// Shows the headings of a long page in a list, which marks the one that is read
/// and goes to any of them.
///
/// The list stands at the side of a wide page. On a narrow one a button above
/// it, with the name of the section, opens the list.
///
/// It finds the headings by itself: each [StreamlineSectionHeader] on the page, and
/// each title in a [RawContentsHeading].
///
/// ```dart
/// const StreamlineContents(
///   child: SingleChildScrollView(
///     child: Column(
///       crossAxisAlignment: CrossAxisAlignment.stretch,
///       children: [
///         StreamlineSectionHeader(title: 'Install'),
///         Text('Add the package.'),
///         StreamlineSectionHeader(title: 'Configure'),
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
/// StreamlineContents(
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
class StreamlineContents extends StatelessWidget {
  /// Shows the headings of [child].
  const StreamlineContents({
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
    final theme = StreamlineTheme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 16, top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The list has this name already.
          ExcludeSemantics(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(17, 0, 17, 8),
              child: Text(
                RawWidgetsLocalizations.of(context).contentsLabel,
                style: theme.textTheme.small.copyWith(
                  color: theme.colors.inkSoft,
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
        ? EdgeInsets.fromLTRB(3, 3, 3, 3 + MediaQuery.paddingOf(context).bottom)
        : const EdgeInsets.all(8),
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
    final m = Metal.of(context);
    final theme = m.theme, c = theme.colors;
    return MetalPart(
      states: states,
      on: states.contains(WidgetState.selected) ? 1 : 0,
      onDuration: const Duration(milliseconds: 200),
      onCurve: Curves.easeOut,
      travel: (v) => v.press,
      // A key that is down, as the current place in a side navigation.
      paint: (canvas, size, v) => m.flush(
        canvas,
        rr(Offset.zero & size, theme.shapes.row),
        v,
        latch: v.on.clamp(0.0, 1.0),
      ),
      builder: (context, v) {
        final lamp = v.on.clamp(0.0, 1.0);
        return ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: math.max(36, RawTapTargets.of(context).sizeOn().height),
          ),
          child: Padding(
            padding: EdgeInsetsDirectional.fromSTEB(14 + depth * 14, 8, 14, 8),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              heightFactor: 1,
              child: Text(
                entry.label,
                style: theme.textTheme.body.copyWith(
                  color: Color.lerp(c.ink, c.accent, lamp),
                  fontWeight: lamp > 0.5 ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Top extends StatelessWidget {
  const _Top({required this.contents});

  final RawContentsDetails contents;

  @override
  Widget build(BuildContext context) => RawContentsMenu(
    contents: contents,
    pagePadding: 20,
    buttonBuilder: (context, anchor, margin) => RawButton(
      onPressed: anchor.toggle,
      expanded: anchor.isOpen,
      builder: (context, states, _) =>
          _face(context, states, margin, isOpen: anchor.isOpen),
    ),
    overlayBuilder: (context, info) => StreamlineMenuSurface(
      animation: info.animation,
      child: _List(contents: contents, onShown: (_) => info.close()),
    ),
  );

  Widget _face(
    BuildContext context,
    Set<WidgetState> states,
    double margin, {
    required bool isOpen,
  }) {
    final m = Metal.of(context);
    final theme = m.theme, c = theme.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.enamel,
        border: Border(bottom: BorderSide(color: c.engraved)),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: math.max(0, margin - 12),
          vertical: 4,
        ),
        child: MetalPart(
          states: states,
          travel: (v) => v.press,
          paint: (canvas, size, v) =>
              m.flush(canvas, rr(Offset.zero & size, theme.shapes.row), v),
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
                      style: theme.textTheme.small.copyWith(color: c.inkSoft),
                      sectionStyle: theme.textTheme.body.copyWith(
                        color: c.ink,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  StreamlineIcon(
                    isOpen
                        ? StreamlineIcons.chevronUp
                        : StreamlineIcons.chevronDown,
                    size: 18,
                    color: c.inkSoft,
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

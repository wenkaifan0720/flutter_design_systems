import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../icons/marks.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'opening.dart';

export 'package:ui_core/ui_core.dart'
    show RawContentsController, RawContentsEntry, RawContentsHeading;

/// Shows the headings of a long page in a list, which marks the one that is read
/// and goes to any of them, such as the anchors of Ant Design.
///
/// The list stands at the side of a wide page. On a narrow one a button above
/// it, with the name of the section, opens the list.
///
/// Put each heading of [child] in a [RawContentsHeading].
///
/// ```dart
/// const AntAnchor(
///   child: SingleChildScrollView(
///     child: Column(
///       crossAxisAlignment: CrossAxisAlignment.stretch,
///       children: [
///         RawContentsHeading(label: 'Install', child: Text('Install')),
///         Text('Add the package.'),
///         RawContentsHeading(label: 'Configure', child: Text('Configure')),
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
/// AntAnchor(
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
class AntAnchor extends StatelessWidget {
  /// Shows the headings of [child].
  const AntAnchor({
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
    final part = AntPart(context, const [], const {});
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        part.metrics.base,
        part.metrics.lg,
        part.metrics.base,
        0,
      ),
      child: Align(
        alignment: AlignmentDirectional.topStart,
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: BorderDirectional(
              start: BorderSide(color: part.colors.split, width: 2),
            ),
          ),
          child: RawContentsList(
            contents: contents,
            padding: EdgeInsets.only(
              bottom: MediaQuery.paddingOf(context).bottom,
            ),
            markDuration: antSlow,
            markCurve: Curves.easeInOut,
            markBuilder: (context) => Align(
              alignment: AlignmentDirectional.centerStart,
              child: SizedBox(
                width: 2,
                height: double.infinity,
                child: ColoredBox(color: part.colors.primary.base),
              ),
            ),
            entryBuilder: (context, entry, states) => _Entry(
              entry: entry,
              depth: contents.depthOf(entry),
              states: states,
              isInPanel: false,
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
  Widget build(BuildContext context) {
    final metrics = AntTheme.of(context).metrics;
    return RawContentsMenu(
      contents: contents,
      pagePadding: AntTheme.of(context).isMobile ? metrics.sm : metrics.lg,
      buttonBuilder: (context, anchor, margin) => RawButton(
        onPressed: anchor.toggle,
        expanded: anchor.isOpen,
        mouseCursor: SystemMouseCursors.click,
        builder: (context, states, _) => _face(
          AntPart(context, const [], states),
          margin,
          isOpen: anchor.isOpen,
        ),
      ),
      overlayBuilder: (context, info) => AntFloating(
        info: info,
        layers: const [],
        padding: const EdgeInsets.all(4),
        child: RawContentsList(
          contents: contents,
          markDuration: antSlow,
          markBuilder: (context) {
            final part = AntPart(context, const [], const {});
            return part.surface(
              AntFace(fill: part.colors.primary.bg, radius: part.corners.sm),
            );
          },
          onShown: (_) => info.close(),
          entryBuilder: (context, entry, states) => _Entry(
            entry: entry,
            depth: contents.depthOf(entry),
            states: states,
            isInPanel: true,
          ),
        ),
      ),
    );
  }

  Widget _face(AntPart part, double margin, {required bool isOpen}) {
    final c = part.colors, style = part.type.base;
    return part.surface(
      AntFace(
        fill: part.isHovered || part.isPressed
            ? Color.alphaBlend(c.fillQuaternary, c.container)
            : c.container,
        radius: 0,
        focusGap: -2,
      ),
      child: Container(
        constraints: BoxConstraints(
          minHeight: RawTapTargets.of(part.context)
              .sizeOn()
              .height
              .clamp(40, double.infinity),
        ),
        padding: EdgeInsets.symmetric(horizontal: margin, vertical: 8),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: c.split)),
        ),
        child: Row(
          spacing: part.metrics.xs,
          children: [
            Expanded(
              child: RawContentsTitle(
                contents: contents,
                style: style.copyWith(color: c.textTertiary),
                sectionStyle: style.copyWith(color: c.text),
              ),
            ),
            AnimatedRotation(
              turns: isOpen ? .5 : 0,
              duration: antMid,
              child: AntIcon(
                AntMarks.downFill,
                size: 12,
                color: c.textQuaternary,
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
    required this.isInPanel,
  });

  final RawContentsEntry entry;
  final int depth;
  final Set<WidgetState> states;
  final bool isInPanel;

  @override
  Widget build(BuildContext context) {
    final part = AntPart(context, const [], states), c = part.colors;
    final isLit = isInPanel && part.isHovered && !part.isSelected;
    return part.surface(
      AntFace(
        fill: isLit ? c.fillTertiary : c.fillTertiary.withValues(alpha: 0),
        radius: part.corners.sm,
        focusGap: -2,
      ),
      child: Container(
        constraints: BoxConstraints(
          minHeight: RawTapTargets.of(context).sizeOn().height,
        ),
        alignment: AlignmentDirectional.centerStart,
        padding: EdgeInsetsDirectional.fromSTEB(
          (isInPanel ? part.metrics.sm : part.metrics.base) +
              depth * part.metrics.base,
          4,
          isInPanel ? part.metrics.sm : part.metrics.xxs,
          4,
        ),
        child: AntWords(
          style: part.type.base.copyWith(
            color: part.isSelected
                ? c.primary.base
                : part.isHovered && !isInPanel
                ? c.primary.hover
                : c.text,
          ),
          duration: antSlow,
          child: Text(entry.label),
        ),
      ),
    );
  }
}

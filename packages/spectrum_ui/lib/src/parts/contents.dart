/// The contents of a page: "On this page".
library;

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
import 'page.dart';

export 'package:ui_core/ui_core.dart'
    show RawContentsController, RawContentsEntry, RawContentsHeading;

/// Shows the headings of a long page in a list, which marks the one that is read
/// and goes to any of them.
///
/// The list stands at the side of a wide page. On a narrow one a button above
/// it, with the name of the section, opens the list.
///
/// It finds the title of a `SpectrumSectionHeader` in [child] by itself. Put a
/// heading of your own in a [RawContentsHeading].
///
/// ```dart
/// const SpectrumContents(
///   child: SingleChildScrollView(
///     child: Column(
///       crossAxisAlignment: CrossAxisAlignment.stretch,
///       children: [
///         SpectrumSectionHeader(title: Text('Install')),
///         Text('Add the package.'),
///         SpectrumSectionHeader(title: Text('Configure')),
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
/// SpectrumContents(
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
class SpectrumContents extends StatelessWidget {
  /// Shows the headings of [child].
  const SpectrumContents({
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
    final part = SpectrumPart(context, const [], const {});
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 16, top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The list has this name already.
          ExcludeSemantics(
            child: Padding(
              padding: const EdgeInsetsDirectional.only(start: 12, bottom: 8),
              child: Text(
                RawWidgetsLocalizations.of(context).contentsLabel,
                style: part.type.title.s.copyWith(color: part.colors.heading),
              ),
            ),
          ),
          Flexible(
            child: RawContentsList(
              contents: contents,
              padding: EdgeInsets.only(
                bottom: MediaQuery.paddingOf(context).bottom,
              ),
              markDuration: const Duration(milliseconds: 200),
              markCurve: spectrumEase,
              markBuilder: (context) => const _Mark(),
              entryBuilder: (context, entry, states) => _Entry(
                entry: entry,
                depth: contents.depthOf(entry),
                states: states,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// The short line before the open place of a side navigation.
class _Mark extends StatelessWidget {
  const _Mark();

  @override
  Widget build(BuildContext context) {
    final part = SpectrumPart(context, const [], const {});
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Padding(
        padding: const EdgeInsetsDirectional.only(start: 4),
        child: DecoratedBox(
          decoration: ShapeDecoration(
            shape: const StadiumBorder(),
            color: part.colors.gray[800],
          ),
          child: SizedBox(
            width: 2,
            height: MediaQuery.textScalerOf(context).scale(part.px(18)),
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
    pagePadding: spectrumPageMargin(context),
    gap: 7,
    buttonBuilder: (context, anchor, margin) => RawButton(
      onPressed: anchor.toggle,
      expanded: anchor.isOpen,
      mouseCursor: SpectrumPart.cursor(const []),
      builder: (context, states, _) =>
          _face(context, states, margin, isOpen: anchor.isOpen),
    ),
    overlayBuilder: (context, info) => SpectrumFloating(
      info: info,
      layers: [SpectrumTheme.of(context).menuStyle],
      padding: const EdgeInsets.all(8),
      clip: true,
      child: RawContentsList(
        contents: contents,
        markDuration: const Duration(milliseconds: 200),
        markCurve: spectrumEase,
        markBuilder: (context) => const _Mark(),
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

  Widget _face(
    BuildContext context,
    Set<WidgetState> states,
    double margin, {
    required bool isOpen,
  }) {
    final part = SpectrumPart(context, const [], states);
    final c = part.colors;
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: c.gray[200])),
      ),
      child: part.surface(
        SpectrumFace(
          fill: c.gray[100].withValues(
            alpha: part.isHovered || part.isPressed || isOpen ? null : 0,
          ),
          radius: 0,
          focusGap: -2,
        ),
        sinks: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: math.max(
              part.px(40),
              RawTapTargets.of(context).sizeOn().height,
            ),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: margin, vertical: 8),
            child: Row(
              spacing: 8,
              children: [
                Expanded(
                  child: RawContentsTitle(
                    contents: contents,
                    style: part.words.copyWith(color: c.subdued),
                    sectionStyle: spectrumWeight(
                      part.words,
                      700,
                    ).copyWith(color: c.heading),
                  ),
                ),
                AnimatedRotation(
                  turns: isOpen ? .5 : 0,
                  duration: rawReduceMotionOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 150),
                  curve: spectrumEase,
                  child: RotatedBox(
                    quarterTurns: 1,
                    child: SpectrumMark(
                      SpectrumMarks.chevron100,
                      width: part.px(10),
                      color: c.body,
                    ),
                  ),
                ),
              ],
            ),
          ),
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
    final part = SpectrumPart(context, const [], states);
    final c = part.colors;
    final room = (part.px(32) - part.line) / 2;
    return SpectrumPressable(
      minSize: Size(0, RawTapTargets.of(context).sizeOn().height),
      alignment: AlignmentDirectional.centerStart,
      child: part.surface(
        SpectrumFace(
          fill: c.gray[200].withValues(
            alpha: isInPanel && part.isActive ? null : 0,
          ),
          radius: part.corners.control,
          focusGap: -2,
        ),
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            12 + depth * 16,
            room,
            8,
            room,
          ),
          child: Row(
            children: [
              Expanded(
                child: SpectrumWords(
                  style: spectrumWeight(part.words, part.isSelected ? 700 : 400)
                      .copyWith(
                        color: part.isSelected || part.isActive
                            ? c.heading
                            : isInPanel
                            ? c.body
                            : c.subdued,
                      ),
                  child: Text(entry.label),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

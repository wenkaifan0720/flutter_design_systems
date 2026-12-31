import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/semantics.dart' show SemanticsBinding;
import 'package:flutter/widgets.dart';

import 'haptics.dart';
import 'internal/list_index_lists.dart';
import 'localizations.dart';
import 'sliver_list.dart';

/// One mark of a [RawListIndex], for its [RawListIndex.markBuilder].
///
/// {@category Data display}
@immutable
class RawListIndexMark {
  /// Creates it.
  const RawListIndexMark({required this.label, this.touched = false});

  /// The section's label. Null for a mark that stands for the sections there is
  /// no room for, mostly drawn as a dot.
  final String? label;

  /// Whether a finger or a mouse holds the index at this section.
  final bool touched;

  @override
  bool operator ==(Object other) =>
      other is RawListIndexMark &&
      other.label == label &&
      other.touched == touched;

  @override
  int get hashCode => Object.hash(label, touched);
}

/// An index of letters at the end side of a list, as in a phone's contacts: a
/// touch on a letter shows its section at once, and a finger that slides along
/// the letters goes from section to section.
///
/// [child] is the scroll view, a [CustomScrollView] with a [RawSliverList] for
/// each section or one for all of them; their [RawSliverList.indexLabels] are
/// the letters. Rows that lie between here and there are not built, however far
/// it goes.
///
/// The letters stand in the middle of the room that [padding] leaves. Where
/// there is too little for all of them, every other one gives way to a mark
/// without a label, and a finger still finds each section. The index takes the
/// whole height: over the first letter is the first section, under the last the
/// last. While it is there the scroll view shows no scrollbar.
///
/// A screen reader finds one control, named [semanticLabel], whose value is the
/// section at the top and which goes to the next or the one before.
///
/// ```dart
/// RawListIndex(
///   markExtent: 14,
///   markBuilder: (context, mark) => Text(mark.label ?? '•'),
///   child: CustomScrollView(
///     slivers: [
///       for (final (letter, names) in people)
///         RawSliverList(
///           indexLabels: {0: letter},
///           delegate: SliverChildListDelegate([
///             Text(letter),
///             for (final name in names) Text(name),
///           ]),
///         ),
///     ],
///   ),
/// )
/// ```
///
/// {@category Data display}
class RawListIndex extends StatefulWidget {
  /// Creates it.
  const RawListIndex({
    super.key,
    required this.markBuilder,
    required this.markExtent,
    this.dotExtent,
    this.minWidth = 0,
    this.padding,
    this.landing,
    this.enabled = true,
    this.semanticLabel,
    required this.child,
  });

  /// Draws a mark. It stands in the middle of its height, and the widest one
  /// makes the index as wide.
  final Widget Function(BuildContext context, RawListIndexMark mark)
  markBuilder;

  /// How high a mark with a label is, with the room to the next.
  final double markExtent;

  /// How high a mark without one is; [markExtent] when null.
  final double? dotExtent;

  /// How wide the index is at least, from the side: where a finger finds it.
  final double minWidth;

  /// The room at the top and the bottom that bars take of the scroll view; the
  /// safe area's when null, [MediaQueryData.padding]. The on-screen keyboard's
  /// is left free as well, as far as it lies over it.
  final EdgeInsetsGeometry? padding;

  /// How far under the top of the scroll view a section begins that was jumped
  /// to; the top of [padding] when null. Less than that where a bar over the
  /// list is lower once the list is scrolled.
  final double? landing;

  /// Whether it is there. Without it the scroll view keeps its scrollbar.
  final bool enabled;

  /// What a screen reader calls it;
  /// [RawWidgetsLocalizations.sectionIndexLabel] when null.
  final String? semanticLabel;

  /// The scroll view.
  final Widget child;

  @override
  State<RawListIndex> createState() => _RawListIndexState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ObjectFlagProperty.has('markBuilder', markBuilder))
      ..add(DoubleProperty('markExtent', markExtent))
      ..add(DoubleProperty('dotExtent', dotExtent, defaultValue: null))
      ..add(DoubleProperty('minWidth', minWidth, defaultValue: 0))
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'padding',
          padding,
          defaultValue: null,
        ),
      )
      ..add(DoubleProperty('landing', landing, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

class _RawListIndexState extends State<RawListIndex> {
  final _lists = ListIndexLists();

  @override
  void dispose() {
    _lists.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.passthrough,
    children: [
      ScrollConfiguration(
        behavior: ListIndexScrolling(
          ScrollConfiguration.of(context),
          _lists,
          bar: !widget.enabled,
        ),
        child: ListIndexScope(lists: _lists, child: widget.child),
      ),
      if (widget.enabled)
        PositionedDirectional(
          top: 0,
          end: 0,
          bottom: 0,
          child: _Marks(index: widget, lists: _lists),
        ),
    ],
  );
}

class _Marks extends StatefulWidget {
  const _Marks({required this.index, required this.lists});

  final RawListIndex index;
  final ListIndexLists lists;

  @override
  State<_Marks> createState() => _MarksState();
}

class _MarksState extends State<_Marks> {
  // The finger or mouse on it, and the section it is at.
  int? _pointer, _touched;
  Drag? _swipe;
  ScrollPosition? _heard;
  int _current = 0;

  // As laid out: the sections, where the marks begin and how high they are.
  List<ListIndexSection> _sections = const [];
  double _top = 0, _height = 0;

  double get _landing => widget.index.landing ?? _bars.top;

  EdgeInsets get _bars =>
      (widget.index.padding ??
              MediaQuery.maybePaddingOf(context) ??
              EdgeInsets.zero)
          .resolve(Directionality.of(context));

  @override
  void initState() {
    super.initState();
    widget.lists.addListener(_changed);
    SemanticsBinding.instance.addSemanticsEnabledListener(_scrolled);
  }

  @override
  void didUpdateWidget(_Marks old) {
    super.didUpdateWidget(old);
    if (identical(old.lists, widget.lists)) return;
    old.lists.removeListener(_changed);
    widget.lists.addListener(_changed);
  }

  @override
  void dispose() {
    SemanticsBinding.instance.removeSemanticsEnabledListener(_scrolled);
    widget.lists.removeListener(_changed);
    _heard?.removeListener(_scrolled);
    super.dispose();
  }

  // Where it began on its page when it was last looked at, for the keyboard.
  double _from = 0;
  bool _laid = false;

  double get _place {
    final box = context.findRenderObject(),
        page = ModalRoute.of(context)?.subtreeContext?.findRenderObject();
    if (box is! RenderBox || !box.attached) return 0;
    return MatrixUtils.transformPoint(box.getTransformTo(page), Offset.zero).dy;
  }

  // How much of the lower end of [height] the keyboard covers.
  double _covered(double height) {
    final keyboard = MediaQuery.maybeViewInsetsOf(context)?.bottom ?? 0;
    if (keyboard == 0) return 0;
    // Before its first frame it has no place yet, and a page that moves with
    // the keyboard is a step behind.
    if (_laid) _from = _place;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _laid = true;
      if ((_place - _from).abs() > .5) setState(() {});
    });
    final page = MediaQuery.sizeOf(context).height;
    return math.max(0, _from + height - (page - keyboard));
  }

  // The lists say so as they are built or taken down, when nothing else can be.
  void _changed() {
    if (SchedulerBinding.instance.schedulerPhase == SchedulerPhase.idle) {
      setState(() {});
      return;
    }
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() {});
    });
  }

  void _hear(ScrollPosition? position) {
    if (identical(position, _heard)) return;
    _heard?.removeListener(_scrolled);
    _heard = position?..addListener(_scrolled);
  }

  // A screen reader's value is the section at the top.
  void _scrolled() {
    if (!mounted || !SemanticsBinding.instance.semanticsEnabled) return;
    final phase = SchedulerBinding.instance.schedulerPhase;
    if (phase == SchedulerPhase.persistentCallbacks) return _later();
    final now = ListIndexLists.current(_sections, _landing);
    if (now != _current) setState(() => _current = now);
  }

  // Once the list is laid out.
  bool _waits = false;
  void _later() {
    if (_waits || !SemanticsBinding.instance.semanticsEnabled) return;
    _waits = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _waits = false;
      _scrolled();
    });
  }

  void _go(int to) {
    if (to < 0 || to >= _sections.length) return;
    RawHaptics.of(context).selectionChanged?.call();
    widget.lists.jump(_sections[to], _landing);
  }

  void _at(Offset place, {bool down = false}) {
    if (_sections.isEmpty) return;
    final to = _height == 0
        ? 0
        : ((place.dy - _top) / _height * _sections.length).floor().clamp(
            0,
            _sections.length - 1,
          );
    if (!down && to == _touched) return;
    _go(to);
    setState(() => _touched = to);
  }

  void _down(PointerDownEvent event) {
    if (_pointer != null || event.buttons & kPrimaryButton == 0) return;
    _pointer = event.pointer;
    _at(event.localPosition, down: true);
  }

  void _move(PointerMoveEvent event) {
    if (event.pointer == _pointer) _at(event.localPosition);
  }

  void _up(PointerEvent event) {
    if (event.pointer != _pointer) return;
    _pointer = null;
    setState(() => _touched = null);
  }

  // A wheel, or two fingers on a trackpad, scroll the list from here too.
  void _wheel(PointerSignalEvent event) {
    if (event is! PointerScrollEvent) return;
    GestureBinding.instance.pointerSignalResolver.register(
      event,
      (_) => _heard?.pointerScroll(event.scrollDelta.dy),
    );
  }

  // The marks for [count] sections in [room]: the section each stands for, or
  // null for a dot. As a phone's: a letter and a dot by turns, the letters as
  // evenly as they go, and the last two always.
  List<int?> _fit(int count, double room) {
    final most = (room / widget.index.markExtent + .001).floor();
    if (count <= most) return [for (var i = 0; i < count; i++) i];
    final dots = most ~/ 2 - 1;
    if (dots < 1) return const [];
    return [
      0,
      for (var i = 1; i <= dots; i++) ...[
        null,
        (i * (count - 2) / dots + .001).round(),
      ],
      count - 1,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final index = widget.index,
        words =
            index.semanticLabel ??
            RawWidgetsLocalizations.of(context).sectionIndexLabel;
    return LayoutBuilder(
      builder: (context, box) {
        final sections = _sections = widget.lists.sections();
        _hear(
          sections.isEmpty ? null : ListIndexLists.positionOf(sections.first),
        );
        if (sections.isEmpty) return const SizedBox.shrink();
        final padding = _bars,
            foot = math.max(padding.bottom, _covered(box.maxHeight)),
            room = math.max(0.0, box.maxHeight - padding.top - foot),
            marks = _fit(sections.length, room),
            dot = index.dotExtent ?? index.markExtent;
        _height = marks.fold(
          0,
          (sum, mark) => sum + (mark == null ? dot : index.markExtent),
        );
        _top = padding.top + (room - _height) / 2;
        _later();
        final current = math.min(_current, sections.length - 1);
        final next = current + 1 < sections.length ? current + 1 : null,
            before = current > 0 ? current - 1 : null;
        return Semantics(
          container: true,
          slider: true,
          label: words,
          value: sections[current].label,
          increasedValue: next == null ? null : sections[next].label,
          decreasedValue: before == null ? null : sections[before].label,
          onIncrease: next == null ? null : () => _go(next),
          onDecrease: before == null ? null : () => _go(before),
          excludeSemantics: true,
          child: RawGestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            gestures: {
              // Nothing else has the finger from the moment it lies here.
              EagerGestureRecognizer:
                  GestureRecognizerFactoryWithHandlers<EagerGestureRecognizer>(
                    () => EagerGestureRecognizer(
                      allowedButtonsFilter: (buttons) =>
                          buttons == kPrimaryButton,
                    ),
                    (_) {},
                  ),
              VerticalDragGestureRecognizer:
                  GestureRecognizerFactoryWithHandlers<
                    VerticalDragGestureRecognizer
                  >(
                    () => VerticalDragGestureRecognizer(
                      supportedDevices: const {PointerDeviceKind.trackpad},
                    ),
                    (swipe) => swipe
                      ..onStart = (details) {
                        _swipe = _heard?.drag(details, () => _swipe = null);
                      }
                      ..onUpdate = (details) {
                        _swipe?.update(details);
                      }
                      ..onEnd = (details) {
                        _swipe?.end(details);
                      }
                      ..onCancel = () {
                        _swipe?.cancel();
                      },
                  ),
            },
            child: Listener(
              behavior: HitTestBehavior.opaque,
              onPointerDown: _down,
              onPointerMove: _move,
              onPointerUp: _up,
              onPointerCancel: _up,
              onPointerSignal: _wheel,
              child: ConstrainedBox(
                constraints: BoxConstraints(minWidth: index.minWidth),
                child: Padding(
                  padding: EdgeInsets.only(top: math.max(0, _top)),
                  child: Column(
                    children: [
                      for (final mark in marks)
                        SizedBox(
                          height: mark == null ? dot : index.markExtent,
                          child: Center(
                            widthFactor: 1,
                            child: index.markBuilder(
                              context,
                              RawListIndexMark(
                                label: mark == null
                                    ? null
                                    : sections[mark].label,
                                touched: mark != null && mark == _touched,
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
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('touched', _touched, defaultValue: null));
  }
}

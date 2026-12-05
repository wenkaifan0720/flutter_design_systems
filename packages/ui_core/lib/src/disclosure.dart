/// A disclosure, headless: a header that opens and shuts a region under it,
/// on a spring the design system gives; and an accordion, a group of
/// disclosures whose policies (one open or several, the open one shutting or
/// not) are parameters. The design system paints the header, the region and
/// how they stand.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';

import 'localizations.dart';
import 'motion.dart';
import 'pressable.dart' show RawButton;

/// What a [RawDisclosure]'s builders paint from.
///
/// {@category Controls}
@immutable
class RawDisclosureDetails {
  /// The disclosure's state; the disclosure makes it.
  const RawDisclosureDetails({
    required this.isExpanded,
    required this.animation,
    required this.toggle,
  });

  /// Whether it is open. It turns as a press asks, before the region has
  /// moved: a chevron's turn and the header's text follow it.
  final bool isExpanded;

  /// The region's presence on [RawDisclosure.motion]: 0 shut, 1 open. An
  /// underdamped spring passes 1 and comes back (and below 0 as it shuts):
  /// clamp it for a `heightFactor` or an `Opacity`.
  final Animation<double> animation;

  /// Opens it when shut, shuts it when open: the header's press. Null while
  /// [RawDisclosure.enabled] is false, which a [RawButton]-like header shows
  /// as disabled.
  final VoidCallback? toggle;
}

/// Paints a [RawDisclosure]'s header or region from its [details].
///
/// {@category Controls}
typedef RawDisclosureBuilder = Widget Function(
  BuildContext context,
  RawDisclosureDetails details,
);

/// Lays out a [RawDisclosure]'s [header] and [body]; [body] is null while
/// it is shut and settled.
///
/// {@category Controls}
typedef RawDisclosureLayoutBuilder = Widget Function(
  BuildContext context,
  Widget header,
  Widget? body,
);

/// A header that opens and shuts a region under it, as Flutter's
/// `ExpansionTile` and the web's `<details>` do.
///
/// ## Anatomy
///
/// - The header ([headerBuilder]): one control the design system paints, a
///   `RawButton` whose `onPressed` is [RawDisclosureDetails.toggle]. The
///   disclosure merges it into one node with its state.
/// - The region ([bodyBuilder]): what opens, built while open or moving,
///   gone once shut (kept offstage with [maintainState]). [bodyBuilder]
///   reveals it as it likes from [RawDisclosureDetails.animation] (a
///   `ClipRect` round an `Align` whose `heightFactor` is the presence, a
///   fade, a slide), or shows it at once with [RawMotion.none].
/// - The layout ([layoutBuilder]): where the two stand; a column, header
///   over region, by default.
///
/// ## States
///
/// Open or shut: uncontrolled from [initiallyExpanded], controlled by
/// [expanded] (a press then only tells [onExpansionChanged]), driven by
/// Flutter's [ExpansibleController] ([controller]), or a member of the
/// nearest [RawAccordion] by its [value]. Disabled ([enabled] false): the
/// header gets no toggle. Moving: the region's presence runs on [motion]
/// from wherever it is, under the app's `RawMotionScope` and the reader's
/// Reduce Motion.
///
/// ## Keyboard
///
/// The header is one tab stop: Enter and Space press it, as any
/// `RawButton`. The region's controls follow it in the tab order while it
/// is open, and leave it as it shuts. Shut while the focus is in the
/// region (a pointer pressed the header, an accordion opened another), the
/// focus goes to the header, not to the page.
///
/// ## Screen reader
///
/// The header is heard as a button, expanded or collapsed, its tap named
/// Expand or Collapse ([RawWidgetsLocalizations.collapsedIconTapHint]); a
/// heading too with [heading]. Open, it controls the region (its
/// `controlsNodes`), a region named [regionLabel] (`SemanticsRole.region`)
/// when one is given. Shutting, the region is gone to a screen reader at
/// once, while its picture still folds.
///
/// ```dart
/// RawDisclosure(
///   headerBuilder: (context, details) => RawButton(
///     onPressed: details.toggle,
///     semanticLabel: 'Shipping',
///     excludeSemantics: true,
///     builder: (context, states, _) => const Text('Shipping'),
///   ),
///   bodyBuilder: (context, details) => SizeTransition(
///     sizeFactor: details.animation,
///     child: const Text('Ships in two days.'),
///   ),
/// )
/// ```
///
/// {@category Recipes}
/// {@category Controls}
class RawDisclosure extends StatefulWidget {
  /// A disclosure whose header [headerBuilder] paints over the region
  /// [bodyBuilder] paints.
  const RawDisclosure({
    super.key,
    required this.headerBuilder,
    required this.bodyBuilder,
    this.layoutBuilder,
    this.expanded,
    this.initiallyExpanded = false,
    this.onExpansionChanged,
    this.controller,
    this.value,
    this.enabled = true,
    this.heading = false,
    this.regionLabel,
    this.maintainState = false,
    this.motion = const RawMotion.spring(dampingRatio: 1, stiffness: 700),
  }) : assert(
         expanded == null || controller == null,
         'expanded or controller, not both',
       );

  /// Paints the header: one control that calls
  /// [RawDisclosureDetails.toggle]. A screen reader's node for it is the
  /// header's whole box: a control narrower than its row (a link-like
  /// title at the start) stands in an `Align` that [layoutBuilder] places,
  /// not one inside the header, so the node outlines no more than a tap
  /// reaches.
  final RawDisclosureBuilder headerBuilder;

  /// Paints the region, revealing it as it likes from
  /// [RawDisclosureDetails.animation].
  final RawDisclosureBuilder bodyBuilder;

  /// Lays out the header and the region (null while shut); null: a column,
  /// stretched, header first.
  final RawDisclosureLayoutBuilder? layoutBuilder;

  /// Whether it is open, the caller's; null: its own, from
  /// [initiallyExpanded].
  final bool? expanded;

  /// Whether it starts open while [expanded] and [controller] are null and
  /// no [RawAccordion] holds it.
  final bool initiallyExpanded;

  /// Told the next state as a person opens or shuts it.
  final ValueChanged<bool>? onExpansionChanged;

  /// Opens and shuts it from outside, as Flutter's `ExpansionTile` takes
  /// one; the caller's, never disposed here. Null: [expanded] or its own.
  final ExpansibleController? controller;

  /// Which of its [RawAccordion]'s sections it is; null: it stands alone,
  /// even inside an accordion.
  final Object? value;

  /// Whether a person may open and shut it. Defaults to true.
  final bool enabled;

  /// Whether a screen reader hears the header as a heading too, as an
  /// accordion's sections are. Defaults to false. A heading's level is the
  /// design system's: a `Semantics(headingLevel:)` in the header.
  final bool heading;

  /// What a screen reader calls the region, usually the header's text;
  /// null: the region has no role of its own, and is read after the header.
  final String? regionLabel;

  /// Whether a shut region stays built, offstage, keeping its state (a
  /// field's text, a list's scroll). Defaults to false: it is built again
  /// as it opens.
  final bool maintainState;

  /// How the region moves: a spring by default (critically damped, k 700),
  /// [RawMotion.none] to open and shut at once. Reduced under the app's
  /// `RawMotionScope` and the reader's Reduce Motion.
  final RawMotion motion;

  @override
  State<RawDisclosure> createState() => _RawDisclosureState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        ObjectFlagProperty<RawDisclosureBuilder>.has(
          'headerBuilder',
          headerBuilder,
        ),
      )
      ..add(
        ObjectFlagProperty<RawDisclosureBuilder>.has(
          'bodyBuilder',
          bodyBuilder,
        ),
      )
      ..add(
        ObjectFlagProperty<RawDisclosureLayoutBuilder>.has(
          'layoutBuilder',
          layoutBuilder,
        ),
      )
      ..add(DiagnosticsProperty<bool>('expanded', expanded, defaultValue: null))
      ..add(
        FlagProperty(
          'initiallyExpanded',
          value: initiallyExpanded,
          ifTrue: 'initiallyExpanded',
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<bool>>.has(
          'onExpansionChanged',
          onExpansionChanged,
        ),
      )
      ..add(
        DiagnosticsProperty<ExpansibleController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<Object>('value', value, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(FlagProperty('heading', value: heading, ifTrue: 'heading'))
      ..add(StringProperty('regionLabel', regionLabel, defaultValue: null))
      ..add(
        FlagProperty(
          'maintainState',
          value: maintainState,
          ifTrue: 'maintainState',
        ),
      )
      ..add(
        DiagnosticsProperty<RawMotion>(
          'motion',
          motion,
          defaultValue: const RawMotion.spring(dampingRatio: 1, stiffness: 700),
        ),
      );
  }
}

class _RawDisclosureState extends State<RawDisclosure>
    with SingleTickerProviderStateMixin {
  late bool _own = widget.initiallyExpanded;
  _AccordionScope? _group;
  // The state the region last moved to; null before the first.
  bool? _shown;
  late final AnimationController _presence = AnimationController.unbounded(
    vsync: this,
  )..addStatusListener(_moved);
  // Round the header and the region, taking no focus themselves.
  final FocusNode _headerArea = FocusNode(
    debugLabel: 'RawDisclosure header',
    canRequestFocus: false,
    skipTraversal: true,
  );
  final FocusNode _bodyArea = FocusNode(
    debugLabel: 'RawDisclosure region',
    canRequestFocus: false,
    skipTraversal: true,
  );

  // The region's node, which the header controls.
  late final String _regionId = 'RawDisclosure ${shortHash(this)}';

  bool get _inGroup => _group != null && widget.value != null;

  bool get _isExpanded {
    if (_inGroup) return _group!.isExpanded(widget.value);
    return widget.controller?.isExpanded ?? widget.expanded ?? _own;
  }

  @override
  void initState() {
    super.initState();
    widget.controller?.addListener(_sync);
    _bodyArea.addListener(_bodyFocusChanged);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _group = context.dependOnInheritedWidgetOfExactType<_AccordionScope>();
    _sync();
  }

  @override
  void didUpdateWidget(RawDisclosure oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.removeListener(_sync);
      widget.controller?.addListener(_sync);
    }
    _sync();
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_sync);
    _bodyArea.removeListener(_bodyFocusChanged);
    _presence.dispose();
    _headerArea.dispose();
    _bodyArea.dispose();
    super.dispose();
  }

  // The animation started or stopped: the region comes or goes.
  void _moved(AnimationStatus status) {
    if (mounted) setState(() {});
  }

  // The focus left the region while it shuts: it leaves the tab order now.
  void _bodyFocusChanged() {
    if (mounted && _shown == false) setState(() {});
  }

  // Moves the region to the state in force, and the focus out of a region
  // that shuts round it.
  void _sync() {
    final expanded = _isExpanded;
    final shown = _shown;
    if (shown == expanded) return;
    _shown = expanded;
    if (shown == null) {
      // The first state: there, not moving.
      _presence.value = expanded ? 1 : 0;
      return;
    }
    if (!expanded) _keepFocus();
    widget.motion.drive(
      _presence,
      expanded ? 1 : 0,
      mode: RawMotionScope.of(context),
    );
    if (widget.controller != null && mounted) setState(() {});
  }

  // Shutting with the focus inside: to the header's control, before the
  // region leaves the tab order.
  void _keepFocus() {
    if (!_bodyArea.hasFocus) return;
    for (final node in _headerArea.descendants) {
      if (node.canRequestFocus && !node.skipTraversal) {
        node.requestFocus();
        return;
      }
    }
  }

  void _toggle() {
    final next = !_isExpanded;
    if (_inGroup) {
      if (!_group!.toggle(widget.value)) return;
    } else if (widget.controller case final controller?) {
      next ? controller.expand() : controller.collapse();
    } else if (widget.expanded == null) {
      setState(() => _own = next);
      _sync();
    }
    widget.onExpansionChanged?.call(next);
  }

  @override
  Widget build(BuildContext context) {
    final expanded = _isExpanded;
    final details = RawDisclosureDetails(
      isExpanded: expanded,
      animation: _presence,
      toggle: widget.enabled ? _toggle : null,
    );
    final words = RawWidgetsLocalizations.of(context);
    final region = expanded || _presence.isAnimating || _presence.value > 0;
    final header = MergeSemantics(
      child: Semantics(
        expanded: expanded,
        header: widget.heading ? true : null,
        controlsNodes: expanded ? {_regionId} : null,
        onTapHint: widget.enabled
            ? (expanded
                  ? words.expandedIconTapHint
                  : words.collapsedIconTapHint)
            : null,
        child: Focus(
          focusNode: _headerArea,
          includeSemantics: false,
          child: widget.headerBuilder(context, details),
        ),
      ),
    );
    Widget? body;
    if (region || widget.maintainState) {
      final label = widget.regionLabel;
      body = Semantics(
        container: true,
        explicitChildNodes: true,
        identifier: _regionId,
        role: label == null ? null : SemanticsRole.region,
        label: label,
        child: widget.bodyBuilder(context, details),
      );
      body = ExcludeSemantics(excluding: !expanded, child: body);
      body = Focus(
        focusNode: _bodyArea,
        includeSemantics: false,
        // Shutting, its controls leave the tab order, once the focus is
        // out of them.
        child: ExcludeFocus(
          excluding: !expanded && !_bodyArea.hasFocus,
          child: body,
        ),
      );
      if (!region) {
        body = Offstage(child: TickerMode(enabled: false, child: body));
      }
    }
    return widget.layoutBuilder?.call(context, header, body) ??
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [header, ?body],
        );
  }
}

/// A group of [RawDisclosure]s, each joining it by its `value`: which are
/// open, and the policies that keep them so.
///
/// Several open at once ([multiple], the default, as Flutter's
/// `ExpansionPanelList`), or one ([multiple] false, as
/// `ExpansionPanelList.radio`), the open one shutting on its header's
/// press unless [collapsible] is false. Uncontrolled from
/// [initiallyExpanded], or controlled by [expanded], a press then only
/// telling [onExpansionChanged].
///
/// It paints nothing and lays out nothing: [child] holds the disclosures
/// wherever the design system puts them (a column with rules between, a
/// card, a "Show all" over them that sets [expanded]). Each disclosure keeps
/// its own keyboard handling and its own semantics; Tab goes from one header
/// to the next through any open region, as in Material.
///
/// ```dart
/// RawAccordion<String>(
///   multiple: false,
///   child: Column(
///     children: [
///       for (final topic in const ['Shipping', 'Returns'])
///         RawDisclosure(
///           value: topic,
///           heading: true,
///           headerBuilder: (context, details) => RawButton(
///             onPressed: details.toggle,
///             semanticLabel: topic,
///             excludeSemantics: true,
///             builder: (context, states, _) => Text(topic),
///           ),
///           bodyBuilder: (context, details) => SizeTransition(
///             sizeFactor: details.animation,
///             child: Text('About $topic'),
///           ),
///         ),
///     ],
///   ),
/// )
/// ```
///
/// {@category Controls}
class RawAccordion<T> extends StatefulWidget {
  /// A group of the disclosures in [child].
  const RawAccordion({
    super.key,
    required this.child,
    this.expanded,
    this.initiallyExpanded = const {},
    this.onExpansionChanged,
    this.multiple = true,
    this.collapsible = true,
  }) : assert(
         multiple || (expanded?.length ?? initiallyExpanded.length) <= 1,
         'one open at most when not multiple',
       );

  /// The disclosures, wherever the design system lays them out.
  final Widget child;

  /// The open sections' values, the caller's; null: its own, from
  /// [initiallyExpanded].
  final Set<T>? expanded;

  /// The sections open at first while [expanded] is null.
  final Set<T> initiallyExpanded;

  /// Told the open sections' values as a person opens or shuts one.
  final ValueChanged<Set<T>>? onExpansionChanged;

  /// Whether several may be open at once. Defaults to true; false: opening
  /// one shuts the one open.
  final bool multiple;

  /// Whether the open section shuts on its header's press while only one
  /// may be open ([multiple] false). Defaults to true; false keeps one open
  /// once one is. With [multiple] any shuts.
  final bool collapsible;

  @override
  State<RawAccordion<T>> createState() => _RawAccordionState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('expanded', expanded, defaultValue: null))
      ..add(
        IterableProperty<T>(
          'initiallyExpanded',
          initiallyExpanded,
          defaultValue: const <Never>{},
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<Set<T>>>.has(
          'onExpansionChanged',
          onExpansionChanged,
        ),
      )
      ..add(FlagProperty('multiple', value: multiple, ifFalse: 'single'))
      ..add(
        FlagProperty(
          'collapsible',
          value: collapsible,
          ifFalse: 'not collapsible',
        ),
      );
  }
}

class _RawAccordionState<T> extends State<RawAccordion<T>> {
  late Set<T> _own = {...widget.initiallyExpanded};

  Set<T> get _open => widget.expanded ?? _own;

  // Opens or shuts [value]'s section as its header asks; false when the
  // policies keep it as it is.
  bool _toggle(Object? value) {
    if (value is! T) return false;
    final open = _open;
    final Set<T> next;
    if (open.contains(value)) {
      if (!widget.multiple && !widget.collapsible) return false;
      next = {...open}..remove(value);
    } else {
      next = widget.multiple ? {...open, value} : {value};
    }
    if (widget.expanded == null) setState(() => _own = next);
    widget.onExpansionChanged?.call(next);
    return true;
  }

  @override
  Widget build(BuildContext context) => _AccordionScope(
    open: Set.unmodifiable(_open),
    toggle: _toggle,
    child: widget.child,
  );
}

// What an accordion's disclosures read of it.
class _AccordionScope extends InheritedWidget {
  const _AccordionScope({
    required this.open,
    required this.toggle,
    required super.child,
  });

  final Set<Object?> open;
  final bool Function(Object? value) toggle;

  bool isExpanded(Object? value) => open.contains(value);

  @override
  bool updateShouldNotify(_AccordionScope oldWidget) =>
      !setEquals(open, oldWidget.open);
}

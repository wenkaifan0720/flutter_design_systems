import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'internal/face_scope.dart';
import 'platform.dart';

/// What reaches a design system's controls: a finger, or a pointer (a
/// mouse, a trackpad, a stylus that hovers).
///
/// Material's `MaterialTapTargetSize` decides the same by platform: padded
/// on Android, iOS and Fuchsia, shrink-wrapped on desktops.
///
/// {@category Accessibility}
enum RawInput {
  /// A finger: a target at least [RawTapTargets.touch].
  touch,

  /// A pointer: a target at least [RawTapTargets.pointer].
  ///
  /// That minimum is 24 by 24 unless the design system raises it: a tap
  /// target, not a visible box's height. A visible box that stands taller on
  /// a desk (a 36 px button or field) sets its own height, as a
  /// [ConstrainedBox] or a `RawControlBox(minHeight: 36)` does;
  /// [RawTapTargetPadding] grows it to 24 there, no more.
  pointer;

  /// The input [platform] is reached by: [touch] on Android, iOS and
  /// Fuchsia, [pointer] on macOS, Windows and Linux.
  static RawInput forPlatform(TargetPlatform platform) => switch (platform) {
    TargetPlatform.android ||
    TargetPlatform.iOS ||
    TargetPlatform.fuchsia => touch,
    TargetPlatform.macOS ||
    TargetPlatform.windows ||
    TargetPlatform.linux => pointer,
  };
}

/// The least area a tap must reach on a control, by what reaches it: 40 by
/// 40 for a finger and 24 by 24 for a pointer, unless a design system or an
/// app sets its own.
///
/// 24 is WCAG 2.2's minimum (success criterion 2.5.8, level AA). 40 sits
/// between it and the platforms' guidelines, Android's 48 and Apple's 44, so
/// a dense design stays usable by touch. To follow a platform's guideline,
/// set [material] (48) or [cupertino] (44) with a [RawTapTargetScope] round
/// the app; screens then meet Flutter's `androidTapTargetGuideline` or
/// `iOSTapTargetGuideline`. [RawTapTargetPadding] lays a control out at the
/// size, and `DesignTapTargetCheck` in `package:ui_core_test` holds every
/// screen to it. Density never shrinks the target: a compact control keeps
/// it, with more room round its visible box.
///
/// ```dart
/// RawTapTargetScope(targets: RawTapTargets.material, child: app)
/// ```
///
/// See also:
///
///  * [RawTapTargetPadding], which lays a control out at the minimum size.
///  * [RawDensity], which tightens a control's visible box, never its target.
///
/// {@category Accessibility}
@immutable
class RawTapTargets with Diagnosticable {
  /// Minimum tap targets for [touch] and [pointer]; [input] null reads the
  /// platform's.
  const RawTapTargets({
    this.touch = const Size.square(40),
    this.pointer = const Size.square(24),
    this.input,
  });

  /// The sizes when nothing sets its own: 40 for a finger, 24 for a pointer,
  /// the input by platform.
  static const RawTapTargets fallback = RawTapTargets();

  /// Android's and Material's guideline: 48 by 48 for a finger, Material's
  /// `kMinInteractiveDimension`; 24 by 24 for a pointer.
  static const RawTapTargets material = RawTapTargets(touch: Size.square(48));

  /// Apple's guideline for iOS and iPadOS: 44 by 44 points for a finger; 24
  /// by 24 for a pointer.
  static const RawTapTargets cupertino = RawTapTargets(touch: Size.square(44));

  /// The least area a finger's tap reaches.
  final Size touch;

  /// The least area a pointer's click reaches.
  final Size pointer;

  /// What reaches the controls; null: by the platform
  /// ([RawInput.forPlatform]).
  final RawInput? input;

  /// What reaches the controls on [platform] (the running one when null).
  RawInput inputOn([TargetPlatform? platform]) =>
      input ??
      RawInput.forPlatform(platform ?? _platform ?? defaultTargetPlatform);

  // The platform a RawPlatformScope gave [of], for an input left to the
  // platform; null: the device's.
  TargetPlatform? get _platform => null;

  /// The least size for [input].
  Size sizeFor(RawInput input) => switch (input) {
    RawInput.touch => touch,
    RawInput.pointer => pointer,
  };

  /// The least size for what reaches the controls on [platform] (the running
  /// one when null).
  Size sizeOn([TargetPlatform? platform]) => sizeFor(inputOn(platform));

  /// The old name of [sizeFor].
  @Deprecated('Use sizeFor. This was renamed in ui_core 3.1.0.')
  Size floorFor(RawInput input) => sizeFor(input);

  /// The old name of [sizeOn].
  @Deprecated('Use sizeOn. This was renamed in ui_core 3.1.0.')
  Size floorOn([TargetPlatform? platform]) => sizeOn(platform);

  /// The minimum tap targets in effect at [context]: the nearest
  /// [RawTapTargetScope]'s, else [fallback].
  ///
  /// Where they set no [input], what reaches the controls follows the
  /// platform [RawPlatformScope.of] gives at [context], as Material's tap
  /// targets follow `ThemeData.platform`; a platform given to [inputOn] or
  /// [sizeOn] still wins.
  static RawTapTargets of(BuildContext context) {
    final targets = maybeOf(context) ?? fallback;
    final platform = RawPlatformScope.maybeOf(context);
    if (platform == null || targets.input != null) return targets;
    return _PlatformTapTargets(targets, platform);
  }

  /// The nearest [RawTapTargetScope]'s minimum tap targets, or null when
  /// there is none.
  static RawTapTargets? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<RawTapTargetScope>()?.targets;

  /// This with the given fields changed.
  RawTapTargets copyWith({Size? touch, Size? pointer, RawInput? input}) =>
      RawTapTargets(
        touch: touch ?? this.touch,
        pointer: pointer ?? this.pointer,
        input: input ?? this.input,
      );

  /// Between [a] and [b], for a theme that lerps: the minimum sizes move,
  /// never under nothing (a curve past either end), and [input] steps at half
  /// way.
  static RawTapTargets lerp(RawTapTargets a, RawTapTargets b, double t) {
    if (identical(a, b)) return a;
    Size between(Size x, Size y) {
      final size = Size.lerp(x, y, t)!;
      return Size(math.max(0, size.width), math.max(0, size.height));
    }

    return RawTapTargets(
      touch: between(a.touch, b.touch),
      pointer: between(a.pointer, b.pointer),
      input: t < 0.5 ? a.input : b.input,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is RawTapTargets &&
      other.touch == touch &&
      other.pointer == pointer &&
      other.input == input &&
      other._platform == _platform;

  @override
  int get hashCode => Object.hash(touch, pointer, input, _platform);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<Size>('touch', touch, defaultValue: fallback.touch),
      )
      ..add(
        DiagnosticsProperty<Size>(
          'pointer',
          pointer,
          defaultValue: fallback.pointer,
        ),
      )
      ..add(EnumProperty<RawInput>('input', input, defaultValue: null));
  }
}

// Targets that leave the input to the platform, read under a
// RawPlatformScope: the scope's platform stands for the device's.
class _PlatformTapTargets extends RawTapTargets {
  _PlatformTapTargets(RawTapTargets targets, this._platform)
    : super(touch: targets.touch, pointer: targets.pointer);

  @override
  final TargetPlatform _platform;

  @override
  RawTapTargets copyWith({Size? touch, Size? pointer, RawInput? input}) {
    final changed = super.copyWith(
      touch: touch,
      pointer: pointer,
      input: input,
    );
    return input != null ? changed : _PlatformTapTargets(changed, _platform);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(EnumProperty<TargetPlatform>('platform', _platform));
  }
}

/// Declares the [targets] a design system's controls stand at for the
/// subtree, as a theme does; [RawTapTargets.of] reads them.
///
/// ```dart
/// RawTapTargetScope(
///   targets: RawTapTargets.material,
///   child: const Text('App'),
/// )
/// ```
///
/// {@category Accessibility}
class RawTapTargetScope extends InheritedTheme {
  /// Declares [targets] for [child].
  const RawTapTargetScope({
    super.key,
    required this.targets,
    required super.child,
  });

  /// The minimum tap targets for the controls below this widget.
  final RawTapTargets targets;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      RawTapTargetScope(targets: targets, child: child);

  @override
  bool updateShouldNotify(RawTapTargetScope oldWidget) =>
      targets != oldWidget.targets;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<RawTapTargets>('targets', targets));
  }
}

/// Lays [child] out at least [minSize] (the minimum size for what reaches
/// the controls, [RawTapTargets.of], when null), placed by [alignment], and
/// sends a tap anywhere in that area to the child's centre: the control's
/// layout, the area a tap reaches and the box a screen reader outlines are
/// one.
///
/// [alignment] is where the visible box stands in its target; the target
/// grows away from the edges it names. Centred, as Material's is, by
/// default. A visible box that starts on a column's keyline (a bare
/// checkbox, a round key) takes [AlignmentDirectional.centerStart], so its
/// drawn box, not its target, stands on the keyline and the target grows
/// toward the end, the top and the bottom; a field's trailing key takes
/// [AlignmentDirectional.centerEnd]. Both mirror right to left.
///
/// The visible box stands on whole device pixels: an offset that falls
/// between them (a 27 pt box centred in 40 stands 6.5 in) is rounded toward
/// the start edge (and the top), so a pixel-art design system's 1 px bevels
/// and a hairline stay sharp, and right to left mirrors left to right
/// exactly.
///
/// The control's semantics node spans the target too: what the child says
/// merges into one node the target's size, so a screen reader outlines, and
/// Flutter's tap-target guidelines (`meetsGuideline`) measure, the area a
/// tap reaches. Material's padded tap target (`MaterialTapTargetSize.padded`)
/// does the same. A control that widens only its own hit test past its box (a hit
/// slop) takes taps over its parent's bounds alone, since hit testing
/// reaches a child only inside its parent, while a screen reader outlines,
/// and Flutter's tap-target guidelines pass, the wider box.
///
/// The child is laid out under the constraints the target is given, as if
/// nothing stood round it; the target grows round it as far as they let.
///
/// It grows a control to the minimum size and no further, and that minimum
/// is a tap target, not a visible box: under a pointer it is 24 by 24
/// ([RawInput.pointer]) unless the design system raises it. A visible box
/// that stands 36 tall on a desk and 40 under a finger sets its own height
/// for each (its own [ConstrainedBox], a `RawControlBox`'s `minHeight`,
/// read from [RawTapTargets.inputOn]); this padding never makes a visible
/// box taller than 24 there.
///
/// ```dart
/// RawTapTargetPadding(
///   child: RawButton(onPressed: onPressed, builder: face),
/// )
/// ```
///
/// A visible box on the column's start edge:
///
/// ```dart
/// RawTapTargetPadding(
///   alignment: AlignmentDirectional.centerStart,
///   child: RawButton(onPressed: onPressed, builder: face),
/// )
/// ```
///
/// See also:
///
///  * [RawTapTargets], the minimum tap targets a design system declares.
///  * `DesignTapTargetCheck`, which holds a screen to them.
///
/// {@category Recipes}
/// {@category Accessibility}
class RawTapTargetPadding extends SingleChildRenderObjectWidget {
  /// Lays [child] out at least [minSize], placed by [alignment].
  const RawTapTargetPadding({
    super.key,
    this.minSize,
    this.alignment = AlignmentDirectional.center,
    required Widget super.child,
  });

  /// The least size; null: the size for what reaches the controls
  /// ([RawTapTargets.sizeOn]).
  final Size? minSize;

  /// Where the visible box stands in its target, which grows away from the
  /// edges this names; [AlignmentDirectional.center] by default.
  final AlignmentGeometry alignment;

  Size _floor(BuildContext context) =>
      minSize ?? RawTapTargets.of(context).sizeOn();

  @override
  RenderObject createRenderObject(BuildContext context) =>
      RenderTapTargetPadding(
        _floor(context),
        alignment: alignment,
        textDirection: Directionality.maybeOf(context),
        devicePixelRatio: _ratio(context),
      ).._merged = FaceScope.isIn(context);

  static double _ratio(BuildContext context) =>
      MediaQuery.maybeDevicePixelRatioOf(context) ??
      View.maybeOf(context)?.devicePixelRatio ??
      1;

  @override
  void updateRenderObject(
    BuildContext context,
    RenderTapTargetPadding renderObject,
  ) {
    renderObject
      ..minSize = _floor(context)
      ..alignment = alignment
      ..textDirection = Directionality.maybeOf(context)
      ..devicePixelRatio = _ratio(context)
      .._mergeInto(face: FaceScope.isIn(context));
    // Flutter keeps, for each semantics node, the place on the screen of the
    // nodes under it, and works it out again only for what was laid out
    // since. A target built again on a page a dialog covers can be read with
    // that place out of date, and `PipelineOwner.flushSemantics` throws a
    // null check (https://github.com/flutter/flutter/issues/195316). Laid out
    // again, the target has Flutter work out its control's place afresh. A
    // semantics update alone is not enough: it throws the same way in a
    // merged row. Only while a screen reader is on, and only the target: its
    // child keeps its layout.
    // TODO(wenkaifan0720): remove once the least Flutter ui_core takes has
    // https://github.com/flutter/flutter/pull/192724.
    if (renderObject.owner?.semanticsOwner != null) {
      renderObject.markNeedsLayout();
    }
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Size>('minSize', minSize, defaultValue: null))
      ..add(
        DiagnosticsProperty<AlignmentGeometry>(
          'alignment',
          alignment,
          defaultValue: AlignmentDirectional.center,
        ),
      );
  }
}

/// [RawTapTargetPadding]'s render object: its child laid out as given, itself at
/// least [minSize], the child placed by [alignment], a hit anywhere in it
/// sent to the child's centre.
///
/// {@category Accessibility}
class RenderTapTargetPadding extends RenderShiftedBox {
  /// The old name of [visibleRectOf].
  @Deprecated('Use visibleRectOf. This was renamed in ui_core 3.1.0.')
  static Rect faceRectOf(RenderBox box) => visibleRectOf(box);

  /// The visible box inside a laid-out [box], in its local coordinates.
  /// Follows single-child wrappers to their tap target, using layout
  /// offsets so an animated press transform does not move the indicator.
  /// A box without such a target is its own visible box.
  static Rect visibleRectOf(RenderBox box) {
    RenderObject node = box;
    var offset = Offset.zero;
    while (true) {
      RenderObject? next;
      var count = 0;
      node.visitChildren((child) {
        next = child;
        count++;
      });
      final child = next;
      if (count != 1 || child == null) return Offset.zero & box.size;
      final data = child.parentData;
      if (data is BoxParentData) offset += data.offset;
      if (node is RenderTapTargetPadding &&
          child is RenderBox &&
          child.hasSize) {
        return offset & child.size;
      }
      node = child;
    }
  }

  /// A target at least [minSize], [child] placed by [alignment] (resolved
  /// for [textDirection]) on whole pixels at [devicePixelRatio].
  RenderTapTargetPadding(
    Size minSize, {
    AlignmentGeometry alignment = AlignmentDirectional.center,
    TextDirection? textDirection,
    double devicePixelRatio = 1,
    RenderBox? child,
  }) : assert(minSize.isFinite, 'a tap target is finite: $minSize'),
       assert(devicePixelRatio > 0, 'a pixel ratio is positive'),
       _minSize = minSize,
       // Private fields set from named parameters, which initializing
       // formals cannot be.
       // ignore: prefer_initializing_formals
       _alignment = alignment,
       // As _alignment.
       // ignore: prefer_initializing_formals
       _textDirection = textDirection,
       _devicePixelRatio = devicePixelRatio,
       super(child);

  /// Device pixels to a logical one: the child stands on whole device
  /// pixels.
  double get devicePixelRatio => _devicePixelRatio;
  double _devicePixelRatio;
  set devicePixelRatio(double value) {
    assert(value > 0, 'a pixel ratio is positive');
    if (_devicePixelRatio == value) return;
    _devicePixelRatio = value;
    markNeedsLayout();
  }

  // Where a child [face] large stands in a target [size] large: placed by
  // the alignment, then onto whole device pixels toward the start edge (and
  // the top). A face flush with an edge stays flush.
  Offset _place(Size size, Size face) {
    final free = size - face as Offset;
    final raw = _resolved.alongOffset(free);
    final r = devicePixelRatio;
    double down(double v) => (v * r + 1e-6).floorToDouble() / r;
    double snap(double v, double room, {required bool fromEnd}) {
      if (v <= 0 || v >= room) return v;
      return fromEnd ? room - down(room - v) : down(v);
    }

    return Offset(
      snap(raw.dx, free.dx, fromEnd: textDirection == TextDirection.rtl),
      snap(raw.dy, free.dy, fromEnd: false),
    );
  }

  /// Where the child stands in the target.
  AlignmentGeometry get alignment => _alignment;
  AlignmentGeometry _alignment;
  set alignment(AlignmentGeometry value) {
    if (_alignment == value) return;
    _alignment = value;
    markNeedsLayout();
  }

  /// The direction [alignment] is resolved in; a directional alignment
  /// needs one.
  TextDirection? get textDirection => _textDirection;
  TextDirection? _textDirection;
  set textDirection(TextDirection? value) {
    if (_textDirection == value) return;
    _textDirection = value;
    markNeedsLayout();
  }

  Alignment get _resolved {
    final at = alignment;
    // Centred across, it reads the same either way.
    if (at is AlignmentDirectional && at.start == 0) return Alignment(0, at.y);
    assert(
      at is Alignment || textDirection != null,
      'a tap target aligned to its start or end needs a Directionality',
    );
    return at.resolve(textDirection);
  }

  /// The smallest size the target takes, however small its child.
  Size get minSize => _minSize;
  Size _minSize;
  set minSize(Size value) {
    assert(value.isFinite, 'a tap target is finite: $value');
    if (_minSize == value) return;
    _minSize = value;
    markNeedsLayout();
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      math.max(child?.getMinIntrinsicWidth(height) ?? 0, minSize.width);

  @override
  double computeMinIntrinsicHeight(double width) =>
      math.max(child?.getMinIntrinsicHeight(width) ?? 0, minSize.height);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      math.max(child?.getMaxIntrinsicWidth(height) ?? 0, minSize.width);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      math.max(child?.getMaxIntrinsicHeight(width) ?? 0, minSize.height);

  Size _sized(BoxConstraints constraints, Size face) => constraints.constrain(
    Size(
      math.max(face.width, minSize.width),
      math.max(face.height, minSize.height),
    ),
  );

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final child = this.child;
    if (child == null) return constraints.constrain(minSize);
    return _sized(constraints, child.getDryLayout(constraints));
  }

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) {
    final child = this.child;
    if (child == null) return null;
    final at = child.getDryBaseline(constraints, baseline);
    if (at == null) return null;
    final face = child.getDryLayout(constraints);
    return at + _place(_sized(constraints, face), face).dy;
  }

  /// Where its child, the visible box, stands in it as last laid out; null
  /// with no child, or before layout. A parent that lays out its targets by
  /// their visible boxes (`RawChipGroup`) reads it in its own layout. A
  /// subclass whose visible box is not its whole child overrides it.
  // ignore: deprecated_member_use_from_same_package, a subclass may still override the old name.
  Rect? get visibleRect => faceRect;

  /// The old name of [visibleRect]. A subclass that overrides it is still
  /// read, through [visibleRect].
  @Deprecated('Use visibleRect. This was renamed in ui_core 3.1.0.')
  Rect? get faceRect => _visibleRect;
  Rect? _visibleRect;

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      _visibleRect = null;
      size = constraints.constrain(minSize);
      return;
    }
    child.layout(constraints, parentUsesSize: true);
    size = _sized(constraints, child.size);
    final at = _place(size, child.size);
    (child.parentData! as BoxParentData).offset = at;
    _visibleRect = at & child.size;
  }

  // Whether it is in the visible box of a named button, which is the node.
  bool _merged = false;
  void _mergeInto({required bool face}) {
    if (_merged == face) return;
    _merged = face;
    markNeedsSemanticsUpdate();
  }

  // The control's one node spans the target, as a Material padded
  // control's does (its Semantics stands outside its padding): what the
  // child says merges into it.
  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    if (child == null || _merged) return;
    config
      ..isSemanticBoundary = true
      ..isMergingSemanticsOfDescendants = true;
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (super.hitTest(result, position: position)) return true;
    final child = this.child;
    if (child == null || !size.contains(position)) return false;
    final centre = child.size.center(Offset.zero);
    return result.addWithRawTransform(
      transform: MatrixUtils.forceToPoint(centre),
      position: centre,
      hitTest: (result, position) => child.hitTest(result, position: centre),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Size>('minSize', minSize))
      ..add(DiagnosticsProperty<AlignmentGeometry>('alignment', alignment))
      ..add(DoubleProperty('devicePixelRatio', devicePixelRatio))
      ..add(
        EnumProperty<TextDirection>(
          'textDirection',
          textDirection,
          defaultValue: null,
        ),
      );
  }
}

/// How compact a design system's controls stand, as Material's
/// `VisualDensity`: each step of [vertical] takes [heightStep] from a
/// control's height and each step of [horizontal] [paddingStep] from its
/// padding at either side; negative steps tighten, positive ones loosen, as
/// many as a design system or an app gives. A height or padding never goes
/// under the `least` its caller passes (0 unless it passes its own minimum).
///
/// Density tightens a control's visible box, never its tap target
/// ([RawTapTargets]): a compact visible box stands in the same target, with
/// more room round it.
///
/// ```dart
/// final height = RawDensity.compact.height(44); // 36
/// ```
///
/// See also:
///
///  * [RawTapTargets], the minimum tap targets density leaves alone.
///
/// {@category Accessibility}
@immutable
class RawDensity with Diagnosticable {
  /// Steps from the design system's own density: negative tighter, positive
  /// roomier.
  const RawDensity({
    this.horizontal = 0,
    this.vertical = 0,
    this.heightStep = 4,
    this.paddingStep = 2,
  }) : assert(heightStep >= 0 && paddingStep >= 0);

  /// No steps: the density the design system's controls are built at.
  static const RawDensity standard = RawDensity();

  /// One step in: a step off a control's height.
  static const RawDensity comfortable = RawDensity(
    horizontal: -1,
    vertical: -1,
  );

  /// Two steps in: two steps off a control's height and its padding.
  static const RawDensity compact = RawDensity(horizontal: -2, vertical: -2);

  /// The density [platform] expects, as Material's: [compact] on macOS,
  /// Windows and Linux, [standard] on Android, iOS and Fuchsia.
  static RawDensity defaultDensityForPlatform(TargetPlatform platform) =>
      switch (RawInput.forPlatform(platform)) {
        RawInput.touch => standard,
        RawInput.pointer => compact,
      };

  /// [defaultDensityForPlatform] for the running platform.
  static RawDensity get adaptivePlatformDensity =>
      defaultDensityForPlatform(defaultTargetPlatform);

  /// How many [paddingStep]s it adds to a control's padding at either side;
  /// negative takes them off.
  final double horizontal;

  /// How many [heightStep]s it adds to a control's height; negative takes
  /// them off.
  final double vertical;

  /// What a step of [vertical] adds to a control's height.
  final double heightStep;

  /// What a step of [horizontal] adds to a control's padding at either side.
  final double paddingStep;

  /// What it adds to a control's height.
  double get heightDelta => vertical * heightStep;

  /// What it adds to a control's padding at either side.
  double get paddingDelta => horizontal * paddingStep;

  /// [height] at this density, at least [least] (0 unless the caller
  /// passes its own minimum).
  double height(double height, {double least = 0}) =>
      math.max(least, height + heightDelta);

  /// [padding] at this density, its sides at least [least] (or as they
  /// were, when less; 0 unless the caller passes its own minimum; top and
  /// bottom at least half of it).
  EdgeInsets padding(EdgeInsets padding, {double least = 0}) {
    if (horizontal == 0 && vertical == 0) return padding;
    double across(double v) => math.max(math.min(least, v), v + paddingDelta);
    double down(double v) =>
        math.max(math.min(least / 2, v), v + heightDelta / 4);
    return EdgeInsets.fromLTRB(
      across(padding.left),
      down(padding.top),
      across(padding.right),
      down(padding.bottom),
    );
  }

  /// This with the given fields changed.
  RawDensity copyWith({
    double? horizontal,
    double? vertical,
    double? heightStep,
    double? paddingStep,
  }) => RawDensity(
    horizontal: horizontal ?? this.horizontal,
    vertical: vertical ?? this.vertical,
    heightStep: heightStep ?? this.heightStep,
    paddingStep: paddingStep ?? this.paddingStep,
  );

  /// Between [a] and [b].
  static RawDensity lerp(RawDensity a, RawDensity b, double t) {
    if (identical(a, b)) return a;
    double l(double x, double y) => x + (y - x) * t;
    return RawDensity(
      horizontal: l(a.horizontal, b.horizontal),
      vertical: l(a.vertical, b.vertical),
      heightStep: l(a.heightStep, b.heightStep),
      paddingStep: l(a.paddingStep, b.paddingStep),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is RawDensity &&
      other.horizontal == horizontal &&
      other.vertical == vertical &&
      other.heightStep == heightStep &&
      other.paddingStep == paddingStep;

  @override
  int get hashCode =>
      Object.hash(horizontal, vertical, heightStep, paddingStep);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('horizontal', horizontal, defaultValue: 0))
      ..add(DoubleProperty('vertical', vertical, defaultValue: 0))
      ..add(DoubleProperty('heightStep', heightStep, defaultValue: 4))
      ..add(DoubleProperty('paddingStep', paddingStep, defaultValue: 2));
  }
}

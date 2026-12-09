// A part's style: ui_core's RawStyle under the look's name.
import 'package:ui_core/ui_core.dart';

export 'package:ui_core/ui_core.dart' show RawStyle, RawStyleOf, RawStyleSlot;
export 'package:ui_core/ui_core.dart' show RawGlyph, RawGlyphs;
export 'package:ui_core/ui_core.dart'
    show RawThemeExtension, RawThemeExtensions;
// The shape vocabulary a theme's shapeScheme and a style's corners take, so a page needs only the look's import.
export 'package:ui_core/ui_core.dart'
    show
        RawBand,
        RawCorner,
        RawCornerScale,
        RawCornerStyle,
        RawCorners,
        RawShapeRanges,
        RawShapeScheme;

/// How one part looks, as Material's `ButtonStyle` is: every slot resolves for the part's states
/// ([WidgetState.disabled], [WidgetState.hovered], [WidgetState.focused], [WidgetState.pressed],
/// [WidgetState.selected], [WidgetState.error]).
///
/// A part reads each slot from its own `style:` first, then from its component theme on `NeumorphicThemeData`, then
/// from the look's own default. A slot that is null, or resolves to null for the states at hand, falls through to the
/// next.
///
/// | slot | what it sets |
/// |---|---|
/// | [fill] | the surface or plate |
/// | [foreground] | the text and icons on it |
/// | [edge] | the edge's colour, at the look's width: off the look's rule (relief is the only edge), as the fine outline is what high contrast draws, so keep it for a high-contrast edge of your own |
/// | [overlay] | a tint over the surface for the states you name; the look draws none (a pointer swells the surface, a press sinks it) |
/// | [side] | the whole edge, colour and width; it wins over [edge], and is off the look's rule as [edge] is |
/// | [shape] | the outline, drawn as given: Neumorphism's own borders carry the relief (a rounded border, each corner its own if wanted, a stadium, a circle) |
/// | [padding] | the space between the edge and what stands inside |
/// | [minimumSize] | the least the surface stands; the touch target stays at the minimum touch target on every platform |
/// | [textStyle] | the text's style, merged over the look's (its colour comes from [foreground]) |
/// | [iconSize] | an icon's size |
///
/// Each part's doc says which slots it reads. Its shape animates when a state changes it, as a Material 3 button's
/// does. It is ui_core's [RawStyle] under the look's name, so every look's parts take the same style, read the
/// same way; [RawStyle.layered] forwards a part's style and its theme to a part inside it.
///
/// ```dart
/// NeumorphicChip(
///   label: Text('Jazz'),
///   onPressed: () {},
///   style: NeumorphicStyle(
///     shape: WidgetStateProperty.resolveWith(
///       (states) => states.contains(WidgetState.pressed)
///           ? const NeumorphicStadiumBorder()
///           : const NeumorphicRoundedBorder(radius: 12),
///     ),
///     padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 20)),
///   ),
/// )
/// ```
typedef NeumorphicStyle = RawStyle;

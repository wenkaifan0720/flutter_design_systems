import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../icons.dart';
import '../../theme.dart';
import '../pressable/pressable.dart';
import '../../styled.dart';
import '../icon/icon.dart';
import '../../parts/words.dart';

/// An accordion header's size, Fluent's `size`: [small] 32 tall in
/// caption1 (44 on a phone), [medium] 44 in body1 (the default), [large]
/// 44 in body2, [extraLarge] 44 in subtitle1's 20/28 regular.
enum Fluent2AccordionSize {
  /// The small size.
  small,

  /// The medium size.
  medium,

  /// The large size.
  large,

  /// The extra-large size.
  extraLarge,
}

/// Which end of a header its chevron stands at, Fluent's
/// `expandIconPosition`: at the [start], pointing at its text and turning
/// down when open (the default), or at the [end], down when shut and up
/// when open.
enum Fluent2ExpandIconPosition {
  /// The chevron at the header's start.
  start,

  /// The chevron at the header's end.
  end,
}

/// One section of a [Fluent2Accordion]: its [value], the [title] its header
/// says (an [icon] before it), the [child] its panel shows while open, and
/// whether it can be opened ([enabled]).
///
/// ```dart
/// Fluent2AccordionItem(value: 'agenda', title: 'Agenda', icon: Fluent2Icon(Fluent2Icons.textBulletListLtr), child: Text('Roadmap review, then Q&A'))
/// ```
@immutable
class Fluent2AccordionItem {
  /// An accordion section for [value], headed [title].
  const Fluent2AccordionItem({
    this.titleWidget,
    required this.value,
    required this.title,
    required this.child,
    this.icon,
    this.enabled = true,
  });

  /// The value that names the section in the accordion's open set.
  final Object value;

  /// The header's words.
  final String title;

  /// [title] as a widget of the app's own, drawn in its place; [title]
  /// still names it (for a screen reader, search and type-ahead).
  final Widget? titleWidget;

  /// What the section shows while open.
  final Widget child;

  /// The glyph before [title]; null shows none.
  final Widget? icon;

  /// False draws the header disabled; it does not open or shut.
  final bool enabled;
}

/// Fluent 2's Accordion: [items] as sections that open and shut, each a
/// header (the chevron, the title, 10 in at the start and 12 at the end, 44
/// tall) over its panel 12 in from either side. One open at a time unless
/// [multiple]; the open one shuts again only when [collapsible]. Open
/// state is the caller's ([expanded], told through [onExpansionChanged]) or the
/// accordion's own from [initiallyExpanded]. Panels open with Fluent's collapse
/// motion (`durationNormal`), at once under Reduce Motion.
/// Read as headings (at [headingLevel]) that say whether they are expanded;
/// an open panel is a region named by its header. Each header is a Tab
/// stop; while one has the focus, Down and Up move to the next and the
/// previous header, round the ends, and Home and End to the first and the
/// last, as Fluent's accordion navigates.
///
/// ```dart
/// Fluent2Accordion(items: [Fluent2AccordionItem(value: 'agenda', title: 'Agenda', child: Text('Roadmap review')), Fluent2AccordionItem(value: 'notes', title: 'Notes', child: Text('Shared after the call'))], initiallyExpanded: const {'agenda'})
/// ```
class Fluent2Accordion extends StatefulWidget {
  /// An accordion of [items].
  const Fluent2Accordion({
    required this.items,
    this.multiple = false,
    this.collapsible = true,
    this.expanded,
    this.initiallyExpanded = const <Object>{},
    this.onExpansionChanged,
    this.size = Fluent2AccordionSize.medium,
    this.expandIconPosition = Fluent2ExpandIconPosition.start,
    this.headingLevel,
    this.style,
    super.key,
  }) : assert(
         headingLevel == null || (headingLevel >= 1 && headingLevel <= 6),
         'a heading level is 1 to 6',
       );

  /// The sections, in order.
  final List<Fluent2AccordionItem> items;

  /// Whether more than one section may stand open.
  final bool multiple;

  /// Whether the open section may be shut again (with none open after).
  final bool collapsible;

  /// The open sections' values when the caller keeps them; null keeps them
  /// here, starting from [initiallyExpanded].
  final Set<Object>? expanded;

  /// The sections open at first, by value.
  final Set<Object> initiallyExpanded;

  /// Told the section pressed and whether it is now open.
  final void Function(Object value, bool open)? onExpansionChanged;

  /// Fluent's `size`: the headers' height and type.
  final Fluent2AccordionSize size;

  /// Fluent's `expandIconPosition`: the chevron at the start or the end.
  final Fluent2ExpandIconPosition expandIconPosition;

  /// Each header's level as a heading to a screen reader, 1 to 6, where the
  /// page's outline places it (Fluent's `AccordionHeader` `as="h3"`: 3).
  /// Null: a heading with no level.
  final int? headingLevel;

  /// How it looks over its component theme
  /// ([Fluent2ComponentThemes.accordion]): a plate, border, outline, padding and
  /// least size round the whole part, and the text colour of the text and icons it
  /// leaves unstyled ([Fluent2Styled]).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize` and `tapTargetSize`.
  final Fluent2Style? style;

  @override
  State<Fluent2Accordion> createState() => _Fluent2AccordionState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(IterableProperty<Fluent2AccordionItem>('items', items))
      ..add(FlagProperty('multiple', value: multiple, ifTrue: 'multiple'))
      ..add(
        FlagProperty(
          'collapsible',
          value: collapsible,
          ifFalse: 'collapsible: false',
        ),
      )
      ..add(IterableProperty<Object>('expanded', expanded, defaultValue: null))
      ..add(
        IterableProperty<Object>(
          'initiallyExpanded',
          initiallyExpanded,
          defaultValue: const <Object>{},
        ),
      )
      ..add(
        ObjectFlagProperty<void Function(Object value, bool open)?>.has(
          'onExpansionChanged',
          onExpansionChanged,
        ),
      )
      ..add(
        EnumProperty<Fluent2AccordionSize>(
          'size',
          size,
          defaultValue: Fluent2AccordionSize.medium,
        ),
      )
      ..add(
        EnumProperty<Fluent2ExpandIconPosition>(
          'expandIconPosition',
          expandIconPosition,
          defaultValue: Fluent2ExpandIconPosition.start,
        ),
      )
      ..add(IntProperty('headingLevel', headingLevel, defaultValue: null));
  }
}

class _Fluent2AccordionState extends State<Fluent2Accordion> {
  late Set<Object> _open = {...widget.initiallyExpanded};

  Set<Object> get _current => widget.expanded ?? _open;

  // The accordion's next open set: the section whose state turned is told.
  void _changed(Set<Object> next) {
    final before = _current;
    final opened = next.difference(before);
    final shut = before.difference(next);
    if (widget.expanded == null) setState(() => _open = {...next});
    final told = widget.onExpansionChanged;
    if (told == null) return;
    if (opened.isNotEmpty) {
      told(opened.first, true);
    } else if (shut.isNotEmpty) {
      told(shut.first, false);
    }
  }

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [widget.style, context.fluent2Theme.components.accordion],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) => RawAccordion<Object>(
    expanded: _current,
    onExpansionChanged: _changed,
    multiple: widget.multiple,
    collapsible: widget.collapsible,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final item in widget.items)
          _Section(
            item: item,
            size: widget.size,
            position: widget.expandIconPosition,
            headingLevel: widget.headingLevel,
          ),
      ],
    ),
  );
}

class _Section extends StatelessWidget {
  const _Section({
    required this.item,
    required this.size,
    required this.position,
    required this.headingLevel,
  });

  final Fluent2AccordionItem item;
  final Fluent2AccordionSize size;
  final Fluent2ExpandIconPosition position;
  final int? headingLevel;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final motion = Fluent2Motion.on(context)
        ? RawMotion.timed(
            duration: t.motion.normal,
            curve: t.motion.decelerateMid,
          )
        : RawMotion.none;
    return RawDisclosure(
      value: item.value,
      enabled: item.enabled,
      heading: true,
      headingLevel: headingLevel,
      regionLabel: item.title,
      motion: motion,
      headerBuilder: (context, details) =>
          _header(context, details.isExpanded, details.toggle),
      bodyBuilder: (context, details) => ClipRect(
        child: AnimatedBuilder(
          animation: details.animation,
          builder: (context, panel) => Align(
            alignment: AlignmentDirectional.topStart,
            heightFactor: details.animation.value.clamp(0.0, 1.0),
            child: panel,
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: t.spacing.m),
            child: DefaultTextStyle.merge(
              style: t.body1.c(t.textPrimary),
              child: item.child,
            ),
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context, bool open, VoidCallback? onTap) {
    final t = context.fluent2Theme;
    final atEnd = position == Fluent2ExpandIconPosition.end;
    // Fluent's header: at least 44 tall, a small one 32, under a finger too
    // (the floor where an app raises it past them).
    final height = Fluent2Layout.controlExtent(
      context,
      size == Fluent2AccordionSize.small ? 32 : 44,
    );
    final type = switch (size) {
      Fluent2AccordionSize.small => t.caption1,
      Fluent2AccordionSize.medium => t.body1,
      Fluent2AccordionSize.large => t.body2,
      Fluent2AccordionSize.extraLarge => t.subtitle1.regular,
    };
    // Fluent turns ChevronRight: at the start 0 shut and 90 open; at the
    // end 90 shut and -90 open. Right to left the glyph is mirrored (it
    // points the reading way), so it turns the other way to point down and
    // up as it does left to right.
    final way = Directionality.of(context) == TextDirection.rtl ? -1 : 1;
    final turns = way * (atEnd ? (open ? -0.25 : 0.25) : (open ? 0.25 : 0.0));
    final duration = Fluent2Motion.on(context)
        ? t.motion.normal
        : Duration.zero;
    return Fluent2Pressable(
      onPressed: onTap,
      semanticLabel: item.title,
      builder: (context, states) {
        final press = states.press;
        final ink = press == Fluent2Press.disabled
            ? t.textDisabled
            : t.textPrimary;
        final chevron = AnimatedRotation(
          turns: turns,
          duration: duration,
          curve: t.motion.easyEaseMax,
          child: Icon(
            Fluent2Icons.chevronRight,
            size: Fluent2IconSize.i20,
            color: ink,
          ),
        );
        return Container(
          constraints: BoxConstraints(minHeight: height),
          padding: EdgeInsetsDirectional.only(
            start: atEnd && item.icon == null ? t.spacing.m : t.spacing.mNudge,
            end: atEnd ? t.spacing.mNudge : t.spacing.m,
          ),
          decoration: BoxDecoration(
            color: t.colors.transparentBackground,
            borderRadius: BorderRadius.circular(t.radiusMedium),
          ),
          child: Row(
            children: [
              if (!atEnd)
                Padding(
                  padding: EdgeInsetsDirectional.only(end: t.spacing.s),
                  child: chevron,
                ),
              if (item.icon != null)
                Padding(
                  padding: EdgeInsetsDirectional.only(end: t.spacing.s),
                  child: fluent2IconSlot(
                    item.icon!,
                    size: Fluent2IconSize.i20,
                    color: ink,
                  ),
                ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: t.spacing.xs),
                  child: fluent2Text(
                    item.titleWidget ?? Text(item.title),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: type.c(ink),
                  ),
                ),
              ),
              if (atEnd)
                Padding(
                  padding: EdgeInsetsDirectional.only(start: t.spacing.s),
                  child: chevron,
                ),
            ],
          ),
        );
      },
    );
  }
}

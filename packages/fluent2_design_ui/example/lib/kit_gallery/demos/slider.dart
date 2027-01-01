/// Fluent 2's range and score controls by its spec: the slider (both
/// sizes, stepped, with its value, disabled), the ruler and the dial
/// pickers drawn from it, the spin button (outline
/// and filled, at a bound, formatted, disabled), the rating (the three
/// colours, the sizes, halves, disabled) and the rating display (with
/// its value and count, compact), each live.
library;

import 'package:fluent2_design_ui/fluent2_design_ui.dart';

import '../kit.dart';

class _Live<T> extends StatefulWidget {
  const _Live(this.initial, this.builder);

  final T initial;
  final Widget Function(T value, ValueChanged<T> set) builder;

  @override
  State<_Live<T>> createState() => _LiveState<T>();
}

class _LiveState<T> extends State<_Live<T>> {
  late T _value = widget.initial;

  @override
  Widget build(BuildContext context) =>
      widget.builder(_value, (v) => setState(() => _value = v));
}

Widget kitSliderDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Slider, spin button, rating',
  sections: [
    kitSection('Slider', children: [kitSpecimenSlider()]),
    kitSection(
      'Slider, small and stepped',
      children: [kitSpecimenSliderStepped()],
    ),
    kitSection(
      'Slider, upright',
      children: [
        SizedBox(
          height: 140,
          child: _Live<double>(
            60,
            (v, set) => Fluent2Slider(
              semanticLabel: 'Bass',
              axis: Axis.vertical,
              value: v,
              onChanged: set,
            ),
          ),
        ),
      ],
    ),
    kitSection(
      'Slider, disabled',
      children: [
        const Fluent2Slider(
          semanticLabel: 'Meeting volume',
          value: 40,
          onChanged: null,
        ),
      ],
    ),
    kitSection('Ruler picker', children: [kitSpecimenRuler()]),
    kitSection('Dial picker', children: [kitSpecimenDial()]),
    kitSection('Spin button', children: [kitSpecimenSpinButton()]),
    kitSection(
      'Spin button, at its bounds',
      children: [kitSpecimenSpinBounds()],
    ),
    kitSection('Rating', children: [kitSpecimenRating()]),
    kitSection('Rating, colours', children: [kitSpecimenRatingColors()]),
    kitSection(
      'Rating, sizes and halves',
      children: [
        for (final size in Fluent2RatingSize.values)
          _Live<double>(
            3.5,
            (v, set) => Fluent2Rating(
              semanticLabel: 'Rate the ${kitSay(size)} sample',
              value: v,
              allowHalf: true,
              size: size,
              color: Fluent2RatingColor.brand,
              onChanged: set,
            ),
          ),
        const Fluent2Rating(
          semanticLabel: 'Rating, disabled',
          value: 2,
          onChanged: null,
        ),
      ],
    ),
    kitSection('Rating display', children: [kitSpecimenRatingDisplay()]),
    kitSection(
      'Rating display, compact',
      children: [kitSpecimenRatingCompact()],
    ),
  ],
);

Widget kitSpecimenSlider() => Column(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: [
    _Live<double>(
      60,
      (v, set) =>
          Fluent2Slider(semanticLabel: 'Volume', value: v, onChanged: set),
    ),
    _Live<double>(
      30,
      (v, set) => Fluent2Slider(
        semanticLabel: 'Keep deleted files',
        value: v,
        min: 0,
        max: 90,
        valueLabel: (v) => '${v.round()} days',
        onChanged: set,
      ),
    ),
  ],
);

Widget kitSpecimenSliderStepped() => Column(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: [
    _Live<double>(
      2,
      (v, set) => Fluent2Slider(
        semanticLabel: 'Reminder, hours before',
        value: v,
        min: 0,
        max: 8,
        step: 1,
        valueLabel: (v) => '${v.round()} h',
        onChanged: set,
      ),
    ),
    _Live<double>(
      40,
      (v, set) => Fluent2Slider(
        semanticLabel: 'Thumbnail size',
        value: v,
        size: Fluent2SliderSize.small,
        onChanged: set,
      ),
    ),
  ],
);

Widget kitSpecimenRuler() => _Live<double>(
  68,
  (v, set) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 400),
    child: Fluent2RulerPicker(
      value: v,
      min: 30,
      max: 200,
      semanticLabel: 'Weight',
      format: (kg, words) => '${words.formatDecimal(kg)} kg',
      onChanged: set,
    ),
  ),
);

Widget kitSpecimenDial() => _Live<double>(
  21,
  (v, set) => Fluent2DialPicker(
    value: v,
    min: 10,
    max: 30,
    step: 0.5,
    label: 'Living room',
    format: (degrees, words) => '${words.formatDecimal(degrees)} °C',
    onChanged: set,
  ),
);

Widget kitSpecimenSpinButton() => kitRow([
  _Live<num>(
    6,
    (v, set) => Fluent2SpinButton(
      semanticLabel: 'Seats',
      value: v,
      min: 1,
      max: 50,
      onChanged: set,
    ),
  ),
  _Live<num>(
    30,
    (v, set) => Fluent2SpinButton(
      semanticLabel: 'Meeting length',
      value: v,
      min: 15,
      max: 240,
      step: 15,
      format: (n) => '$n min',
      appearance: Fluent2InputAppearance.filledDarker,
      onChanged: set,
    ),
  ),
  _Live<num>(
    2,
    (v, set) => Fluent2SpinButton(
      semanticLabel: 'Copies',
      value: v,
      min: 1,
      size: Fluent2InputSize.small,
      onChanged: set,
    ),
  ),
  _Live<num?>(
    null,
    (v, set) => Fluent2SpinButton(
      semanticLabel: 'Most guests',
      hintText: 'No limit',
      value: v,
      min: 1,
      onChanged: set,
      onClear: () => set(null),
    ),
  ),
]);

Widget kitSpecimenSpinBounds() => kitRow([
  Fluent2SpinButton(
    semanticLabel: 'Seats, at the least',
    value: 1,
    min: 1,
    max: 50,
    onChanged: (_) {},
  ),
  Fluent2SpinButton(
    semanticLabel: 'Seats, at the most',
    value: 50,
    min: 1,
    max: 50,
    onChanged: (_) {},
  ),
  const Fluent2SpinButton(
    semanticLabel: 'Seats, disabled',
    value: 6,
    onChanged: null,
  ),
]);

Widget kitSpecimenRating() => _Live<double>(
  3,
  (v, set) => Fluent2Rating(
    semanticLabel: 'Rate this meeting',
    value: v,
    onChanged: set,
  ),
);

Widget kitSpecimenRatingColors() => Column(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    for (final color in Fluent2RatingColor.values)
      _Live<double>(
        4,
        (v, set) => Fluent2Rating(
          semanticLabel: 'Rate the ${kitSay(color)} sample',
          value: v,
          color: color,
          size: Fluent2RatingSize.large,
          onChanged: set,
        ),
      ),
  ],
);

Widget kitSpecimenRatingDisplay() => const Column(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.start,
  spacing: Fluent2Spacing.s,
  children: [
    Fluent2RatingDisplay(value: 4.5, count: 1160),
    Fluent2RatingDisplay(
      value: 4,
      count: 38,
      color: Fluent2RatingColor.marigold,
      size: Fluent2RatingSize.large,
    ),
    Fluent2RatingDisplay(
      value: 3.5,
      color: Fluent2RatingColor.brand,
      size: Fluent2RatingSize.extraLarge,
    ),
  ],
);

Widget kitSpecimenRatingCompact() => const Column(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.start,
  spacing: Fluent2Spacing.s,
  children: [
    Fluent2RatingDisplay(value: 4.7, count: 212, compact: true),
    Fluent2RatingDisplay(
      value: 4.2,
      count: 1160,
      compact: true,
      color: Fluent2RatingColor.marigold,
      size: Fluent2RatingSize.large,
    ),
  ],
);

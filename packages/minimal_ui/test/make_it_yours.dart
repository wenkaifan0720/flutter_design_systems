// The README's two "Make it yours" examples, word for word: the theme's
// (brand) and one part's (saveButton). make_it_yours_test holds the README
// to them and builds them.
import 'package:minimal_ui/minimal_ui.dart';

MinimalThemeData brand(MinimalThemeData theme) => theme.copyWith(
  shapeScheme: const MinimalShapes(radius: 10).scheme,
  density: MinimalDensity.comfortable,
  hairline: .5,
  cardTreatment: MinimalCardTreatment.flat,
  dividers: const MinimalDividers.rules(
    indent: EdgeInsetsDirectional.only(start: 52),
  ),
  components: theme.components.copyWith(
    primaryButton: const MinimalStyle(
      fixedSize: WidgetStatePropertyAll(Size.fromHeight(40)),
    ),
    checkbox: const MinimalStyle(
      fixedSize: WidgetStatePropertyAll(Size.square(20)),
    ),
  ),
);

Widget saveButton(VoidCallback onSave) => MinimalButton(
  onPressed: onSave,
  style: MinimalStyle(
    backgroundColor: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.pressed)
          ? const Color(0xFF0B5F59)
          : const Color(0xFF0F766E),
    ),
    borderRadius: const WidgetStatePropertyAll(
      BorderRadius.all(Radius.circular(20)),
    ),
    padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 20)),
  ),
  child: const Text('Save'),
);

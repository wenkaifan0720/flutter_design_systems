import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:ui_core/ui_core.dart';

/// A preset: a name, a line on what it is, and its theme in light and dark mode.
/// Its main colour is its own unless an app gives one.
class AntPreset {
  const AntPreset({
    required this.id,
    required this.name,
    required this.description,
    required this.theme,
  });

  final String id;
  final String name;
  final String description;
  final AntThemeData Function(
    Brightness brightness, {
    Color? primary,
    AntDensity density,
  })
  theme;
}

/// Ant Design's presets beside its own look. Copy one into an app.
const antPresets = <AntPreset>[
  AntPreset(
    id: 'picture_book',
    name: 'Picture book',
    description:
        'After Ant Design’s Illustration theme: everything drawn with one thick '
        'pen, on cream paper by day and in chalk by night, and cut out with a '
        'hard shadow.',
    theme: pictureBook,
  ),
];

/// Picture book: after Ant Design's Illustration theme. Cards, buttons and
/// fields are drawn with one pen of 3, round at the corners, and lie on the page
/// as cut paper does, with a hard shadow. Green for the main action, with dark
/// words, on cream and pink paper; by night the pen is chalk on a blue page.
/// Words in Nunito.
AntThemeData pictureBook(
  Brightness brightness, {
  Color? primary,
  AntDensity density = AntDensity.standard,
}) {
  final night = brightness == Brightness.dark;
  const nunito = RawTypeface(family: 'Nunito', capHeight: 0.705);
  const ink = Color(0xFF2C2C2C), chalk = Color(0xFFFFF1D6);
  final pen = night ? chalk : ink;
  final green = primary ?? const Color(0xFF52C41A);
  final base = (night ? AntThemeData.dark : AntThemeData.light)(
    primary: green,
    typeface: nunito,
    fontSize: 15,
    borderRadius: 12,
    controlHeight: 38,
    density: density,
  );

  AntTokens drawn(AntTokens tokens, {required bool phone}) {
    final colors = tokens.colors.copyWith(
      primary: AntTone.from(
        green,
        dark: night,
        container: Color(night ? 0xFF262247 : 0xFFFFFFFF),
      ).copyWith(base: green, bg: night ? null : const Color(0xFFC9F0AC)),
      onSolid: ink,
      text: night ? const Color(0xFFFFF7E8) : ink,
      textSecondary: Color(night ? 0xFFCFC6DC : 0xFF5F5852),
      textTertiary: Color(night ? 0xFFA79EBB : 0xFF7A726A),
      textQuaternary: Color(night ? 0xFF7A7196 : 0xFFA79E94),
      layout: Color(night ? 0xFF17142E : 0xFFFFF4E0),
      container: Color(night ? 0xFF262247 : 0xFFFFFFFF),
      elevated: Color(night ? 0xFF2E2955 : 0xFFFFFFFF),
      sider: Color(night ? 0xFF1E1A3A : 0xFFFFE3EE),
      // By night a filled piece (a lit row, a label not chosen, a tour's
      // dots) is a lighter blue: a phone's own would be holes in the page.
      fill: night ? const Color(0xFF5A5388) : null,
      fillSecondary: night ? const Color(0xFF464073) : null,
      fillTertiary: night ? const Color(0xFF3B3566) : null,
      fillQuaternary: night ? const Color(0xFF332E5C) : null,
      border: pen,
      borderSecondary: Color(night ? 0xFF554E80 : 0xFFE7D9C4),
      split: Color(night ? 0xFF554E80 : 0xFFE7D9C4),
    );
    return tokens.copyWith(
      colors: colors,
      textTheme: phone
          ? AntTextTheme.mobile(colors, fontSize: 15, typeface: nunito)
          : AntTextTheme.desktop(
              colors,
              fontSize: 15,
              density: density,
              typeface: nunito,
            ),
    );
  }

  // The pen, and what is cut out: a hard shadow in the pen's colour.
  final line = WidgetStatePropertyAll(BorderSide(color: pen, width: 3));
  WidgetStateProperty<List<BoxShadow>> cut(double far) =>
      WidgetStatePropertyAll([
        BoxShadow(
          color: night ? const Color(0xFF7F6FC4) : ink,
          offset: Offset(far, far),
        ),
      ]);
  final flat = AntStyle(side: line);
  // On a phone too a field has room between the pen and its words.
  final field = AntStyle(
    backgroundColor: WidgetStatePropertyAll(
      Color(night ? 0xFF262247 : 0xFFFFFFFF),
    ),
    side: line,
    padding: const WidgetStatePropertyAll(
      EdgeInsets.symmetric(horizontal: 12, vertical: 7),
    ),
  );
  const pink = WidgetStatePropertyAll(Color(0xFFFFE3EE));
  final sheet = AntStyle(side: line, shadows: cut(4));
  return base.copyWith(
    desktop: drawn(base.desktop, phone: false),
    mobile: drawn(base.mobile, phone: true),
    buttonStyle: AntStyle(
      side: line,
      shadows: cut(3),
      textStyle: const WidgetStatePropertyAll(
        TextStyle(fontWeight: FontWeight.w800),
      ),
    ),
    cardStyle: sheet,
    listStyle: sheet,
    tableStyle: sheet,
    collapseStyle: sheet,
    modalStyle: sheet,
    popupStyle: sheet,
    dropdownStyle: sheet,
    popoverStyle: sheet,
    messageStyle: sheet,
    alertStyle: flat,
    inputStyle: field,
    selectStyle: field,
    checkboxStyle: flat,
    radioStyle: flat,
    switchStyle: flat,
    segmentedStyle: flat,
    tagStyle: flat,
    avatarStyle: flat,
    chatBubbleStyle: flat,
    senderStyle: sheet,
    boardStyle: flat,
    // By day the side bar is a light one: AntSider and AntMenu take dark: false.
    siderStyle: night ? null : const AntStyle(backgroundColor: pink),
    menuStyle: night
        ? null
        : const AntStyle(
            backgroundColor: pink,
            foregroundColor: WidgetStatePropertyAll(ink),
          ),
  );
}

/// The list of countries of a phone field. Not exported.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/phone.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../theme/metrics.dart';
import 'common.dart';
import 'dropdown.dart';
import 'field.dart';
import 'input.dart';
import 'options.dart';

/// A search field over the [countries], each with its code, its name and what
/// its numbers begin with: a list as that of a select, or as a list of checks on
/// a phone.
class AntCountryList extends StatelessWidget {
  /// The list, with the country [value] selected.
  const AntCountryList({
    super.key,
    required this.countries,
    required this.topCount,
    required this.value,
    required this.onSelected,
    required this.maxHeight,
    required this.keepsHeight,
  });

  /// The countries, in order.
  final List<RawPhoneCountry> countries;

  /// How many of them come first, above a line; 0 for no line.
  final int topCount;

  /// The selected one.
  final RawPhoneCountry value;

  /// Called with the selected country.
  final ValueChanged<RawPhoneCountry> onSelected;

  /// The greatest height, with the search field.
  final double maxHeight;

  /// Whether it stays as high as it was with fewer results, so that the search
  /// field stays where it is when the top would move.
  final bool keepsHeight;

  @override
  Widget build(BuildContext context) {
    final part = AntPart(context, const [], const {});
    final phone = part.isMobile;
    final c = part.colors;
    final list = RawCountryList(
      countries: countries,
      topCount: topCount,
      value: value,
      onSelected: onSelected,
      focusedByKeysOnly: true,
      maxHeight: maxHeight,
      keepsHeight: keepsHeight,
      listPadding: phone ? EdgeInsets.zero : const EdgeInsets.all(4),
      layoutBuilder: (context, field, rows) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.all(phone ? 12 : part.metrics.xs),
            child: field,
          ),
          AntHairline(color: phone ? c.border : c.split),
          Flexible(child: rows),
        ],
      ),
      fieldBuilder: (context, field) => phone
          ? AntSearch(
              hintText: RawWidgetsLocalizations.of(context).searchFieldLabel,
              controller: field.controller,
              focusNode: field.focusNode,
              onSubmitted: (_) => field.submit(),
            )
          : _Search(field),
      dividerBuilder: (context) => phone
          ? Container(
              height: 8,
              decoration: BoxDecoration(
                color: c.layout,
                border: Border(bottom: BorderSide(color: c.border)),
              ),
            )
          : const AntMenuLine(),
      emptyBuilder: (context) => Padding(
        padding: EdgeInsets.all(phone ? 12 : 4),
        child: antOptionsNone(context),
      ),
      rowBuilder: (context, country, states) => phone
          ? _phoneRow(context, country, states)
          : _row(context, country, states),
    );
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: list,
    );
  }

  Widget _row(
    BuildContext context,
    RawPhoneCountry country,
    Set<WidgetState> states,
  ) {
    final part = AntPart(context, const [], states);
    final quiet = part.type.base.copyWith(color: part.colors.textTertiary);
    return AntRow(
      leading: RawCountryCode(country, style: quiet),
      icons: true,
      label: Text(country.name),
      trailing: RawCallingCode(country, style: quiet),
      chosen: country.code == value.code,
      strongWhenChosen: true,
      states: antOptionStates(states),
    );
  }

  Widget _phoneRow(
    BuildContext context,
    RawPhoneCountry country,
    Set<WidgetState> states,
  ) {
    final part = AntPart(context, const [], states);
    final quiet = part.type.large.copyWith(color: part.colors.textTertiary);
    return antCheckRow(
      part,
      // Large text needs its room for the name.
      leading: MediaQuery.textScalerOf(context).scale(1) > 1.5
          ? null
          : RawCountryCode(country, style: quiet),
      label: country.name,
      trailing: RawCallingCode(country, style: quiet),
      isChosen: country.code == value.code,
      // The checks end on one line.
      keepsCheck: true,
      line: Border(bottom: BorderSide(color: part.colors.border)),
    );
  }
}

// The search field over a list on a desktop, as over the filters of a table.
class _Search extends StatelessWidget {
  const _Search(this.field);

  final RawComboboxField field;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context).searchFieldLabel;
    final style = antEntryStyle(AntPart(context, const [], const {}));
    // A frame of its own: an error is the phone number's.
    return RawInputDecorator(
      labelText: words,
      focusNode: field.focusNode,
      builder: (context, parts) => parts.control,
      child: RawTextField(
        controller: field.controller,
        focusNode: field.focusNode,
        hintText: words,
        // Enter in onEditingComplete, so that the field keeps the focus.
        onEditingComplete: field.submit,
        style: style,
        cursorColor: style.color!,
        cursorWidth: 1,
        builder: (context, details) => AntEntryBox(
          details: details,
          layers: const [],
          size: AntSize.middle,
          variant: AntFieldVariant.outlined,
          hintText: words,
          prefix: const AntIcon(AntIcons.searchOutlined),
        ),
      ),
    );
  }
}

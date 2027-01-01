/// The names of countries and currencies in all languages of
/// `RawWidgetsLocalizations`. ui_core itself has them in English alone, to keep
/// apps small that need no other.
///
/// ```dart
/// WidgetsApp(
///   color: const Color(0xFF000000),
///   localizationsDelegates: const [
///     ...RawWidgetsLocalizations.delegates,
///     RawCountryNamesDelegate(),
///     RawCurrencyNamesDelegate(),
///   ],
///   supportedLocales: RawWidgetsLocalizations.supportedLocales,
///   builder: (context, child) => const Placeholder(),
/// )
/// ```
library;

export 'src/names.dart' show RawCountryNames, RawCurrencyNames;
export 'src/names_delegates.dart';

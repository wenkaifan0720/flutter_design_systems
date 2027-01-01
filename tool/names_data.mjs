// Writes the names of countries and currencies in the languages of ui_core, each list in the language's alphabetical order, from Unicode
// CLDR: packages/ui_core/lib/src/internal/names_english.dart and names_data.dart.
//
//   node tool/names_data.mjs <folder>
//
// <folder> holds, from https://github.com/unicode-org/cldr-json at a release's tag, for each language <language>.territories.json of
// cldr-localenames-full/main and <language>.currencies.json of cldr-numbers-full/main. Run tool/phone_data.py and tool/money_data.py first:
// the codes are theirs.
import { readFileSync, writeFileSync } from 'node:fs';

const RELEASE = '49.1';
const folder = process.argv[2];
const inside = new URL('../packages/ui_core/lib/src/internal/', import.meta.url);
const source = (name) => readFileSync(new URL(name, inside), 'utf8');
const names = (text, line) => [...text.matchAll(line)].map((match) => match[1]);

const languages = names(source('localizations_data.dart'), /^ {2}'(\w+)': RawLocaleData\(/gm).filter((l) => !l.startsWith('en'));
const countries = names(source('phone_data.dart'), /^ {2}'(\w+)': r'''/gm);
const currencies = names(source('money_data.dart').split('moneyCurrencies')[1], /^ {2}'([A-Z]{3})',/gm);
// People say these, not the longer names.
const short = ['HK', 'MO', 'PS'];

function read(language, kind) {
  const name = language === 'zh_TW' ? 'zh-Hant' : language;
  const data = JSON.parse(readFileSync(`${folder}/${name}.${kind}.json`, 'utf8')).main[name];
  return { order: new Intl.Collator(name.replace('_', '-')), data };
}

function list(codes, order, nameOf) {
  const all = codes.map((code) => [code, nameOf(code)]).sort((a, b) => order.compare(a[1], b[1]));
  const wrong = all.filter(([, name]) => !name || /['\\$\n]{2}|[\\$]/.test(name));
  if (wrong.length) throw new Error(`no name: ${wrong}`);
  return `'''\n${all.map((pair) => pair.join(' ')).join('\n')}'''`;
}

function countriesIn(language) {
  const { order, data } = read(language, 'territories');
  const all = data.localeDisplayNames.territories;
  return list(countries, order, (code) => (short.includes(code) && all[`${code}-alt-short`]) || all[code]);
}

function currenciesIn(language) {
  const { order, data } = read(language, 'currencies');
  return list(currencies, order, (code) => data.numbers.currencies[code]?.displayName);
}

const head = `// The names of countries and currencies`;
const from = `From Unicode CLDR ${RELEASE} (Unicode-3.0,
// see THIRD_PARTY_NOTICES), by tool/names_data.mjs. Don't edit it by hand.
`;
const homes = languages.map((l) => `  '${l}': '${new Intl.Locale(l.replace('_', '-')).maximize().region}',`).join('\n');

writeFileSync(
  new URL('names_english.dart', inside),
  `${head} in English, in alphabetical order.
// ${from}
/// The countries: a code and its name on each line.
const String countriesInEnglish = ${countriesIn('en')};

/// The currencies, as [countriesInEnglish].
const String currenciesInEnglish = ${currenciesIn('en')};

/// The country in which most people speak a language.
const Map<String, String> countryOfLanguage = {
${homes}
};
`,
);
writeFileSync(
  new URL('names_data.dart', inside),
  `${head} in each language, in its alphabetical
// order. ${from}
/// By language, a code and its name on each line.
const Map<String, String> countriesByLanguage = {
${languages.map((l) => `  '${l}': ${countriesIn(l)},`).join('\n')}
};

/// As [countriesByLanguage].
const Map<String, String> currenciesByLanguage = {
${languages.map((l) => `  '${l}': ${currenciesIn(l)},`).join('\n')}
};
`,
);

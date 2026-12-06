import 'package:intl/intl.dart';

/// Isolates LTR segments (such as English words, phonetics, or URLs) inside RTL Arabic sentences
/// using Unicode Directional Isolate markers (LRI U+2066 ... PDI U+2069) as specified in Section 3.
String ltr(String s) => '\u2066$s\u2069';

/// Isolates RTL Arabic segments inside LTR English sentences if needed (RLI U+2067 ... PDI U+2069).
String rtl(String s) => '\u2067$s\u2069';

/// Normalizes an English lookup token: lowercase and strip leading/trailing punctuation.
String normalizeLookupWord(String raw) {
  return raw
      .trim()
      .toLowerCase()
      .replaceAll(RegExp(r'^[^a-z0-9]+|[^a-z0-9]+$'), '');
}

/// Locale-aware number formatting via intl.
String formatNumber(num value, String localeCode) {
  return NumberFormat.decimalPattern(localeCode).format(value);
}

/// Locale-aware date formatting via intl.
String formatDate(DateTime date, String localeCode) {
  return DateFormat.yMMMMd(localeCode).format(date);
}

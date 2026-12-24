import '../settings/app_settings.dart';
import 'ar.dart';

/// The Arabic version of [text] when the app is in Arabic, or [text] itself.
///
/// Text that is not in the list, such as something a person typed, is
/// returned as it is.
///
/// One English word can need two Arabic ones. A note after `@@` tells them
/// apart and is never shown: `Home` is the first page, `Home@@place` is where
/// someone lives.
String tr(String text) {
  final note = text.indexOf('@@');
  final english = note < 0 ? text : text.substring(0, note);
  if (!AppSettings.instance.isArabic) return english;
  return arabicText[text] ?? arabicText[english] ?? english;
}

/// Translates a sentence with gaps: `trf('Edit {0}', ['Mona'])`.
String trf(String pattern, List<Object> values) {
  var result = tr(pattern);
  for (var i = 0; i < values.length; i++) {
    result = result.replaceAll('{$i}', tr('${values[i]}'));
  }
  return result;
}

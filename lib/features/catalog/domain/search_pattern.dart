/// An `ilike` pattern that finds [text] anywhere, with every character in it
/// taken literally.
String containsPattern(String text) {
  final literal = text
      .replaceAllMapped(RegExp(r'[\\%_]'), (match) => '\\${match[0]}')
      // PostgREST turns every * into %, and has no way to escape it. The
      // closest is _, which stands for any single character.
      .replaceAll('*', '_');
  return '%$literal%';
}

/// Quotes [value] for use inside `or(...)`, where a comma or a bracket would
/// otherwise end the condition.
String quoteForOr(String value) {
  final escaped = value.replaceAllMapped(
    RegExp(r'[\\"]'),
    (match) => '\\${match[0]}',
  );
  return '"$escaped"';
}

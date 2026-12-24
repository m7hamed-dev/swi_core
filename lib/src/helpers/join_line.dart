/// [parts] as one line, a point between them: "زيارة · أمس · 09:17".
///
/// Each part is isolated, so it keeps its own direction and leaves the others'
/// alone. Joined plainly, a number ran to the wrong end of an Arabic line, and
/// an Arabic name in the English interface moved the date after it.
String joinLine(Iterable<String?> parts) => [
  for (final part in parts)
    if (part != null && part.trim().isNotEmpty) '\u2068${part.trim()}\u2069',
].join(' · ');

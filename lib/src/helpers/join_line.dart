/// [parts] as one line, a point between them: "زيارة · أمس · 09:17".
///
/// Each part is isolated, so it keeps its own direction and leaves the others'
/// alone. Joined plainly, a number ran to the wrong end of an Arabic line, and
/// an Arabic name in the English interface moved the date after it.
///
/// A part that is itself a joined line goes in as it is: isolated again, it
/// has no letters of its own to take a direction from, and "أمس · 09:17" read
/// as "09:17 · أمس".
String joinLine(Iterable<String?> parts) => [
  for (final part in parts)
    if (part != null && part.trim().isNotEmpty) _isIsolated(part.trim()) ? part.trim() : '$_open${part.trim()}$_close',
].join(' · ');

const _open = '\u2068';
const _close = '\u2069';

bool _isIsolated(String part) => part.startsWith(_open) && part.endsWith(_close);

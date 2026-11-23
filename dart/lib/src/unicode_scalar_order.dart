/// Lexicographic scalar order for valid Unicode strings, without normalization.
///
/// Callers retain ownership of their JSON/string validation.
int compareUnicodeScalarStrings(String left, String right) {
  final a = left.runes.iterator;
  final b = right.runes.iterator;
  while (true) {
    final hasA = a.moveNext();
    final hasB = b.moveNext();
    if (!hasA || !hasB) {
      return hasA == hasB ? 0 : (hasA ? 1 : -1);
    }
    final order = a.current.compareTo(b.current);
    if (order != 0) {
      return order;
    }
  }
}

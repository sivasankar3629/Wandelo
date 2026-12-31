import 'dart:math' as math;

import 'models.dart';

/// Ranks destinations against what the user typed. Tolerates small typos,
/// because place names here are often spelled several ways.
List<Destination> searchDestinations(List<Destination> all, String query) {
  final q = _normalise(query);
  if (q.isEmpty) return const [];
  final scored = <(int, Destination)>[];
  for (final destination in all) {
    final score = _score(destination, q);
    if (score != null) scored.add((score, destination));
  }
  scored.sort((a, b) {
    final byScore = a.$1.compareTo(b.$1);
    return byScore != 0 ? byScore : a.$2.name.compareTo(b.$2.name);
  });
  return [for (final (_, destination) in scored) destination];
}

/// Lower is better; null means no match.
int? _score(Destination d, String q) {
  final name = _normalise(d.name);
  final region = _normalise(d.region);
  final names = [name, for (final alias in d.aliases) _normalise(alias)];

  if (names.contains(q)) return 0;
  if (name.startsWith(q)) return 1;
  if (names.any((n) => n.startsWith(q))) return 2;
  if (names.any((n) => n.contains(' $q'))) return 3;
  // "chakrata uttarakhand"
  if ('$name $region'.startsWith(q)) return 3;
  if (region.startsWith(q)) return 5;
  if (q.length >= 4) {
    final allowed = q.length >= 7 ? 2 : 1;
    for (final n in names) {
      final prefix = n.substring(0, math.min(n.length, q.length));
      if (_distance(q, n) <= allowed || _distance(q, prefix) <= allowed) {
        return 4;
      }
    }
  }
  return null;
}

String _normalise(String s) =>
    s.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), ' ').trim();

/// Levenshtein distance.
int _distance(String a, String b) {
  var row = List.generate(b.length + 1, (i) => i);
  for (var i = 1; i <= a.length; i++) {
    final next = [i];
    for (var j = 1; j <= b.length; j++) {
      final cost = a[i - 1] == b[j - 1] ? 0 : 1;
      next.add(math.min(math.min(next[j - 1], row[j]) + 1, row[j - 1] + cost));
    }
    row = next;
  }
  return row.last;
}

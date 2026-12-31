import 'package:flutter/foundation.dart';

enum DiscoveryCategory {
  stay('Stay', 'Stays', 'stay', 'stays'),
  food('Food', 'Food', 'food', 'food spots'),
  vehicle('Ride', 'Rides', 'vehicle', 'rides'),
  camping('Camp', 'Camps', 'camping', 'camps'),
  place('Place', 'Places', 'place', 'places'),
  tip('Tip', 'Tips', 'tip', 'tips');

  const DiscoveryCategory(this.label, this.group, this.icon, this.plural);

  final String label;

  /// Name for all posts of this kind, e.g. on a tab.
  final String group;

  /// Name of the SVG in `assets/icons`.
  final String icon;
  final String plural;

  String countLabel(int count) => count == 1
      ? '1 ${plural.substring(0, plural.length - 1)}'
      : '$count $plural';
}

@immutable
class Destination {
  const Destination({
    required this.id,
    required this.name,
    required this.region,
    this.aliases = const [],
  });

  final String id;
  final String name;

  /// State, e.g. "Uttarakhand".
  final String region;

  /// Other spellings people search for.
  final List<String> aliases;
}

enum PriceUnit {
  night('a night'),
  day('a day'),
  plate('a plate'),
  person('a person');

  const PriceUnit(this.label);
  final String label;
}

@immutable
class Price {
  const Price(this.min, this.unit, {this.max});

  /// Rupees.
  final int min;
  final int? max;
  final PriceUnit unit;

  String get amount {
    final upper = max;
    return upper == null
        ? '₹${formatIndian(min)}'
        : '₹${formatIndian(min)}–${formatIndian(upper)}';
  }
}

@immutable
class Discovery {
  const Discovery({
    required this.id,
    required this.destinationId,
    required this.category,
    required this.title,
    required this.description,
    required this.author,
    required this.postedAt,
    required this.visitedAt,
    required this.helpfulCount,
    this.price,
    this.rating,
    this.reviewCount = 0,
    this.highlights = const [],
    this.hasContact = false,
  });

  final String id;
  final String destinationId;
  final DiscoveryCategory category;
  final String title;
  final String description;
  final String author;
  final DateTime postedAt;
  final DateTime visitedAt;
  final int helpfulCount;
  final Price? price;
  final double? rating;
  final int reviewCount;
  final List<Highlight> highlights;
  final bool hasContact;

  /// First sentence of the description, for lists.
  String get summary {
    final end = description.indexOf('. ');
    return end < 0 ? description : description.substring(0, end + 1);
  }
}

/// Short facts shown as an icon row on the post page.
enum Highlight {
  wifi('Wi-Fi', 'wifi'),
  parking('Parking', 'parking'),
  meals('Meals', 'meals');

  const Highlight(this.label, this.icon);
  final String label;
  final String icon;
}

/// Groups digits the Indian way: 1200 -> 1,200 and 120000 -> 1,20,000.
String formatIndian(int value) {
  final digits = value.toString();
  if (digits.length <= 3) return digits;
  final tail = digits.substring(digits.length - 3);
  final head = digits
      .substring(0, digits.length - 3)
      .replaceAllMapped(RegExp(r'(\d)(?=(\d\d)+$)'), (m) => '${m[1]},');
  return '$head,$tail';
}

String timeAgo(DateTime then, DateTime now) {
  final d = now.difference(then);
  if (d.inMinutes < 1) return 'just now';
  if (d.inHours < 1) return '${d.inMinutes}m ago';
  if (d.inDays < 1) return '${d.inHours}h ago';
  if (d.inDays < 7) return '${d.inDays}d ago';
  if (d.inDays < 30) return '${d.inDays ~/ 7}w ago';
  if (d.inDays < 365) return '${d.inDays ~/ 30}mo ago';
  return '${d.inDays ~/ 365}y ago';
}

String monthYear(DateTime date) {
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  return '${months[date.month - 1]} ${date.year}';
}

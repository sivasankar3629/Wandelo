import 'package:flutter_test/flutter_test.dart';
import 'package:wandelo/data/destination_search.dart';
import 'package:wandelo/data/models.dart';
import 'package:wandelo/data/sample_data.dart';
import 'package:wandelo/state/providers.dart';

void main() {
  List<String> search(String q) => [
    for (final d in searchDestinations(sampleDestinations, q)) d.id,
  ];

  group('destination search', () {
    test('matches prefixes, any case, extra spaces', () {
      expect(search('  CHAK '), ['chakrata']);
      expect(search('cho').first, 'chopta');
    });
    test('matches the full "place, state" form', () {
      expect(search('Chakrata, Uttarakhand'), ['chakrata']);
    });
    test('matches other spellings', () {
      expect(search('Munsyari').first, 'munsiyari');
      expect(search('tungnath').first, 'chopta');
    });
    test('forgives small typos', () {
      expect(search('chakratha').first, 'chakrata');
      expect(search('rishkesh').first, 'rishikesh');
      expect(search('landsdowne').first, 'lansdowne');
    });
    test('a state lists all its destinations', () {
      expect(search('uttarakhand'), hasLength(sampleDestinations.length));
    });
    test('returns nothing for blanks and unknown places', () {
      expect(search('   '), isEmpty);
      expect(search('Goa'), isEmpty);
      expect(search('Barcelona'), isEmpty);
    });
  });

  test('prices use Indian digit grouping', () {
    expect(formatIndian(60), '60');
    expect(formatIndian(1200), '1,200');
    expect(formatIndian(120000), '1,20,000');
    expect(formatIndian(12345678), '1,23,45,678');
    expect(const Price(100, PriceUnit.plate, max: 150).amount, '₹100–150');
  });

  test('timeAgo picks a sensible unit', () {
    final now = DateTime(2026, 6, 30);
    String ago(Duration d) => timeAgo(now.subtract(d), now);
    expect(ago(Duration.zero), 'just now');
    expect(ago(const Duration(hours: 5)), '5h ago');
    expect(ago(const Duration(days: 2)), '2d ago');
    expect(ago(const Duration(days: 29)), '4w ago');
    expect(ago(const Duration(days: 45)), '1mo ago');
    expect(ago(const Duration(days: 400)), '1y ago');
  });

  group('sorting', () {
    final posts = [
      for (final p in sampleDiscoveries(DateTime(2026)))
        if (p.destinationId == 'chakrata') p,
    ];
    final stays = [
      for (final p in posts)
        if (p.category == DiscoveryCategory.stay) p,
    ];

    test('price order is only offered for one shared unit', () {
      expect(canSortByPrice(posts), isFalse);
      expect(canSortByPrice(stays), isTrue);
      expect(canSortByPrice(const []), isFalse);
    });
    test('orders by price, rating and age', () {
      expect(sortPosts(stays, PostSort.cheapest).first.price!.min, 650);
      expect(sortPosts(posts, PostSort.topRated).first.rating, 4.9);
      expect(sortPosts(posts, PostSort.newest).first.id, 'chakrata-1');
    });
  });

  group('budget figures', () {
    final catalogue = Catalogue(
      sampleDestinations,
      sampleDiscoveries(DateTime(2026)),
    );

    test('cheapest bed includes tents', () {
      expect(catalogue.cheapestBed('chakrata')!.price!.min, 650);
      expect(catalogue.cheapestBed('chopta')!.title, 'Ridge Camp');
      expect(catalogue.cheapestBed('kanatal'), isNull);
    });
    test('a day adds a bed, two mid-priced meals and a ride', () {
      final day = catalogue.dayCost('chakrata')!;
      expect((day.bed, day.meals, day.ride), (650, 180, 250));
      expect(day.total, 1080);
    });
    test('a day is not totalled when a part is unknown', () {
      expect(catalogue.dayCost('chopta'), isNull);
      expect(catalogue.dayCost('munsiyari'), isNull);
    });
    test('prices are compared within one place, kind and unit', () {
      final peers = catalogue.pricePeers(catalogue.post('chakrata-1')!);
      expect([for (final p in peers) p.price!.min], [650, 800, 1100]);
      expect(catalogue.pricePeers(catalogue.post('chakrata-4')!), isEmpty);
    });
    test('price limits are round and always exclude something', () {
      expect(priceCaps([500, 650, 800, 950, 1100, 1200]), [700, 800, 1100]);
      expect(priceCaps([30, 60, 100, 150]), [30, 60, 100]);
      expect(priceCaps([500, 500, 500]), isEmpty);
      expect(priceCaps([900, 1000]), isEmpty);
    });
  });

  test('every sample post belongs to a destination and has a unique id', () {
    final posts = sampleDiscoveries(DateTime(2026));
    final destinations = {for (final d in sampleDestinations) d.id};
    expect({for (final p in posts) p.id}, hasLength(posts.length));
    expect(posts.every((p) => destinations.contains(p.destinationId)), isTrue);
  });
}

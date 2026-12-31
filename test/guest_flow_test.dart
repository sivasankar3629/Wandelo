import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wandelo/data/discovery_repository.dart';
import 'package:wandelo/data/local_store.dart';
import 'package:wandelo/data/models.dart';
import 'package:wandelo/main.dart';
import 'package:wandelo/state/providers.dart';
import 'package:wandelo/widgets/post_row.dart';
import 'package:wandelo/widgets/search_pill.dart';

class _BrokenRepository implements DiscoveryRepository {
  @override
  Future<List<Destination>> destinations() async => throw Exception('offline');
  @override
  Future<List<Discovery>> discoveries() async => throw Exception('offline');
}

Future<void> pumpApp(
  WidgetTester tester, {
  String location = '/',
  LocalStore? store,
  Size size = const Size(402, 874),
  double textScale = 1,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        localStoreProvider.overrideWithValue(store ?? MemoryLocalStore()),
      ],
      child: WandeloApp(initialLocation: location),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a guest searches, filters and opens a post', (tester) async {
    final store = MemoryLocalStore();
    await pumpApp(tester, store: store);

    await tester.tap(find.byType(SearchPill));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'chakratha');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chakrata'));
    await tester.pumpAndSettle();

    expect(find.text('Uttarakhand, India'), findsOneWidget);
    expect(find.text('12 posts'), findsWidgets);

    await tester.tap(find.text('Stays 3'));
    await tester.pumpAndSettle();
    expect(find.text('3 stays'), findsOneWidget);

    await tester.tap(find.byTooltip('Sort posts'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lowest price'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<PostRow>(find.byType(PostRow).first).post.title,
      'Pine Edge Guest House',
    );

    await tester.tap(find.text('Pine Edge Guest House'));
    await tester.pumpAndSettle();
    expect(find.text('Shared by Kabir'), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('3 stays'), findsOneWidget, reason: 'filter is kept');

    expect(store.read('recent_destinations'), ['chakrata']);
  });

  testWidgets('a guest finds a stay by budget', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Stays'));
    await tester.pumpAndSettle();
    expect(find.text('6 stays'), findsOneWidget);

    await tester.tap(find.text('₹700'));
    await tester.pumpAndSettle();
    expect(find.text('2 stays'), findsOneWidget);
    expect(find.text('Oak Cottage'), findsNothing);

    await tester.tap(find.text('Riverside Hostel'));
    await tester.pumpAndSettle();
    expect(find.text('Stay in Rishikesh'), findsOneWidget);
  });

  testWidgets('a day cost only shows when every part is known', (tester) async {
    await pumpApp(tester, location: '/destinations/chakrata');
    expect(find.text('₹1,080'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await pumpApp(tester, location: '/destinations/chopta');
    expect(find.text('Beds from'), findsOneWidget);
    expect(find.text('A day here, about'), findsNothing);
  });

  testWidgets('an unknown category goes home', (tester) async {
    await pumpApp(tester, location: '/browse/spaceships');
    expect(find.textContaining('Where are'), findsOneWidget);
  });

  testWidgets('back from a searched destination returns to Explore', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.byType(SearchPill));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rishikesh'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Where are').hitTestable(), findsOneWidget);
  });

  testWidgets('an unknown place offers alternatives', (tester) async {
    await pumpApp(tester, location: '/search?q=Goa');
    expect(find.text('Nothing for "Goa" yet'), findsOneWidget);
    expect(find.text('Chakrata'), findsOneWidget);
  });

  testWidgets('a destination without posts says so', (tester) async {
    await pumpApp(tester, location: '/destinations/kanatal');
    expect(find.text('No posts for Kanatal yet'), findsOneWidget);
  });

  for (final location in [
    '/',
    '/browse/stay',
    '/destinations/chakrata',
    '/destinations/kanatal',
    '/post/chakrata-1',
  ]) {
    testWidgets('$location offers nothing that needs a login', (tester) async {
      await pumpApp(tester, location: location);
      for (final label in [
        'Add a discovery',
        'Save',
        'Saved',
        'Profile',
        'Helpful',
        'Not helpful',
      ]) {
        expect(find.text(label), findsNothing, reason: label);
        expect(find.byTooltip(label), findsNothing, reason: label);
      }
    });
  }

  testWidgets('unknown links show a way back', (tester) async {
    await pumpApp(tester, location: '/destinations/nowhere');
    expect(find.text('Destination not found'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await pumpApp(tester, location: '/post/nope');
    expect(find.text('Post not found'), findsOneWidget);
  });

  testWidgets('a failed load offers a retry', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [repositoryProvider.overrideWithValue(_BrokenRepository())],
        child: const WandeloApp(initialLocation: '/destinations/chakrata'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Try again'), findsOneWidget);
  });

  // A small phone with the largest common text setting. Any overflow fails.
  for (final location in [
    '/',
    '/browse/stay',
    '/browse/food',
    '/browse/tip',
    '/destinations',
    '/destinations/chopta',
    '/destinations/chakrata',
    '/destinations/kanatal',
    '/search',
    '/search?q=zzz',
    '/post/chakrata-1',
    '/post/chakrata-3',
    '/post/chakrata-7',
  ]) {
    testWidgets('$location fits a small phone with large text', (tester) async {
      await pumpApp(
        tester,
        location: location,
        size: const Size(320, 568),
        textScale: 1.6,
      );
      expect(tester.takeException(), isNull);
    });
  }
}

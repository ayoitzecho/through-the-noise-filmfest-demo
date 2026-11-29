import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:result_dart/result_dart.dart';
import 'package:through_the_noise_demo/data/models/event.dart';
import 'package:through_the_noise_demo/data/models/screening.dart';
import 'package:through_the_noise_demo/data/repos/event_repository.dart';
import 'package:through_the_noise_demo/managers/auth_manager.dart';
import 'package:through_the_noise_demo/managers/event_manager.dart';
import 'package:through_the_noise_demo/ui/components/film_marquee.dart';

class _FakeEvents implements EventRepository {
  @override
  AsyncResult<List<Event>> getEventList() async => Success([
    for (var i = 0; i < 3; i++)
      Event(
        id: 'e$i',
        name: 'Film $i',
        startsAt: DateTime.utc(2027, 3, 26),
        locationId: 'l',
        eventTypeId: 't',
        screening: Screening.fromJson({'id': 's$i', 'event_id': 'e$i'}),
      ),
  ]);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _NoAuth implements AuthManager {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  setUp(() {
    GetIt.I.registerSingleton<EventManager>(
      EventManager(repo: _FakeEvents(), auth: _NoAuth()),
    );
  });
  tearDown(() => GetIt.I.reset());

  double offset(WidgetTester tester) => tester
      .state<ScrollableState>(find.byType(Scrollable).first)
      .position
      .pixels;

  testWidgets('scrolls right to left at 80 px/s and pauses on hover', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: FilmMarquee(height: 300))),
    );
    await tester.pump(); // movies load
    // Marqueer starts on a timer after its first frame; let it get going.
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.bySemanticsLabel('Film 0'), findsWidgets);

    final start = offset(tester);
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    // About 80 px in a second, moving content right to left (offset grows).
    // Marqueer animates in stretches with a 50 ms gap, so allow some slack.
    expect(offset(tester) - start, inInclusiveRange(65, 85));

    // Hovering stops it.
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: tester.getCenter(find.byType(FilmMarquee)));
    await tester.pump();
    final paused = offset(tester);
    await tester.pump(const Duration(seconds: 1));
    expect(offset(tester), paused);
    await mouse.removePointer();
  });

  testWidgets('stays still when reduce motion is on', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: Scaffold(body: FilmMarquee(height: 300)),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(offset(tester), 0);
  });
}

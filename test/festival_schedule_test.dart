import 'package:flutter_test/flutter_test.dart';
import 'package:through_the_noise_demo/data/models/event.dart';
import 'package:through_the_noise_demo/managers/event_manager.dart';
import 'package:through_the_noise_demo/utils/festival_time.dart';

Event _event(String name, String startsAtUtc) => Event(
  id: name,
  name: name,
  startsAt: DateTime.parse(startsAtUtc),
  locationId: 'loc',
  eventTypeId: 'type',
);

void main() {
  test('groups events by festival day using festival (EDT) time', () {
    final schedule = EventManager.buildSchedule([
      _event('Opening Ceremony', '2027-03-26T21:00:00Z'),
      // 01:30 UTC on the 27th is still 9:30 PM on the 26th in EDT.
      _event('Reception', '2027-03-27T01:30:00Z'),
      _event('The Great Hack', '2027-03-27T14:00:00Z'),
      _event('Closing ceremony', '2027-03-28T22:30:00Z'),
    ]);

    expect(schedule.omitted, isEmpty);
    expect(schedule.days.map((d) => formatFestivalDay(d.date)), [
      'Friday 3/26',
      'Saturday 3/27',
      'Sunday 3/28',
    ]);
    expect(schedule.days.first.events.map((e) => e.name), [
      'Opening Ceremony',
      'Reception',
    ]);
  });

  test('omits events outside the three-day festival window', () {
    final schedule = EventManager.buildSchedule([
      _event('Too early', '2027-01-10T18:00:00Z'),
      _event('A', '2027-03-26T21:00:00Z'),
      _event('B', '2027-03-27T21:00:00Z'),
      _event('C', '2027-03-28T21:00:00Z'),
      _event('Too late', '2027-03-29T21:00:00Z'),
    ]);

    expect(schedule.days, hasLength(3));
    expect(schedule.omitted.map((e) => e.name), ['Too early', 'Too late']);
  });

  test('formats times in festival time', () {
    expect(
      formatFestivalTime(DateTime.parse('2027-03-26T22:00:00Z')),
      '6:00 PM EDT',
    );
  });
}

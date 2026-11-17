import 'package:flutter_it/flutter_it.dart';

import '../data/models/event.dart';
import '../data/repos/event_repository.dart';

/// Event-related logic the UI can watch and trigger.
class EventManager {
  EventManager({EventRepository? repo}) : _repo = repo ?? di<EventRepository>();

  final EventRepository _repo;

  /// Loads all events that are movie screenings.
  late final loadMoviesCommand = Command.createAsyncNoParam<List<Event>>(
    () async {
      final events = (await _repo.getEventList()).getOrThrow();
      return events.where((e) => e.isMovie).toList();
    },
    initialValue: const [],
  );

  void dispose() {
    loadMoviesCommand.dispose();
  }
}

import 'package:flutter_it/flutter_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/event.dart';

/// Turns object paths in the `movie_images` bucket into URLs the app can load.
final class SupabaseStorageCalls {
  SupabaseStorageCalls({SupabaseStorageClient? storage})
    : _storage = storage ?? di<SupabaseStorageClient>();

  final SupabaseStorageClient _storage;
  static const _bucket = 'movie_images';

  /// Builds the public URL for [objectPath] (e.g. `movie_social_dilemma.png`).
  /// This is computed locally; no network request is made.
  ///
  /// Also accepts older stored values: a Supabase dashboard preview link
  /// (`...?preview=<file>`) is reduced to its file name, and any other
  /// full `http(s)` URL is returned unchanged.
  String publicUrl(String objectPath) {
    final path = _toObjectPath(objectPath);
    if (path.startsWith('http')) return path;
    return _storage.from(_bucket).getPublicUrl(path);
  }

  /// Fills in the screening poster's loadable URL from its stored path.
  Event withPosterUrl(Event event) {
    final screening = event.screening;
    final path = screening?.imagePath;
    if (screening == null || path == null || path.isEmpty) return event;
    return event.withScreening(screening.withImageUrl(publicUrl(path)));
  }

  String _toObjectPath(String value) {
    final uri = Uri.tryParse(value);
    final preview = uri?.queryParameters['preview'];
    return (preview != null && preview.isNotEmpty) ? preview : value;
  }
}

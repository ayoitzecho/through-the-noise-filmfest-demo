class Screening {
  final String id;
  final String? director;
  final String? genre;
  final int? runtimeMin;

  /// Path of the poster inside the `movie_images` bucket, as stored in the
  /// `image_url` column (e.g. `movie_social_dilemma.png`).
  final String? imagePath;

  /// Loadable poster URL. Filled in by the repository from [imagePath].
  final String? imageUrl;

  const Screening({
    required this.id,
    this.director,
    this.genre,
    this.runtimeMin,
    this.imagePath,
    this.imageUrl,
  });

  factory Screening.fromJson(Map<String, dynamic> json) => Screening(
    id: json['id'] as String,
    director: json['director'] as String?,
    genre: json['genre'] as String?,
    runtimeMin: (json['runtime_min'] as num?)?.toInt(),
    imagePath: json['image_url'] as String?,
  );

  Screening withImageUrl(String? url) => Screening(
    id: id,
    director: director,
    genre: genre,
    runtimeMin: runtimeMin,
    imagePath: imagePath,
    imageUrl: url,
  );
}

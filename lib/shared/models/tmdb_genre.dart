class TmdbGenre {
  const TmdbGenre({required this.id, required this.name});

  final int id;
  final String name;

  factory TmdbGenre.fromJson(Map<String, dynamic> json) {
    return TmdbGenre(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String? ?? '',
    );
  }
}

class ArtistModel {
  final int artistId;
  final String name;
  final String? imageUrl;
  final String genre;
  final String? artistLinkUrl;

  ArtistModel({
    required this.artistId,
    required this.name,
    this.imageUrl,
    required this.genre,
    this.artistLinkUrl,
  });

  factory ArtistModel.fromItunes(Map<String, dynamic> json) {
    return ArtistModel(
      artistId: json['artistId'] as int? ?? 0,
      name: json['artistName'] as String? ?? 'Artista desconocido',
      imageUrl: null, // iTunes search no devuelve imagen en búsqueda de artistas
      genre: json['primaryGenreName'] as String? ?? '',
      artistLinkUrl: json['artistLinkUrl'] as String?,
    );
  }

  String get id => artistId.toString();
}

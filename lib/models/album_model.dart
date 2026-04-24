class AlbumModel {
  final String id;
  final String name;
  final String? imageUrl;
  final List<String> artists;
  final String releaseDate;
  final String albumType;

  AlbumModel({
    required this.id,
    required this.name,
    this.imageUrl,
    required this.artists,
    required this.releaseDate,
    required this.albumType,
  });

  /// Desde el RSS feed de iTunes Top Albums
  factory AlbumModel.fromItunesRss(Map<String, dynamic> json) {
    String? imageUrl;
    final images = json['im:image'] as List?;
    if (images != null && images.isNotEmpty) {
      imageUrl = images.last['label'] as String?;
      if (imageUrl != null) {
        imageUrl = imageUrl
            .replaceAll('100x100', '600x600')
            .replaceAll('170x170', '600x600');
      }
    }

    final artistName =
        json['im:artist']?['label'] as String? ?? 'Artista desconocido';
    final name = json['im:name']?['label'] as String? ?? 'Sin nombre';
    final id = json['id']?['attributes']?['im:id'] as String? ??
        name.hashCode.toString();
    final releaseDate =
        json['im:releaseDate']?['label'] as String? ?? '';

    return AlbumModel(
      id: id,
      name: name,
      imageUrl: imageUrl,
      artists: [artistName],
      releaseDate: releaseDate,
      albumType: 'album',
    );
  }

  /// Desde búsqueda normal de iTunes
  factory AlbumModel.fromItunes(Map<String, dynamic> json) {
    String? imageUrl = json['artworkUrl100'] as String?;
    if (imageUrl != null) {
      imageUrl = imageUrl
          .replaceAll('100x100', '600x600')
          .replaceAll('100x100bb', '600x600bb');
    }

    return AlbumModel(
      id: json['collectionId']?.toString() ?? '',
      name: json['collectionName'] as String? ?? 'Sin nombre',
      imageUrl: imageUrl,
      artists: [json['artistName'] as String? ?? 'Artista desconocido'],
      releaseDate: json['releaseDate'] as String? ?? '',
      albumType: 'album',
    );
  }

  String get artistsString => artists.join(', ');
}

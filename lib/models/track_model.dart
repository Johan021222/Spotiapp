class TrackModel {
  final String id;
  final String name;
  final String? previewUrl;
  final String? imageUrl;
  final List<String> artists;
  final int durationMs;
  final int trackNumber;
  final bool explicit;
  final String? albumName;

  TrackModel({
    required this.id,
    required this.name,
    this.previewUrl,
    this.imageUrl,
    required this.artists,
    required this.durationMs,
    required this.trackNumber,
    required this.explicit,
    this.albumName,
  });

  factory TrackModel.fromItunes(Map<String, dynamic> json) {
    String? imageUrl = json['artworkUrl100'] as String?;
    if (imageUrl != null) {
      imageUrl = imageUrl
          .replaceAll('100x100', '600x600')
          .replaceAll('100x100bb', '600x600bb');
    }

    final artistName = json['artistName'] as String? ?? 'Artista desconocido';
    final durationMs = json['trackTimeMillis'] as int? ?? 0;

    return TrackModel(
      id: json['trackId']?.toString() ?? '',
      name: json['trackName'] as String? ?? 'Sin título',
      previewUrl: json['previewUrl'] as String?,
      imageUrl: imageUrl,
      artists: [artistName],
      durationMs: durationMs,
      trackNumber: json['trackNumber'] as int? ?? 0,
      explicit: (json['trackExplicitness'] as String?) == 'explicit',
      albumName: json['collectionName'] as String?,
    );
  }

  String get artistsString => artists.join(', ');

  String get durationFormatted {
    final minutes = (durationMs / 60000).floor();
    final seconds = ((durationMs % 60000) / 1000).floor();
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  bool get hasPreview => previewUrl != null && previewUrl!.isNotEmpty;
}

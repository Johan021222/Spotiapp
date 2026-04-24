import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/album_model.dart';
import '../models/artist_model.dart';
import '../models/track_model.dart';

class ItunesService {
  static const String _baseUrl = 'https://itunes.apple.com';

  static final ItunesService _instance = ItunesService._internal();
  factory ItunesService() => _instance;
  ItunesService._internal();

  /// Obtiene álbumes populares (top charts por género)
  Future<List<AlbumModel>> getNewReleases({int limit = 20}) async {
    // Usamos el RSS feed de iTunes — top álbumes, sin auth
    final response = await http.get(
      Uri.parse(
        'https://itunes.apple.com/co/rss/topalbums/limit=$limit/json',
      ),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final entries = data['feed']['entry'] as List? ?? [];
      return entries.map((e) => AlbumModel.fromItunesRss(e)).toList();
    } else {
      throw Exception('Error al obtener álbumes: ${response.statusCode}');
    }
  }

  /// Busca artistas por nombre
  Future<List<ArtistModel>> searchArtists(String query) async {
    if (query.trim().isEmpty) return [];

    final encoded = Uri.encodeComponent(query);
    final response = await http.get(
      Uri.parse(
        '$_baseUrl/search?term=$encoded&entity=musicArtist&limit=20',
      ),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final results = data['results'] as List? ?? [];
      // Filtrar solo tipo musicArtist y eliminar duplicados por artistId
      final seen = <int>{};
      final artists = <ArtistModel>[];
      for (final r in results) {
        final id = r['artistId'] as int?;
        if (id != null && seen.add(id)) {
          artists.add(ArtistModel.fromItunes(r));
        }
      }
      return artists;
    } else {
      throw Exception('Error al buscar artistas: ${response.statusCode}');
    }
  }

  /// Obtiene las canciones más populares de un artista
  Future<List<TrackModel>> getArtistTopTracks(int artistId) async {
    final response = await http.get(
      Uri.parse(
        '$_baseUrl/lookup?id=$artistId&entity=song&limit=11',
      ),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final results = data['results'] as List? ?? [];
      // El primer resultado es el artista, el resto son canciones
      final tracks = results
          .where((r) => r['wrapperType'] == 'track')
          .take(10)
          .map((t) => TrackModel.fromItunes(t))
          .toList();
      return tracks;
    } else {
      throw Exception('Error al obtener canciones: ${response.statusCode}');
    }
  }

  /// Busca canciones de un artista por nombre (fallback)
  Future<List<TrackModel>> searchArtistTracks(String artistName) async {
    final encoded = Uri.encodeComponent(artistName);
    final response = await http.get(
      Uri.parse(
        '$_baseUrl/search?term=$encoded&entity=song&limit=10',
      ),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final results = data['results'] as List? ?? [];
      return results.map((t) => TrackModel.fromItunes(t)).toList();
    } else {
      throw Exception('Error al obtener canciones: ${response.statusCode}');
    }
  }
}

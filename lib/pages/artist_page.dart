import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import '../services/itunes_service.dart';
import '../models/artist_model.dart';
import '../models/track_model.dart';
import '../utils/image_helper.dart';
import '../widgets/loading_widget.dart' as custom;

class ArtistPage extends StatefulWidget {
  final ArtistModel artist;
  const ArtistPage({super.key, required this.artist});

  @override
  State<ArtistPage> createState() => _ArtistPageState();
}

class _ArtistPageState extends State<ArtistPage> {
  final ItunesService _service = ItunesService();
  final AudioPlayer _audioPlayer = AudioPlayer();

  List<TrackModel> _tracks = [];
  bool _isLoading = true;
  String? _error;
  String? _currentlyPlayingId;
  bool _isPlaying = false;

  // Para mostrar imagen del artista desde la primera canción
  String? _artistImageUrl;

  @override
  void initState() {
    super.initState();
    _loadTopTracks();
    _audioPlayer.playerStateStream.listen((state) {
      if (mounted) {
        setState(() {
          _isPlaying = state.playing;
          if (state.processingState == ProcessingState.completed) {
            _currentlyPlayingId = null;
            _isPlaying = false;
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _loadTopTracks() async {
    setState(() { _isLoading = true; _error = null; });
    try {
      final tracks = await _service.getArtistTopTracks(widget.artist.artistId);
      if (mounted) {
        setState(() {
          _tracks = tracks;
          _isLoading = false;
          // Usar la imagen del primer track como imagen del artista
          if (tracks.isNotEmpty) _artistImageUrl = tracks.first.imageUrl;
        });
      }
    } catch (e) {
      if (mounted) setState(() { _error = 'Error al cargar canciones:\n$e'; _isLoading = false; });
    }
  }

  Future<void> _togglePlay(TrackModel track) async {
    if (!track.hasPreview) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Preview no disponible para esta canción'),
        backgroundColor: Color(0xFF282828),
        behavior: SnackBarBehavior.floating,
      ));
      return;
    }
    try {
      if (_currentlyPlayingId == track.id && _isPlaying) {
        await _audioPlayer.pause();
        setState(() => _isPlaying = false);
      } else if (_currentlyPlayingId == track.id && !_isPlaying) {
        await _audioPlayer.play();
        setState(() => _isPlaying = true);
      } else {
        await _audioPlayer.stop();
        await _audioPlayer.setUrl(track.previewUrl!);
        await _audioPlayer.play();
        setState(() { _currentlyPlayingId = track.id; _isPlaying = true; });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Error al reproducir: $e'),
          backgroundColor: const Color(0xFFE53935),
        ));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(slivers: [
        _buildAppBar(),
        SliverToBoxAdapter(child: _buildBody()),
      ]),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 260,
      pinned: true,
      backgroundColor: const Color(0xFF121212),
      flexibleSpace: FlexibleSpaceBar(
        title: Text(widget.artist.name,
          style: const TextStyle(
            color: Colors.white, fontWeight: FontWeight.bold,
            shadows: [Shadow(color: Colors.black87, blurRadius: 8)],
          )),
        background: Stack(fit: StackFit.expand, children: [
          _artistImageUrl != null
              ? ImageHelper.networkImage(url: _artistImageUrl, fit: BoxFit.cover)
              : Container(color: const Color(0xFF282828),
                  child: const Icon(Icons.person_rounded, size: 80, color: Color(0xFF535353))),
          Container(decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter, end: Alignment.bottomCenter,
              colors: [Colors.transparent, Color(0xCC000000)],
            ),
          )),
        ]),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const SizedBox(height: 300,
          child: custom.LoadingWidget(message: 'Cargando canciones...'));
    }
    if (_error != null) {
      return SizedBox(height: 300,
          child: custom.ErrorWidget(message: _error!, onRetry: _loadTopTracks));
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (widget.artist.genre.isNotEmpty)
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Text(widget.artist.genre,
              style: const TextStyle(color: Color(0xFF1DB954), fontSize: 13)),
        ),
      const Padding(
        padding: EdgeInsets.fromLTRB(16, 12, 16, 4),
        child: Text('Canciones populares',
            style: TextStyle(color: Colors.white, fontSize: 18,
                fontWeight: FontWeight.bold)),
      ),
      if (_tracks.isEmpty)
        const Padding(
          padding: EdgeInsets.all(32),
          child: Center(child: Text('No hay canciones disponibles',
              style: TextStyle(color: Colors.white54))),
        )
      else
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _tracks.length,
          itemBuilder: (context, index) => _buildTrackTile(_tracks[index], index),
        ),
      const SizedBox(height: 32),
    ]);
  }

  Widget _buildTrackTile(TrackModel track, int index) {
    final isCurrentTrack = _currentlyPlayingId == track.id;
    final isThisPlaying = isCurrentTrack && _isPlaying;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Stack(alignment: Alignment.center, children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: ImageHelper.networkImage(url: track.imageUrl, width: 50, height: 50),
        ),
        if (isCurrentTrack)
          Container(
            width: 50, height: 50,
            decoration: BoxDecoration(color: Colors.black54,
                borderRadius: BorderRadius.circular(4)),
            child: Icon(
              isThisPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
              color: const Color(0xFF1DB954), size: 28),
          ),
      ]),
      title: Text(track.name,
        maxLines: 1, overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: isCurrentTrack ? const Color(0xFF1DB954) : Colors.white,
          fontWeight: isCurrentTrack ? FontWeight.bold : FontWeight.normal,
          fontSize: 14,
        )),
      subtitle: Row(children: [
        if (track.explicit)
          Container(
            margin: const EdgeInsets.only(right: 6),
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
            decoration: BoxDecoration(color: Colors.white24,
                borderRadius: BorderRadius.circular(2)),
            child: const Text('E', style: TextStyle(color: Colors.white70, fontSize: 9)),
          ),
        Expanded(child: Text(track.artistsString,
          maxLines: 1, overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: Colors.white54, fontSize: 12))),
      ]),
      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
        Text(track.durationFormatted,
            style: const TextStyle(color: Colors.white38, fontSize: 12)),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: () => _togglePlay(track),
          child: Container(
            width: 36, height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: track.hasPreview
                  ? (isThisPlaying ? const Color(0xFF1DB954) : const Color(0xFF282828))
                  : Colors.transparent,
              border: track.hasPreview ? null : Border.all(color: Colors.white12),
            ),
            child: Icon(
              isThisPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
              color: track.hasPreview
                  ? (isThisPlaying ? Colors.black : Colors.white70)
                  : Colors.white24,
              size: 20,
            ),
          ),
        ),
      ]),
    );
  }
}

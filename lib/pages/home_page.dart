import 'package:flutter/material.dart';
import '../services/itunes_service.dart';
import '../models/album_model.dart';
import '../widgets/album_card.dart';
import '../widgets/loading_widget.dart' as custom;

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ItunesService _service = ItunesService();
  List<AlbumModel> _albums = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadNewReleases();
  }

  Future<void> _loadNewReleases() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final albums = await _service.getNewReleases();
      if (mounted) {
        setState(() {
          _albums = albums;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Error al cargar álbumes:\n${e.toString()}';
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: const [
            Icon(Icons.music_note_rounded, color: Color(0xFF1DB954), size: 28),
            SizedBox(width: 8),
            Text('Spotiapp'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Colors.white70),
            onPressed: _loadNewReleases,
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const custom.LoadingWidget(message: 'Cargando top álbumes...');
    }
    if (_error != null) {
      return custom.ErrorWidget(message: _error!, onRetry: _loadNewReleases);
    }
    if (_albums.isEmpty) {
      return const Center(
        child: Text('No hay álbumes disponibles',
            style: TextStyle(color: Colors.white54)),
      );
    }

    return RefreshIndicator(
      color: const Color(0xFF1DB954),
      onRefresh: _loadNewReleases,
      child: CustomScrollView(
        slivers: [
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Top Álbumes', style: TextStyle(
                    color: Colors.white, fontSize: 20,
                    fontWeight: FontWeight.bold)),
                  SizedBox(height: 2),
                  Text('iTunes Charts · Colombia',
                      style: TextStyle(color: Colors.white38, fontSize: 12)),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.75,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) => AlbumCard(album: _albums[index]),
                childCount: _albums.length,
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 16)),
        ],
      ),
    );
  }
}

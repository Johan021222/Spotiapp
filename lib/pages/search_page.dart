import 'package:flutter/material.dart';
import '../services/itunes_service.dart';
import '../models/artist_model.dart';
import '../widgets/artist_card.dart';
import '../widgets/loading_widget.dart' as custom;
import 'artist_page.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final ItunesService _service = ItunesService();
  final TextEditingController _controller = TextEditingController();
  List<ArtistModel> _artists = [];
  bool _isLoading = false;
  String? _error;
  bool _hasSearched = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _search(String query) async {
    if (query.trim().isEmpty) return;
    setState(() { _isLoading = true; _error = null; _hasSearched = true; });
    try {
      final artists = await _service.searchArtists(query);
      if (mounted) setState(() { _artists = artists; _isLoading = false; });
    } catch (e) {
      if (mounted) setState(() { _error = 'Error:\n${e.toString()}'; _isLoading = false; });
    }
  }

  void _goToArtist(ArtistModel artist) {
    Navigator.push(context,
        MaterialPageRoute(builder: (_) => ArtistPage(artist: artist)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Buscar Artistas')),
      body: Column(children: [
        _buildSearchBar(),
        Expanded(child: _buildBody()),
      ]),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      color: const Color(0xFF121212),
      child: TextField(
        controller: _controller,
        onSubmitted: _search,
        textInputAction: TextInputAction.search,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: 'Buscar artistas...',
          hintStyle: const TextStyle(color: Colors.white38),
          filled: true,
          fillColor: const Color(0xFF282828),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: BorderSide.none,
          ),
          prefixIcon: const Icon(Icons.search_rounded, color: Colors.white54),
          suffixIcon: _controller.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear_rounded, color: Colors.white54),
                  onPressed: () {
                    _controller.clear();
                    setState(() { _artists = []; _hasSearched = false; });
                  })
              : null,
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
        ),
        onChanged: (v) => setState(() {}),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) return const custom.LoadingWidget(message: 'Buscando artistas...');
    if (_error != null) return custom.ErrorWidget(message: _error!, onRetry: () => _search(_controller.text));
    if (!_hasSearched) {
      return Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.search_rounded, size: 80, color: Colors.white.withOpacity(0.1)),
          const SizedBox(height: 16),
          const Text('Busca tus artistas favoritos',
              style: TextStyle(color: Colors.white38, fontSize: 16)),
        ]),
      );
    }
    if (_artists.isEmpty) {
      return const Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.person_search_rounded, size: 60, color: Colors.white24),
          SizedBox(height: 12),
          Text('No se encontraron artistas',
              style: TextStyle(color: Colors.white54, fontSize: 15)),
        ]),
      );
    }
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2, crossAxisSpacing: 12,
        mainAxisSpacing: 12, childAspectRatio: 0.8,
      ),
      itemCount: _artists.length,
      itemBuilder: (context, index) => ArtistCard(
        artist: _artists[index],
        onTap: () => _goToArtist(_artists[index]),
      ),
    );
  }
}

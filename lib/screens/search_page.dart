import 'dart:async';
import 'package:flutter/material.dart';
import '../services/search_service/search_service.dart';
import 'crypto_detail_page.dart';
import '../widgets/app_drawer.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _controller = TextEditingController();
  final SearchService _searchService = SearchService();
  final ScrollController _scrollController = ScrollController();

  List<Map<String, dynamic>> _results = [];
  String _query = '';
  int _page = 1;
  bool _isLoading = false;
  bool _hasMore = true;
  String? _errorMessage;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_scrollListener);
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _scrollListener() {
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 200 &&
        !_isLoading &&
        _hasMore) {
      _loadMore();
    }
  }

  Future<void> _search(String query, {bool reset = true}) async {
    if (reset) {
      setState(() {
        _page = 1;
        _results.clear();
        _hasMore = true;
        _errorMessage = null;
      });
    }

    if (query.isEmpty) {
      setState(() {
        _results = [];
        _errorMessage = null;
      });
      return;
    }

    setState(() => _isLoading = true);

    try {
      final data = await _searchService.searchCoins(
        query: query,
        page: _page,
        perPage: 10,
      );

      setState(() {
        if (data.isEmpty && _page == 1) {
          _errorMessage = 'Nenhuma criptomoeda encontrada';
        } else {
          _results.addAll(data);
          if (data.length < 10) _hasMore = false;
        }
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Erro ao buscar moedas. Tente novamente.';
      });
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _loadMore() {
    if (!_hasMore) return;
    _page++;
    _search(_query, reset: false);
  }

  void _onSearchChanged(String value) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      setState(() => _query = value);
      _search(value);
    });
  }

  Widget _buildContent() {
    if (_errorMessage != null) {
      return Center(
        child: Text(
          _errorMessage!,
          style: const TextStyle(color: Colors.redAccent, fontSize: 16),
          textAlign: TextAlign.center,
        ),
      );
    }

    if (_results.isEmpty && !_isLoading) {
      return const Center(
        child: Text(
          'Digite para buscar criptomoedas 🔍',
          style: TextStyle(fontSize: 16, color: Colors.white70),
        ),
      );
    }

    return ListView.builder(
      controller: _scrollController,
      itemCount: _results.length + (_isLoading ? 1 : 0),
      itemBuilder: (context, index) {
        if (index >= _results.length) {
          return const Padding(
            padding: EdgeInsets.all(16.0),
            child: Center(child: CircularProgressIndicator(color: Colors.white)),
          );
        }

        final coin = _results[index];
        return Card(
          color: const Color.fromARGB(255, 22, 22, 22),
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: ListTile(
            leading: Image.network(
              coin['thumb'],
              width: 40,
              height: 40,
              errorBuilder: (_, __, ___) =>
                  const Icon(Icons.image_not_supported, color: Colors.grey),
            ),
            title: Text(
              coin['name'],
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
            subtitle: Text(
              coin['symbol'].toUpperCase(),
              style: const TextStyle(color: Colors.white70),
            ),
            trailing:
                const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white70),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CryptoDetailPage(
                    id: coin['id'],
                    name: coin['name'],
                    cryptoId: coin['id'],   
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      drawer: AppDrawer(
        accentColor: Colors.black,
        textColor: const Color.fromARGB(255, 8, 7, 7),
      ),
      appBar: AppBar(
        title: const Text('Pesquisar Criptomoedas'),
        centerTitle: true,
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: const Color.fromARGB(255, 30, 30, 30),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => _search(_controller.text),
                    child: const Icon(Icons.search, color: Colors.white70),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      onChanged: _onSearchChanged,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        hintText: 'bitcoin, eth, solana...',
                        hintStyle: TextStyle(color: Colors.white54),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  if (_controller.text.isNotEmpty)
                    GestureDetector(
                      onTap: () {
                        _controller.clear();
                        _onSearchChanged('');
                        setState(() {});
                      },
                      child: const Icon(Icons.close, color: Colors.white70),
                    ),
                ],
              ),
            ),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: _buildContent(),
            ),
          ),
        ],
      ),
    );
  }
}

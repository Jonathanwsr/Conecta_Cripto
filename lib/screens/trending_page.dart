import 'package:flutter/material.dart';
import '../models/trending_model.dart';
import '../services/trending_service/trending_service.dart';
import '../widgets/bottom_drawer.dart'; 

class TrendingPage extends StatefulWidget {
  const TrendingPage({Key? key}) : super(key: key);

  @override
  State<TrendingPage> createState() => _TrendingPageState();
}

class _TrendingPageState extends State<TrendingPage> {
  late Future<List<TrendingCoin>> _futureTrending;
  final TrendingService _trendingService = TrendingService();

  List<TrendingCoin> _allTrending = [];
  List<TrendingCoin> _filteredTrending = [];
  final TextEditingController _searchController = TextEditingController();

  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchTrending();
  }

  Future<void> _fetchTrending() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final data = await _trendingService.getTrendingCoins();
      setState(() {
        _allTrending = data;
        _filteredTrending = data;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _filterCoins(String query) {
    final lower = query.toLowerCase();
    setState(() {
      _filteredTrending = _allTrending.where((coin) {
        return coin.name.toLowerCase().contains(lower) ||
            coin.symbol.toLowerCase().contains(lower);
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tendências'),
        backgroundColor: const Color.fromARGB(255, 0, 0, 0),
        foregroundColor: Colors.white,
      ),
      body: RefreshIndicator(
        onRefresh: _fetchTrending,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  labelText: 'Pesquisar moeda',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onChanged: _filterCoins,
              ),
              const SizedBox(height: 12),
              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : _error != null
                        ? Center(
                            child: Text(
                              'Erro: $_error',
                              style: const TextStyle(color: Colors.red),
                            ),
                          )
                        : _filteredTrending.isEmpty
                            ? const Center(
                                child: Text('Nenhuma moeda encontrada.'),
                              )
                            : ListView.builder(
                                itemCount: _filteredTrending.length,
                                itemBuilder: (context, index) {
                                  final coin = _filteredTrending[index];
                                  return Card(
                                    margin: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 6),
                                    elevation: 3,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: ListTile(
                                      leading: CircleAvatar(
                                        backgroundImage:
                                            NetworkImage(coin.thumb),
                                        backgroundColor: Colors.transparent,
                                      ),
                                      title: Text(
                                        '${coin.name} (${coin.symbol.toUpperCase()})',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      subtitle: Text(
                                        'Rank: #${coin.marketCapRank ?? 'N/A'}\n'
                                        'Preço (BTC): ${coin.priceBtc?.toStringAsFixed(8) ?? 'N/A'}',
                                      ),
                                      trailing: const Icon(
                                        Icons.trending_up,
                                        color: Colors.green,
                                      ),
                                      onTap: () {
                                        _showDetails(context, coin);
                                      },
                                    ),
                                  );
                                },
                              ),
              ),
            ],
          ),
        ),
      ),
      bottomSheet: BottomDrawer( 
        accentColor: Colors.black,
        textColor: Colors.white,
      ),
    );
  }

  void _showDetails(BuildContext context, TrendingCoin coin) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 40,
                backgroundImage: NetworkImage(coin.thumb),
              ),
              const SizedBox(height: 12),
              Text(
                coin.name,
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              Text(
                'Símbolo: ${coin.symbol.toUpperCase()}',
                style: const TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 10),
              if (coin.marketCapRank != null)
                Text('Rank de mercado: #${coin.marketCapRank}'),
              if (coin.priceBtc != null)
                Text('Preço atual (BTC): ${coin.priceBtc!.toStringAsFixed(8)}'),
            ],
          ),
        );
      },
    );
  }
}

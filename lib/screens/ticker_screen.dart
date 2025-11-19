import 'package:flutter/material.dart';
import '../models/ticker_model.dart';
import '../services/ticker_service/ticker_service.dart';
import '../widgets/app_drawer.dart';
import '../widgets/bottom_drawer.dart'; // Importado

class TickerScreen extends StatefulWidget {
  const TickerScreen({super.key});

  @override
  State<TickerScreen> createState() => _TickerScreenState();
}

class _TickerScreenState extends State<TickerScreen> {
  final TickerService _tickerService = TickerService();
  final TextEditingController _searchController = TextEditingController();

  List<MarketTicker> _tickers = [];
  List<MarketTicker> _filteredTickers = [];
  bool _isLoading = false;
  String? _error;

  final List<Map<String, String>> _coins = [
    {'id': 'bitcoin', 'name': 'Bitcoin'},
    {'id': 'ethereum', 'name': 'Ethereum'},
    {'id': 'dogecoin', 'name': 'Dogecoin'},
    {'id': 'cardano', 'name': 'Cardano'},
    {'id': 'solana', 'name': 'Solana'},
    {'id': 'ripple', 'name': 'XRP'},
    {'id': 'litecoin', 'name': 'Litecoin'},
  ];

  String _selectedCoinId = 'bitcoin';
  String _selectedCoinName = 'Bitcoin';

  @override
  void initState() {
    super.initState();
    _fetchTickers();
  }

  Future<void> _fetchTickers() async {
    setState(() {
      _isLoading = true;
      _error = null;
      _tickers = [];
      _filteredTickers = [];
    });

    try {
      final tickers = await _tickerService.getTickers(_selectedCoinId);
      setState(() {
        _tickers = tickers;
        _filteredTickers = tickers;
      });
    } catch (e) {
      setState(() {
        _error = "Falha ao buscar dados: ${e.toString()}";
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _filterTickers(String query) {
    final lower = query.toLowerCase();
    setState(() {
      _filteredTickers = _tickers.where((ticker) {
        return ticker.base.toLowerCase().contains(lower) ||
            ticker.target.toLowerCase().contains(lower) ||
            ticker.marketName.toLowerCase().contains(lower);
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black, 
      drawer: AppDrawer(
         accentColor: Colors.black,
        textColor: const Color.fromARGB(255, 8, 7, 7),
      ),
      bottomSheet: BottomDrawer(
     accentColor: Colors.black,
        textColor: Colors.white,
      ),
      appBar: AppBar(
        title: Text('Pares de $_selectedCoinName'),
        backgroundColor: Colors.black, 
        foregroundColor: Colors.white, 
        elevation: 0,
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16), 
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
             
              TextField(
                controller: _searchController,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Pesquisar par, exchange...',
                  hintStyle: const TextStyle(color: Colors.white54),
                  prefixIcon: const Icon(Icons.search, color: Colors.white70),
                  filled: true,
                  fillColor: Colors.grey[900],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close, color: Colors.white70),
                          onPressed: () {
                            _searchController.clear();
                            _filterTickers('');
                          },
                        )
                      : null,
                ),
                onChanged: _filterTickers,
              ),
              const SizedBox(height: 16),

             
              DropdownButtonFormField<String>(
                value: _selectedCoinId,
                dropdownColor: Colors.grey[900], 
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'Selecione uma moeda',
                  labelStyle: const TextStyle(color: Colors.white70),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey[800]!),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Colors.greenAccent),
                  ),
                ),
                icon: const Icon(Icons.arrow_drop_down, color: Colors.white70),
                items: _coins.map((coin) {
                  return DropdownMenuItem(
                    value: coin['id'],
                    child: Text(coin['name']!),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value == null) return;
                  setState(() {
                    _selectedCoinId = value;
                    _selectedCoinName =
                        _coins.firstWhere((c) => c['id'] == value)['name'] ??
                            'Moeda';
                  });
                  _fetchTickers();
                },
              ),
              const SizedBox(height: 16),

              
              _buildContent(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32.0),
          child: CircularProgressIndicator(color: Colors.greenAccent),
        ),
      );
    }

    if (_error != null) {
      
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline,
                  color: Colors.redAccent, size: 50),
              const SizedBox(height: 10),
              const Text(
                'Erro ao carregar os pares.',
                style: TextStyle(color: Colors.redAccent, fontSize: 16),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                _error!,
                style: const TextStyle(color: Colors.white70, fontSize: 12),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                icon: const Icon(Icons.refresh),
                label: const Text("Tentar Novamente"),
                onPressed: _fetchTickers,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.greenAccent,
                  foregroundColor: Colors.black,
                ),
              )
            ],
          ),
        ),
      );
    }

    if (_filteredTickers.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32.0),
          child: Text(
            'Nenhum par de negociação encontrado.',
            style: TextStyle(color: Colors.white70),
          ),
        ),
      );
    }

    
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _filteredTickers.length,
      itemBuilder: (context, index) {
        final ticker = _filteredTickers[index];
        return Card(
          color: const Color.fromARGB(255, 22, 22, 22), 
          margin: const EdgeInsets.symmetric(vertical: 6),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: ListTile(
            leading: const Icon(Icons.swap_horiz, color: Colors.greenAccent),
            title: Text(
              '${ticker.base} / ${ticker.target}',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: Colors.white, 
              ),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Exchange: ${ticker.marketName}',
                    style: const TextStyle(color: Colors.white70),
                  ),
                  Text(
                    'Último preço: ${ticker.lastPrice.toStringAsFixed(6)}',
                    style: const TextStyle(color: Colors.white70),
                  ),
                  Text(
                    'Volume: ${ticker.volume.toStringAsFixed(2)}',
                    style: const TextStyle(color: Colors.white70),
                  ),
                  if (ticker.convertedLastUsd != null)
                    Text(
                      'USD: \$${ticker.convertedLastUsd!.toStringAsFixed(2)}',
                      style: const TextStyle(color: Colors.greenAccent), 
                    ),
                  if (ticker.convertedLastBrl != null)
                    Text(
                      'BRL: R\$${ticker.convertedLastBrl!.toStringAsFixed(2)}',
                      style: const TextStyle(color: Colors.blueAccent), 
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
import 'dart:async'; // Importado para o Debounce
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../services/market_chart_service/market_chart_service.dart';
import '../models/market_chart_model.dart';

import '../widgets/app_drawer.dart';
import '../widgets/bottom_drawer.dart';
import '../services/search_service/search_service.dart';

class MarketChartScreen extends StatefulWidget {
  final String coinId;
  final String coinName;

  const MarketChartScreen({
    Key? key,
    required this.coinId,
    required this.coinName,
  }) : super(key: key);

  @override
  State<MarketChartScreen> createState() => _MarketChartScreenState();
}

class _MarketChartScreenState extends State<MarketChartScreen> {
  late Future<MarketChartResponse> _chartFuture;
  late String _currentCoinName;
  late String _currentCoinId;
  int _selectedDays = 7;
  DateTimeRange? _customRange;

  // --- Variáveis de Busca ---
  final SearchService _searchService = SearchService();
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> _searchResults = [];
  bool _isSearching = false;
  bool _isLoadingSearch = false;
  Timer? _debounce;
  // --- Fim Variáveis de Busca ---

  final _priceFormatter =
      NumberFormat.compactSimpleCurrency(locale: 'en_US', decimalDigits: 2);

  @override
  void initState() {
    super.initState();
    _currentCoinId = widget.coinId;
    _currentCoinName = widget.coinName;
    _chartFuture =
        MarketChartService.getMarketChart(_currentCoinId, _selectedDays);
    
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _loadChartData() {
    setState(() {
      _customRange = null;
      _chartFuture = MarketChartService.getMarketChart(_currentCoinId, _selectedDays);
    });
  }

  void _loadChartForDays(int days) {
    setState(() {
      _selectedDays = days;
      _customRange = null;
      _chartFuture =
          MarketChartService.getMarketChart(_currentCoinId, days);
    });
  }

  void _loadChartForRange(DateTimeRange range) {
    setState(() {
      _customRange = range;
      _chartFuture = MarketChartService.getMarketChartByRange(
          _currentCoinId, range.start, range.end);
    });
  }

  // --- Lógica de Busca ---
  void _onSearchChanged() {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      _performSearch(_searchController.text);
    });
  }

  Future<void> _performSearch(String query) async {
    if (query.isEmpty) {
      setState(() {
        _isSearching = false;
        _searchResults = [];
      });
      return;
    }

    setState(() {
      _isSearching = true;
      _isLoadingSearch = true;
    });

    try {
      final results =
          await _searchService.searchCoins(query: query, page: 1, perPage: 10);
      setState(() {
        _searchResults = results;
        _isLoadingSearch = false;
      });
    } catch (e) {
      setState(() {
        _isLoadingSearch = false;
        _searchResults = []; // Limpa em caso de erro
      });
    }
  }

  void _clearSearch() {
    _searchController.clear();
    FocusManager.instance.primaryFocus?.unfocus(); // Esconde o teclado
    setState(() {
      _isSearching = false;
      _searchResults = [];
    });
  }

  void _selectCoin(Map<String, dynamic> coin) {
    _clearSearch();
    
    // Recarrega a tela com a nova moeda
    setState(() {
      _currentCoinId = coin['id'];
      _currentCoinName = coin['name'];
      _selectedDays = 7; // Reseta para 7 dias
      _loadChartData();
    });
  }
  // --- Fim Lógica de Busca ---

  Future<void> _pickDateRange() async {
    final now = DateTime.now();
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 5),
      lastDate: now,
      initialDateRange: _customRange ??
          DateTimeRange(start: now.subtract(const Duration(days: 7)), end: now),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Colors.greenAccent,
              onPrimary: Colors.black,
              surface: Colors.black,
              onSurface: Colors.white,
            ),
            dialogBackgroundColor: Colors.grey[900],
          ),
          child: child!,
        );
      },
    );

    if (range != null) {
      _loadChartForRange(range);
    }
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
      
        title: Container(
          height: 40,
          decoration: BoxDecoration(
            color: Colors.grey[900],
            borderRadius: BorderRadius.circular(12),
          ),
          child: TextField(
            controller: _searchController,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Buscar moeda (ex: bitcoin)...',
              hintStyle: const TextStyle(color: Colors.white54),
              prefixIcon: const Icon(Icons.search, color: Colors.white70),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.close, color: Colors.white70),
                      onPressed: _clearSearch,
                    )
                  : null,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 10),
            ),
          ),
        ),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Stack(
        children: [
     
          Column(
            children: [
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildTimeButton("1D", 1),
                    _buildTimeButton("7D", 7),
                    _buildTimeButton("30D", 30),
                    _buildTimeButton("90D", 90),
                    _buildTimeButton("365D", 365),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.date_range, size: 18),
                        label: const Text("Intervalo"),
                        onPressed: _pickDateRange,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey[900],
                          foregroundColor: Colors.white70,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 16, left: 16),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    _currentCoinName, 
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: FutureBuilder<MarketChartResponse>(
                  future: _chartFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: CircularProgressIndicator(color: Colors.greenAccent),
                      );
                    } 
                    
                  
                    else if (snapshot.hasError) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.error_outline, color: Colors.redAccent, size: 50),
                              const SizedBox(height: 10),
                              Text(
                                'Erro ao carregar o gráfico.',
                                style: const TextStyle(color: Colors.redAccent, fontSize: 16),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${snapshot.error}',
                                style: const TextStyle(color: Colors.white70, fontSize: 12),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 20),
                              ElevatedButton.icon(
                                icon: const Icon(Icons.refresh),
                                label: const Text("Tentar Novamente"),
                                onPressed: _loadChartData,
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
                    
                    
                    else if (!snapshot.hasData || snapshot.data!.prices.isEmpty) {
                      return const Center(
                        child: Text(
                          'Sem dados disponíveis.',
                          style: TextStyle(color: Colors.white70),
                        ),
                      );
                    }

                    final data = snapshot.data!.prices;
                    final minPrice =
                        data.map((e) => e.price).reduce((a, b) => a < b ? a : b);
                    final maxPrice =
                        data.map((e) => e.price).reduce((a, b) => a > b ? a : b);

                    return Padding(
                      padding: const EdgeInsets.only(
                          top: 24, right: 24, left: 12, bottom: 12),
                      child: LineChart(
                        LineChartData(
                          gridData: const FlGridData(show: false),
                          borderData: FlBorderData(show: false),
                          titlesData: FlTitlesData(
                            topTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false)),
                            rightTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false)),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 22,
                                getTitlesWidget: (value, meta) {
                                  final index = value.toInt();
                                  if (index < 0 || index >= data.length)
                                    return const SizedBox();

                                  if (index == 0 ||
                                      index == data.length - 1 ||
                                      index == data.length ~/ 2) {
                                    final date = data[index].time;
                                    return Text(
                                      DateFormat('dd/MM').format(date),
                                      style: const TextStyle(
                                          color: Colors.white70, fontSize: 10),
                                    );
                                  }
                                  return const SizedBox();
                                },
                                interval: (data.length / 5).floorToDouble(),
                              ),
                            ),
                            leftTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 50,
                                getTitlesWidget: (value, meta) {
                                  if (value == meta.min || value == meta.max) {
                                    return const SizedBox();
                                  }
                                  return Text(
                                    _priceFormatter.format(value),
                                    style: const TextStyle(
                                        color: Colors.white70, fontSize: 10),
                                  );
                                },
                              ),
                            ),
                          ),
                          lineTouchData: LineTouchData(
                            touchTooltipData: LineTouchTooltipData(
                              getTooltipColor: (LineBarSpot touchedSpot) =>
                                  Colors.grey,
                              getTooltipItems: (touchedSpots) {
                                return touchedSpots.map((spot) {
                                  final date = data[spot.spotIndex].time;
                                  final price = spot.y;
                                  return LineTooltipItem(
                                      '${DateFormat('dd/MM/yy').format(date)}\n',
                                      const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold),
                                      children: [
                                        TextSpan(
                                          text: '\$${price.toStringAsFixed(4)}',
                                          style: const TextStyle(
                                              color: Colors.greenAccent),
                                        )
                                      ]);
                                }).toList();
                              },
                            ),
                          ),
                          lineBarsData: [
                            LineChartBarData(
                              spots: data
                                  .asMap()
                                  .entries
                                  .map((e) =>
                                      FlSpot(e.key.toDouble(), e.value.price))
                                  .toList(),
                              isCurved: true,
                              dotData: const FlDotData(show: false),
                              color: Colors.greenAccent,
                              barWidth: 2,
                              belowBarData: BarAreaData(
                                show: true,
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.greenAccent.withOpacity(0.3),
                                    Colors.transparent,
                                  ],
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                ),
                              ),
                            ),
                          ],
                          minY: minPrice * 0.95,
                          maxY: maxPrice * 1.05,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),

          // --- CAMADA DE RESULTADOS DE BUSCA ---
          if (_isSearching)
            Container(
              color: Colors.black.withOpacity(0.85), // Fundo translúcido
              child: _isLoadingSearch
                  ? const Center(
                      child: CircularProgressIndicator(color: Colors.greenAccent),
                    )
                  : _searchResults.isEmpty
                      ? const Center(
                          child: Text(
                            'Nenhuma moeda encontrada.',
                            style: TextStyle(color: Colors.white70),
                          ),
                        )
                      : ListView.builder(
                          itemCount: _searchResults.length,
                          itemBuilder: (context, index) {
                            final coin = _searchResults[index];
                            return ListTile(
                              leading: Image.network(coin['thumb'], width: 30, height: 30),
                              title: Text(coin['name'], style: const TextStyle(color: Colors.white)),
                              subtitle: Text(coin['symbol'].toUpperCase(), style: const TextStyle(color: Colors.white70)),
                              onTap: () => _selectCoin(coin),
                            );
                          },
                        ),
            ),
        ],
      ),
    );
  }

  Widget _buildTimeButton(String label, int days) {
    final selected = _selectedDays == days && _customRange == null;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: selected ? Colors.greenAccent : Colors.grey[900],
          foregroundColor: selected ? Colors.black : Colors.white70,
        ),
        onPressed: () => _loadChartForDays(days),
        child: Text(label),
      ),
    );
  }
}
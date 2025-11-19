import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../services/ohlc_service/ohlc_service.dart';
import '../services/search_service/search_service.dart';
import '../models/ohlc_model.dart';
import '../widgets/bottom_drawer.dart';
import '../widgets/app_drawer.dart';


class OhlcScreen extends StatefulWidget {
  const OhlcScreen({super.key});

  @override
  State<OhlcScreen> createState() => _OhlcScreenState();
}

class _OhlcScreenState extends State<OhlcScreen> {
  final OhlcService _ohlcService = OhlcService();
  final SearchService _searchService = SearchService();

  List<OhlcData> _ohlcData = [];
  bool _isLoading = false;
  bool _isSearchingCoins = false;

  String _selectedCoinId = "bitcoin";
  String _selectedCoinName = "Bitcoin";
  String _selectedDays = "7";
  String? _error;

  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> _searchResults = [];

  
  final List<Map<String, String>> popularCoins = [
    {"id": "bitcoin", "name": "Bitcoin", "symbol": "BTC"},
    {"id": "ethereum", "name": "Ethereum", "symbol": "ETH"},
    {"id": "solana", "name": "Solana", "symbol": "SOL"},
    {"id": "binancecoin", "name": "Binance Coin", "symbol": "BNB"},
    {"id": "ripple", "name": "XRP", "symbol": "XRP"},
  ];

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _error = null;
      _ohlcData = [];
    });

    try {
      final data = await _ohlcService.fetchOhlc(
        coinId: _selectedCoinId,
        days: _selectedDays,
      );

      if (!mounted) return;

      setState(() => _ohlcData = data);
    } catch (e) {
      setState(() {
        _error = "Erro ao carregar dados OHLC. Tente novamente.";
      });
    } finally {
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  Future<void> _searchCoins(String query) async {
    if (query.isEmpty) {
      setState(() => _searchResults = []);
      return;
    }

    setState(() => _isSearchingCoins = true);

    try {
      final data = await _searchService.searchCoins(
        query: query,
        page: 1,
        perPage: 15,
      );

      setState(() => _searchResults = List<Map<String, dynamic>>.from(data));
    } catch (_) {
      setState(() => _searchResults = []);
    } finally {
      setState(() => _isSearchingCoins = false);
    }
  }

  Widget _buildChart() {
    if (_ohlcData.isEmpty) {
      return const Center(
        child: Text("Nenhum dado encontrado.", style: TextStyle(color: Colors.white)),
      );
    }

    final minY = _ohlcData.map((e) => e.low).reduce((a, b) => a < b ? a : b);
    final maxY = _ohlcData.map((e) => e.high).reduce((a, b) => a > b ? a : b);

    final spots = <FlSpot>[];
    for (var i = 0; i < _ohlcData.length; i++) {
      spots.add(FlSpot(i.toDouble(), _ohlcData[i].close));
    }

    return LineChart(
      LineChartData(
        minY: minY * 0.98,
        maxY: maxY * 1.02,
        gridData: FlGridData(
          show: true,
          drawHorizontalLine: true,
          horizontalInterval: (maxY - minY) / 5,
          getDrawingHorizontalLine: (value) => FlLine(
            color: Colors.greenAccent.withOpacity(0.25),
            strokeWidth: 1,
          ),
        ),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              getTitlesWidget: (value, meta) {
                final idx = value.toInt();
                if (idx < 0 || idx >= _ohlcData.length) return const SizedBox.shrink();
                final d = _ohlcData[idx].time;
                return Text("${d.day}/${d.month}", style: const TextStyle(color: Colors.white70, fontSize: 10));
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 50,
              getTitlesWidget: (value, meta) =>
                  Text(value.toStringAsFixed(2), style: const TextStyle(color: Colors.white54, fontSize: 10)),
            ),
          ),
          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        lineBarsData: [
          LineChartBarData(
            isCurved: true,
            barWidth: 3,
            color: Colors.greenAccent,
            dotData: FlDotData(show: false),
            spots: spots,
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                colors: [
                  Colors.greenAccent.withOpacity(0.28),
                  Colors.transparent,
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
        ],
        lineTouchData: LineTouchData(
          enabled: true,
          touchTooltipData: LineTouchTooltipData(
            getTooltipItems: (ts) {
              return ts.map((tp) {
                final idx = tp.spotIndex;
                if (idx < 0 || idx >= _ohlcData.length) return null;
                final d = _ohlcData[idx];
                return LineTooltipItem(
                  "${d.time.day}/${d.time.month} ${d.time.hour}:${d.time.minute}\n"
                  "O: ${d.open}\nH: ${d.high}\nL: ${d.low}\nC: ${d.close}",
                  const TextStyle(color: Colors.white, fontSize: 12),
                );
              }).toList();
            },
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      
    drawer: AppDrawer(
       accentColor: Colors.black,
        textColor: const Color.fromARGB(255, 8, 7, 7),
      ),
      

      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text("OHLC - $_selectedCoinName"),
      ),

      body: SafeArea(
        child: Container(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.greenAccent, width: 2),
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.all(16),

          child: SingleChildScrollView(
            child: Column(
              children: [
              
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: popularCoins.map((coin) {
                      final isSelected = _selectedCoinId == coin["id"];
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(
                            coin["symbol"]!,
                            style: const TextStyle(color: Colors.white),
                          ),
                          selected: isSelected,
                          selectedColor: Colors.transparent,
                          backgroundColor: Colors.grey[900],
                          onSelected: (_) {
                            setState(() {
                              _selectedCoinId = coin["id"]!;
                              _selectedCoinName = coin["name"]!;
                            });
                            _fetchData();
                          },
                          shape: StadiumBorder(
                            side: BorderSide(
                              color: isSelected ? Colors.greenAccent : Colors.white30,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),

                const SizedBox(height: 20),

               
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A1A1A),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.greenAccent, width: 1.3),
                  ),
                  child: Row(
                    children: [
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8),
                        child: Text("🔍", style: TextStyle(fontSize: 18)),
                      ),
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          style: const TextStyle(color: Colors.white),
                          onChanged: _searchCoins,
                          decoration: const InputDecoration(
                            hintText: "Buscar moeda...",
                            hintStyle: TextStyle(color: Colors.white54),
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                      if (_searchController.text.isNotEmpty)
                        GestureDetector(
                          onTap: () {
                            _searchController.clear();
                            setState(() => _searchResults = []);
                          },
                          child: const Padding(
                            padding: EdgeInsets.only(right: 8),
                            child: Text("✖", style: TextStyle(color: Colors.redAccent, fontSize: 18)),
                          ),
                        ),
                    ],
                  ),
                ),

                
                if (_searchResults.isNotEmpty)
                  Container(
                    margin: const EdgeInsets.only(top: 8),
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.greenAccent),
                    ),
                    child: Column(
                      children: _searchResults.map((coin) {
                        return ListTile(
                          leading: Image.network(coin["thumb"], width: 30),
                          title: Text(coin["name"], style: const TextStyle(color: Colors.white)),
                          subtitle: Text(coin["symbol"].toUpperCase(),
                              style: const TextStyle(color: Colors.white54)),
                          onTap: () {
                            setState(() {
                              _selectedCoinId = coin["id"];
                              _selectedCoinName = coin["name"];
                              _searchResults = [];
                              _searchController.clear();
                            });
                            _fetchData();
                          },
                        );
                      }).toList(),
                    ),
                  ),

                const SizedBox(height: 20),

                
                Wrap(
                  spacing: 8,
                  children: ["1", "7", "14", "30", "90", "365"].map((days) {
                    final isSelected = _selectedDays == days;
                    return ChoiceChip(
                      label: Text(
                        "$days dias",
                        style: const TextStyle(color: Colors.white),
                      ),
                      selected: isSelected,
                      selectedColor: Colors.transparent,
                      backgroundColor: Colors.grey[900],
                      onSelected: (_) {
                        setState(() => _selectedDays = days);
                        _fetchData();
                      },
                      shape: StadiumBorder(
                        side: BorderSide(
                          color: isSelected ? Colors.greenAccent : Colors.white30,
                        ),
                      ),
                    );
                  }).toList(),
                ),

                const SizedBox(height: 20),

                SizedBox(
                  height: 350,
                  child: _isLoading
                      ? const Center(child: CircularProgressIndicator(color: Colors.greenAccent))
                      : _error != null
                          ? Text(_error!, style: const TextStyle(color: Colors.redAccent))
                          : _buildChart(),
                ),

                const SizedBox(height: 20),

                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.greenAccent, width: 1.3),
                  ),
                  child: const Text(
                    "O gráfico OHLC exibe o comportamento do preço da moeda selecionada.",
                    style: TextStyle(color: Colors.white70, height: 1.4),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),

      bottomSheet: BottomDrawer(
        accentColor: Colors.black,
        textColor: Colors.white,
      ),
    );
  }
}

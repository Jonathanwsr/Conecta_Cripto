import 'package:flutter/material.dart';
import '../models/global_data_model.dart';
import '../services/global_service.dart';
import 'package:intl/intl.dart';

class GlobalPage extends StatefulWidget {
  const GlobalPage({super.key});

  @override
  State<GlobalPage> createState() => _GlobalPageState();
}

class _GlobalPageState extends State<GlobalPage> {
  final GlobalService _globalService = GlobalService();
  late Future<GlobalData?> _futureGlobalData;

  @override
  void initState() {
    super.initState();
    _futureGlobalData = _globalService.fetchGlobalData();
  }

  String formatNumber(double number) {
    final formatter = NumberFormat.compactCurrency(
      symbol: '\$',
      decimalDigits: 2,
    );
    return formatter.format(number);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dados Globais do Mercado Cripto'),
      ),
      body: FutureBuilder<GlobalData?>(
        future: _futureGlobalData,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Erro ao carregar dados globais.\nTente novamente mais tarde.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red, fontSize: 16),
              ),
            );
          }

          final data = snapshot.data;

          if (data == null) {
            return const Center(
              child: Text(
                'Não foi possível carregar os dados globais.',
                style: TextStyle(color: Colors.grey, fontSize: 16),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              setState(() {
                _futureGlobalData = _globalService.fetchGlobalData();
              });
            },
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildCard(
                  title: 'Valor Total de Mercado',
                  value: formatNumber(data.totalMarketCapUsd),
                  icon: Icons.pie_chart,
                  color: Colors.blue,
                ),
                _buildCard(
                  title: 'Volume 24h',
                  value: formatNumber(data.totalVolumeUsd),
                  icon: Icons.swap_vert,
                  color: Colors.green,
                ),
                _buildCard(
                  title: 'Dominância BTC',
                  value: '${data.btcDominance.toStringAsFixed(2)}%',
                  icon: Icons.currency_bitcoin,
                  color: Colors.orange,
                ),
                _buildCard(
                  title: 'Dominância ETH',
                  value: '${data.ethDominance.toStringAsFixed(2)}%',
                  icon: Icons.token,
                  color: Colors.purple,
                ),
                _buildCard(
                  title: 'Criptomoedas Ativas',
                  value: data.activeCryptocurrencies.toString(),
                  icon: Icons.auto_graph,
                  color: Colors.teal,
                ),
                _buildCard(
                  title: 'Mercados',
                  value: data.markets.toString(),
                  icon: Icons.store_mall_directory,
                  color: Colors.deepPurple,
                ),
                _buildCard(
                  title: 'Variação do Mercado (24h)',
                  value:
                      '${data.marketCapChangePercentage24hUsd.toStringAsFixed(2)}%',
                  icon: Icons.trending_up,
                  color: data.marketCapChangePercentage24hUsd >= 0
                      ? Colors.green
                      : Colors.red,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.15),
          child: Icon(icon, color: color),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
